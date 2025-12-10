module scenes.gameplayscene;

import bindbc.sdl;

import std.algorithm;
import std.json;
import std.math;
import std.stdio;
import std.conv;
import std.array;

import canvas.gameplaycanvas;
import editor.gameplayeditor;
import scenes.scene;
import scripts.script;
import scripts.balloon;
import scripts.tower;
import scripts.bullet;
import scripts.towers.simple;
import scripts.towers.fast;
import scripts.towers.sniper;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.vec2;
import utility.path;
import utility.info;
import component;
import gameobject;
import gameapplication;

// abstraction for a wave of ballons
struct Wave
{
    GameplayScene mScene;
    const float mTimeGap = 150.0; // gap (time) between consecutive balloons

    Path mPath;
    int[][] mSegments;

    this(GameplayScene scene, string filepath)
    { // filepath is ./assets/jsons/map/wave/wave.json
        mScene = scene;

        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        // Create balloon path
        writeln("Creating balloon path...");
        string pathFilepath = j["path"].str;
        mPath = new Path(pathFilepath);
        writeln("Balloon path created succesfully");

        // Add segments
        foreach (segment; j["segments"].array)
        {
            mSegments ~= [
                cast(int) segment[0].integer, cast(int) segment[1].integer
            ];
        }
    }

    void start()
    {
        if (!mPath.isEmpty())
        {
            float totalTimeGap = 0.0;
            Vec2f start = mPath.getStartLoc();
            foreach (ref segment; mSegments)
            {
                int colorIdx = segment[0];
                int count = segment[1];
                string color = mScene.mApp.getName("balloons", colorIdx);
                BalloonInfo info = cast(BalloonInfo) mScene.mApp.getInfo("balloons", color);
                float speed = info.mSpeed;
                for (int i = 0; i < count; ++i)
                {
                    float distGap = speed * totalTimeGap;
                    mScene.makeBalloon(colorIdx, start.x - distGap, start.y, mPath, -distGap);
                    totalTimeGap += mTimeGap;
                }
            }
        }
    }
}

class GameplayScene : Scene
{
    struct GameData
    {
        int mWaveNo;
        int mMoney;
        int mHealth;
        bool mWaveReady;
        int mBalloonCount;
    }

    GameplayEditor mGameplayEditor;
    GameplayCanvas mGameplayCanvas;

    GameObject[] mGameObjects;
    bool[size_t] mToBeRemoved; // set of game object ids (ignore the bool)
    bool mReturnToMenu;
    bool mGameOver;

    Wave[] mWaves;

    GameData mGameData;

    TowerScript delegate(long, long)[string] mTowerScripts;

    this(GameApplication* app, SDL_Renderer* renderer, string sceneFilepath, string levelFilepath)
    {
        super(app, renderer);
        writeln("GameplayScene constructor called");
        mReturnToMenu = false;
        mGameOver = false;

        // "hard-coded" deliberately, add tower scripts here
        mTowerScripts["simple"] = (long range, long cooldown) => new SimpleTowerScript(range,
                cooldown);
        mTowerScripts["fast"] = (long range, long cooldown) => new FastTowerScript(range, cooldown);
        mTowerScripts["sniper"] = (long range, long cooldown) => new SniperTowerScript(range,
                cooldown);

        loadLevelData(levelFilepath);
        loadSceneData(sceneFilepath);
    }

    void loadLevelData(string filepath)
    { // filepath is ./assets/jsons/map/level.json
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        // Create tilemap
        writeln("Creating tilemap...");
        string tilemapFilepath = j["tilemap"].str;
        Tilemap tilemap = new Tilemap(mRenderer, mApp.getTileSet("ground"), tilemapFilepath);
        writeln("Tilemap created successfully!");

        mGameplayEditor = new GameplayEditor(this, mRenderer, mApp.getTileSet("towers"));
        mGameplayCanvas = new GameplayCanvas(this, mRenderer, tilemap, mGameplayEditor);

        // extract wave information
        int numWaves = cast(int) j["numWaves"].integer;
        for (int waveNo = 1; waveNo <= numWaves; ++waveNo)
        {
            string waveFilepath = j["waves"][waveNo.to!string].str;
            mWaves ~= Wave(this, waveFilepath);
        }

        // extract coins/health
        int money = cast(int) j["money"].integer;
        int health = cast(int) j["health"].integer;
        mGameData = GameData(0, money, health, false);
    }

    void loadSceneData(string filepath)
    { // filepath is ./asets/jsons/gameplayScene.json
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        if ("editorBackground" in j)
        {
            mGameplayEditor.assignBackground(j["editorBackground"].str);
        }
    }

    override void handleInput(SDL_Event event)
    {
        // ESC to return to menu
        if (event.type == SDL_EVENT_KEY_DOWN)
        {
            if (event.key.key == SDLK_ESCAPE)
            {
                mReturnToMenu = true;
            }
        }

        if (!mGameOver)
        {
            mGameplayEditor.handleInput(event);
            mGameplayCanvas.handleInput(event);
        }
    }

