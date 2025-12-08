module scenes.gameplayscene;

import bindbc.sdl;

import std.algorithm;
import std.json;
import std.math;
import std.stdio;
import std.conv;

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
    float mGap; // gap (distance) between consecutive balloons

    Path mPath;
    int[][] mSegments;

    this(GameplayScene scene, string filepath)
    { // filepath is ./assets/jsons/map/wave/wave.json
        mScene = scene;
        mGap = 22;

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
            float totalGap = 0.0;
            Vec2f start = mPath.getStartLoc();
            foreach (ref segment; mSegments)
            {
                int color = segment[0];
                int count = segment[1];
                for (int i = 0; i < count; ++i)
                {
                    mScene.makeBalloon(color, start.x - totalGap, start.y, 30,
                            30, mPath, -totalGap);
                    totalGap += mGap;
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
    }

    GameplayEditor mGameplayEditor;
    GameplayCanvas mGameplayCanvas;

    GameObject[] mGameObjects;
    GameObject[] mBalloons;
    GameObject[] mTowers;
    GameObject[] mBullets;
    GameObject[] mPendingRemoval;
    bool mReturnToMenu;

    Wave[] mWaves;

    GameData mGameData;

    TowerScript delegate()[string] mTowerScripts;

    this(GameApplication* app, SDL_Renderer* renderer, string filepath)
    {
        super(app, renderer);
        writeln("GameplayScene constructor called");
        mReturnToMenu = false;

        // "hard-coded" deliberately, add tower scripts here
        mTowerScripts["simple"] = () => new SimpleTowerScript();
        mTowerScripts["fast"] = () => new FastTowerScript();
        mTowerScripts["sniper"] = () => new SniperTowerScript();

        loadSceneData(filepath);
    }

    void loadSceneData(string filepath)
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
        mGameplayCanvas = new GameplayCanvas(mRenderer, this, tilemap, mGameplayEditor);

        // setup GameObject lists
        mBalloons = [];
        mTowers = [];
        mPendingRemoval = [];
        mBullets = [];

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
        mGameData = GameData(0, money, health);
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

        mGameplayEditor.handleInput(event);
        mGameplayCanvas.handleInput(event);
    }

    // Game logic will go here
    override void update()
    {
        processCurrentWave();

        mGameplayEditor.update();
        mGameplayCanvas.update();

        foreach (ref go; mGameObjects)
        {
            go.update();
        }
        processPendingRemovals();

        processGameData();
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

        SDL_SetRenderDrawColor(mRenderer, 255, 237, 41, SDL_ALPHA_OPAQUE); // yellow
        TextRenderer.renderText(mRenderer, waveNoText, 10, 10);
        TextRenderer.renderText(mRenderer, moneyText, 10, 30);
        TextRenderer.renderText(mRenderer, healthText, 10, 50);
    }

    bool shouldReturnToMenu()
    {
        return mReturnToMenu;
    }

    /* FACTORY METHODS */

    // makes a balloon sprite with (x,y) position, width w, and height h
    // Note: this (x,y) position refers to the center of the sprite
    void makeBalloon(int colorIdx, float x, float y, float w, float h, Path path,
            float distAlongPath = 0.0)
    {
        string name = mApp.getName("balloons", colorIdx);
        string bmpFilepath = getBmpFilepath("balloons");
        SDL_FRect* selection = getSelection("balloons", name);
        GameObject balloon = makeSprite(name, bmpFilepath, x, y, w, h, selection);
        balloon.assignScript(generateBalloonScript(name, path, distAlongPath));
        mBalloons ~= balloon;
        mGameObjects ~= balloon;
    }

    void makeTower(int towerIdx, float x, float y, float w, float h)
    {
        string name = mApp.getName("towers", towerIdx);

        // For towers, allow each tile to have its own BMP (e.g., tower_1.bmp, tower_2.bmp, ...).
        auto tileSet = mApp.getTileSet("towers");
        string bmpFilepath = tileSet.getTileBmpFilepath(towerIdx);
        SDL_FRect* selection = tileSet.getSelection(towerIdx);

        GameObject tower = makeSprite(name, bmpFilepath, x, y, w, h, selection);
        tower.assignScript(generateTowerScript(name));
        mTowers ~= tower;
        mGameObjects ~= tower;
    }

    void makeBullet(int bulletIdx, float x, float y, float w, float h, size_t targetId)
    {
        string name = mApp.getName("bullets", bulletIdx);
        string bmpFilepath = getBmpFilepath("bullets");
        SDL_FRect* selection = getSelection("bullets", name);
        GameObject bullet = makeSprite(name, bmpFilepath, x, y, w, h, selection);
        bullet.assignScript(generateBulletScript(name, targetId));
        mBullets ~= bullet;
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
        return mTowerScripts[info.mScript]();
    }

    BulletScript generateBulletScript(string name, size_t targetId)
    {
        BulletInfo info = cast(BulletInfo) mApp.getInfo("bullets", name);
        return new BulletScript(info, targetId);
    }

    string getBmpFilepath(string category)
    {
        return mApp.getTileSet(category).getBmpFilepath();
    }

    SDL_FRect* getSelection(string category, string name)
    {
        return mApp.getTileSet(category).getSelection(mApp.getIdx(category, name));
    }

    GameObject getNearestBalloon(Vec2f position, float range)
    {
        GameObject nearest = null;
        float closestDistance = float.max;
        foreach (balloon; mBalloons)
        {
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
            Vec2f delta = transform.getPos() - position;
            float distance = cast(float) delta.magnitude();
            if (distance <= range && distance < closestDistance)
            {
                closestDistance = distance;
                nearest = balloon;
            }
        }
        return nearest;
    }

    void destroyBalloon(GameObject balloon)
    {
        if (balloon is null)
        {
            return;
        }
        removeFromArray(mBalloons, balloon);
        queueRemoval(balloon);
    }

    void destroyBullet(GameObject bullet)
    {
        if (bullet is null)
        {
            return;
        }
        removeFromArray(mBullets, bullet);
        queueRemoval(bullet);
    }

    void spawnBullet(GameObject tower, GameObject target)
    {
        auto towerTransform = cast(TransformComponent)(
                tower.getComponent!(ComponentType.TRANSFORM)());
        Vec2f towerPos = towerTransform.getPos();
        TowerInfo towerInfo = cast(TowerInfo) mApp.getInfo("towers", tower.getName());
        string bullet = towerInfo.mBullet;
        makeBullet(mApp.getIdx("bullets", bullet), towerPos.x, towerPos.y, 16, 16, target.getId());
    }

    GameObject getBalloonById(size_t id)
    {
        foreach (balloon; mBalloons)
        {
            if (balloon !is null && balloon.getId() == id)
            {
                return balloon;
            }
        }
        return null;
    }

    void processPendingRemovals()
    {
        foreach (go; mPendingRemoval)
        {
            removeFromArray(mGameObjects, go);
        }
        mPendingRemoval.length = 0;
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

private:
    // makes a generic sprite 
    GameObject makeSprite(string name, string texturePath, float x, float y,
            float w, float h, SDL_FRect* selection = null)
    {
        writeln("Creating ", name, " GameObject");
        GameObject go = new GameObject(this, name);
        writeln(name, " GameObject created succesfully with id ", go.getId());
        go.addComponent!(ComponentType.TRANSFORM)(new TransformComponent(x, y, w, h));
        go.addComponent!(ComponentType.TEXTURE)(new TextureComponent(mRenderer,
                texturePath, selection));
        return go;
    }

    void queueRemoval(GameObject go)
    {
        foreach (existing; mPendingRemoval)
        {
            if (existing is go)
            {
                return;
            }
        }
        mPendingRemoval ~= go;
    }

    void removeFromArray(ref GameObject[] arr, GameObject target)
    {
        for (size_t i = 0; i < arr.length; ++i)
        {
            if (arr[i] is target)
            {
                size_t lastIdx = arr.length - 1;
                arr[i] = arr[lastIdx];
                size_t newLength = arr.length - 1;
                arr.length = newLength;
                return;
            }
        }
    }

    void processCurrentWave()
    {
        // Check if current wave is done
        if (mBalloons.length == 0)
        {
            if (mGameData.mWaveNo < mWaves.length)
            {
                mGameData.mWaveNo += 1;
                mWaves[mGameData.mWaveNo - 1].start(); // load all balloons in for wave
            }
        }
    }

    // check if game data indicates anything
    // in this case, just see if user has lost
    void processGameData()
    {
        if (mGameData.mHealth <= 0)
        {
            mReturnToMenu = true;
        }
    }
}