    // Game logic will go here
    override void update()
    {
        if (!mGameOver)
        {
            processCurrentWave();

            mGameplayEditor.update();
            mGameplayCanvas.update();

            foreach (ref go; mGameObjects)
            {
                go.update();
            }
            // processPendingRemovals();
            processRemovals();

            processGameData();
        }
    }

    override void render()
    {
        static bool firstRender = true;
        if (firstRender)
        {
            writeln("GameplayScene.render() called");
            writeln("  Renderer: ", mRenderer !is null ? "valid" : "NULL");
            firstRender = false;
        }

        // Render the canvas (tilemap)
        mGameplayCanvas.render();

        // Render game objects
        foreach (ref go; mGameObjects)
        {
            go.render();
        }

        // Render the editor
        mGameplayEditor.render();

        drawEsc(mRenderer);

        renderGameData();
    }

    void renderGameData()
    {
        string waveNoText = "WAVE " ~ mGameData.mWaveNo.to!string;
        string moneyText = "MONEY " ~ mGameData.mMoney.to!string;
        string healthText = "HEALTH " ~ mGameData.mHealth.to!string;

        // Render centered in the right sidebar (sidebar: x=480, width=160)
        float sidebarX = 480;
        float sidebarW = 160;
        float sidebarCenterX = sidebarX + sidebarW / 2;
        float scale = 1.0;

        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        TextRenderer.renderText(mRenderer, waveNoText,
                sidebarCenterX - getTextWidth(waveNoText, scale) / 2, 8);
        TextRenderer.renderText(mRenderer, moneyText,
                sidebarCenterX - getTextWidth(moneyText, scale) / 2, 24);
        TextRenderer.renderText(mRenderer, healthText,
                sidebarCenterX - getTextWidth(healthText, scale) / 2, 40);
    }

    bool shouldReturnToMenu()
    {
        return mReturnToMenu;
    }

    /* FACTORY METHODS */

    // makes a balloon sprite with (x,y) position, width w, and height h
    // Note: this (x,y) position refers to the center of the sprite
    void makeBalloon(int colorIdx, float x, float y, Path path, float distAlongPath = 0.0)
    {
        string name = mApp.getName("balloons", colorIdx);
        string bmpFilepath = getBmpFilepath("balloons");
        SDL_FRect* selection = getSelection("balloons", name);
        BalloonInfo info = cast(BalloonInfo) mApp.getInfo("balloons", name);
        GameObject balloon = makeSprite(GameObjectType.BALLOON, name,
                bmpFilepath, x, y, info.mWidth, info.mHeight, selection);
        balloon.assignScript(generateBalloonScript(name, path, distAlongPath));
        ++mGameData.mBalloonCount;
        mGameObjects ~= balloon;
    }

    void makeTower(int towerIdx, float x, float y)
    {
        string name = mApp.getName("towers", towerIdx);

        // For towers, allow each tile to have its own BMP (e.g., tower_1.bmp, tower_2.bmp, ...).
        auto tileSet = mApp.getTileSet("towers");
        string bmpFilepath = tileSet.getTileBmpFilepath(towerIdx);
        SDL_FRect* selection = tileSet.getSelection(towerIdx);
        TowerInfo info = cast(TowerInfo) mApp.getInfo("towers", name);
        GameObject tower = makeSprite(GameObjectType.TOWER, name, bmpFilepath,
                x, y, info.mWidth, info.mHeight, selection);
        tower.assignScript(generateTowerScript(name));
        mGameObjects ~= tower;
    }

    void makeBullet(int bulletIdx, float x, float y, size_t targetId)
    {
        string name = mApp.getName("bullets", bulletIdx);
        string bmpFilepath = getBmpFilepath("bullets");
        SDL_FRect* selection = getSelection("bullets", name);
        BulletInfo info = cast(BulletInfo) mApp.getInfo("bullets", name);
        GameObject bullet = makeSprite(GameObjectType.BULLET, name,
                bmpFilepath, x, y, info.mWidth, info.mHeight, selection);
        bullet.assignScript(generateBulletScript(name, targetId));
        mGameObjects ~= bullet;
    }

    /* SCRIPT GENERATERS */

    BalloonScript generateBalloonScript(string name, Path path, float distAlongPath)
    {
        BalloonInfo info = cast(BalloonInfo) mApp.getInfo("balloons", name);
        return new BalloonScript(path, distAlongPath, info);
    }

    TowerScript generateTowerScript(string name)
    {
        TowerInfo info = cast(TowerInfo) mApp.getInfo("towers", name);
        return mTowerScripts[info.mScript](info.mAttackRange, info.mCooldownMS);
    }

    BulletScript generateBulletScript(string name, size_t targetId)
    {
        BulletInfo info = cast(BulletInfo) mApp.getInfo("bullets", name);
        return new BulletScript(info, targetId);
    }

    /* DESTROYERS */

    void destroyBalloon(GameObject balloon)
    {
        if (balloon is null)
        {
            return;
        }
        --mGameData.mBalloonCount;
        remove(balloon);
    }

    void destroyBullet(GameObject bullet)
    {
        if (bullet is null)
        {
            return;
        }
        remove(bullet);
    }

    /* TILESET HELPERS */

    string getBmpFilepath(string category)
    {
        return mApp.getTileSet(category).getBmpFilepath();
    }

    SDL_FRect* getSelection(string category, string name)
    {
        return mApp.getTileSet(category).getSelection(mApp.getIdx(category, name));
    }

    /* OTHER HELPERS */

    GameObject getNearestBalloon(Vec2f position, float range)
    {
        GameObject nearest = null;
        float closestDistance = float.max;
        foreach (go; mGameObjects)
        {
            if (go.mType == GameObjectType.BALLOON)
            {
                ref balloon = go;
                if (balloon is null)
                {
                    continue;
                }
                auto transform = cast(TransformComponent)(
                        balloon.getComponent!(ComponentType.TRANSFORM)());
                if (transform is null)
                {
                    continue;
                }
                Vec2f balloonPos = transform.getPos();
                // Only target balloons that are visible on screen (within the 480x480 viewport)
                if (balloonPos.x < 0 || balloonPos.x > 480 || balloonPos.y < 0 || balloonPos.y > 480)
                {
                    continue;
                }
                Vec2f delta = balloonPos - position;
                float distance = cast(float) delta.magnitude();
                if (distance <= range && distance < closestDistance)
                {
                    closestDistance = distance;
                    nearest = balloon;
                }
            }
        }
        return nearest;
    }

    void spawnBullet(GameObject tower, GameObject target)
    {
        auto towerTransform = cast(TransformComponent)(
                tower.getComponent!(ComponentType.TRANSFORM)());
        Vec2f towerPos = towerTransform.getPos();
        TowerInfo towerInfo = cast(TowerInfo) mApp.getInfo("towers", tower.getName());
        string bullet = towerInfo.mBullet;
        makeBullet(mApp.getIdx("bullets", bullet), towerPos.x, towerPos.y, target.getId());
    }

    // returns true if success, false if failure
    bool modifyMoney(int delta)
    {
        if (mGameData.mMoney + delta >= 0)
        {
            mGameData.mMoney += delta;
            return true;
        }
        else
        {
            return false;
        }
    }

    bool canAffordTower(int towerIdx)
    {
        string name = mApp.getName("towers", towerIdx);
        TowerInfo towerInfo = cast(TowerInfo) mApp.getInfo("towers", name);
        return modifyMoney(-towerInfo.mCost);
    }

    // returns true if success, false if failutre
    bool modifyHealth(int delta)
    {
        mGameData.mHealth += delta;
        return true;
    }

    bool isWaveReady()
    {
        return mGameData.mWaveReady;
    }

    void startWave()
    {
        mWaves[mGameData.mWaveNo - 1].start(); // load all balloons in for wave
        mGameData.mWaveReady = false;
    }

private:
    // makes a generic sprite 
    GameObject makeSprite(GameObjectType type, string name, string texturePath,
            float x, float y, float w, float h, SDL_FRect* selection = null)
    {
        writeln("Creating ", name, " GameObject");
        GameObject go = new GameObject(this, name, type);
        writeln(name, " GameObject created succesfully with id ", go.getId());
        go.addComponent!(ComponentType.TRANSFORM)(new TransformComponent(x, y, w, h));
        go.addComponent!(ComponentType.TEXTURE)(new TextureComponent(mRenderer,
                texturePath, selection));
        return go;
    }

    void processRemovals()
    {
        mGameObjects = mGameObjects.filter!(obj => (obj.getId() !in mToBeRemoved)).array;
        mToBeRemoved = mToBeRemoved.init;
    }

    void processCurrentWave()
    {
        if (!mGameData.mWaveReady)
        {
            // Check if current wave is done
            if (mGameData.mBalloonCount == 0)
            {
                if (mGameData.mWaveNo < mWaves.length)
                {
                    mGameData.mWaveNo += 1;
                    mGameData.mWaveReady = true;
                }
                else
                {
                    mGameOver = true;
                    mApp.createPopup(["YOU BEAT ALL THE WAVES!"]);
                }
            }
        }
    }

    // check if game data indicates anything
    // in this case, just see if user has lost
    void processGameData()
    {
        if (mGameData.mHealth <= 0)
        {
            mGameOver = true;
            mApp.createPopup(["YOU LOSE!"]);
        }
    }

    void remove(GameObject go)
    {
        mToBeRemoved[go.getId()] = true;
    }
}
