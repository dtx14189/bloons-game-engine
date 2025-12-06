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
import scripts.balloons.balloon;
import scripts.balloons.red;
import scripts.balloons.blue;
import scripts.balloons.green;
import scripts.tower;
import scripts.bullet;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.vec2;
import utility.path;
import component;
import gameobject;

// abstraction for a wave of ballons
struct Wave { 
    GameplayScene mScene;
    float mGap; // gap (distance) between consecutive balloons

    Path mPath;
    string[][] mSegments;

    this(GameplayScene scene, string filepath) { // filepath is ./assets/jsons/map/wave/wave.json
        mScene = scene;
        mGap = 30;

        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        // Create balloon path
        writeln("Creating balloon path...");
        string pathFilepath = j["path"].str;
        mPath = new Path(pathFilepath);
        writeln("Balloon path created succesfully");
        if (!mPath.isEmpty()) {
            Vec2f endLoc = mPath.getEndLoc();
            mPath.addPoint(endLoc.x + 40, endLoc.y);
        }

        // Add segments
        foreach (segment ; j["segments"].array) {
            mSegments ~= [segment[0].str, segment[1].str];
        }
        import std.stdio;
    }

    void start() {
        if (!mPath.isEmpty()) {
            Vec2f start = mPath.getStartLoc();
            float spawnX = start.x - 40;
            float spawnY = start.y;
            foreach (ref segment; mSegments) {
                string color = segment[0];
                int count = segment[1].to!int;
                for (int i = 0; i < count; ++i) {
                    mScene.makeBalloon(color, spawnX, spawnY, 40, 40, mPath);
                    spawnX -= mGap;
                }
            }
        }
    }
}

class GameplayScene : Scene {
    GameplayEditor mGameplayEditor;
    GameplayCanvas mGameplayCanvas;

    GameObject[] mGameObjects;
    GameObject[] mBalloons;
    GameObject[] mTowers;
    GameObject[] mBullets;
    GameObject[] mPendingRemoval;
    bool mReturnToMenu;

    Wave[] mWaves;
    int mWaveIdx;

    string[string] mColorMap;
    BalloonScript delegate(Path)[string] mBalloonScriptMap;

    this(SDL_Renderer* renderer, string filepath) {
        super(renderer);
        writeln("GameplayScene constructor called");
        mReturnToMenu = false;

        mColorMap["red"] = "./assets/images/red_balloon_20x20.bmp";
        mColorMap["blue"] = "./assets/images/blue_balloon_20x20.bmp";
        mColorMap["green"] = "./assets/images/green_balloon_20x20.bmp";

        mBalloonScriptMap["red"] = (Path p) => new RedBalloonScript(p);
        mBalloonScriptMap["blue"] = (Path p) => new BlueBalloonScript(p);
        mBalloonScriptMap["green"] = (Path p) => new GreenBalloonScript(p);

        loadSceneData(filepath); 
    }

    void loadSceneData(string filepath) { // filepath is level.json
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        // Create ground tileset
        writeln("Creating ground tileset...");
        TileSet groundTileSet = TileSet("./assets/jsons/tilesets/ground.json");
        writeln("Ground tileset created");

        // Create towers tileset
        writeln("Creating towers tileset...");
        TileSet towersTileSet = TileSet("./assets/jsons/tilesets/towers.json");
        writeln("Towers tileset created");

        // Create tilemap
        writeln("Creating tilemap...");
        string tilemapFilepath = j["tilemap"].str;
        Tilemap tilemap = new Tilemap(mRenderer, groundTileSet, tilemapFilepath);
        writeln("Tilemap created successfully!");

        mGameplayEditor = new GameplayEditor(mRenderer, towersTileSet);
        mGameplayCanvas = new GameplayCanvas(mRenderer, this, tilemap, mGameplayEditor);

        // setup GameObject lists
        mBalloons = [];
        mTowers = [];
        mPendingRemoval = [];
        mBullets = [];

        // extract wave information
        mWaveIdx = 0;
        int numWaves = cast(int) j["numWaves"].integer;
        for (int waveNo = 1; waveNo <= numWaves; ++waveNo) {
            string waveFilepath = j["waves"][waveNo.to!string].str;
            mWaves ~= Wave(this, waveFilepath);   
        }
    }

    override void handleInput(SDL_Event event) {
        // ESC to return to menu
        if (event.type == SDL_EVENT_KEY_DOWN) {
            if (event.key.key == SDLK_ESCAPE) {
                mReturnToMenu = true;
            }
        } 
        
        mGameplayEditor.handleInput(event);
        mGameplayCanvas.handleInput(event);
    }

    // Game logic will go here
    override void update() {
        processCurrentWave();

        mGameplayEditor.update();
        mGameplayCanvas.update();

        foreach (ref go ; mGameObjects) {
            go.update();
        }
        processPendingRemovals();
    }

    override void render() {
        static bool firstRender = true;
        if (firstRender) {
            writeln("GameplayScene.render() called");
            writeln("  Renderer: ", mRenderer !is null ? "valid" : "NULL");
            firstRender = false;
        }
        
        // Render the canvas (tilemap)
        mGameplayCanvas.render();
        
        // Render game objects
        foreach (ref go ; mGameObjects) {
            go.render();
        }

        // Render the editor
        mGameplayEditor.render();

        drawEsc(mRenderer);
    }

    bool shouldReturnToMenu() {
        return mReturnToMenu;
    }

    // makes a balloon sprite with (x,y) position, width w, and height h
    // Note: this (x,y) position refers to the center of the sprite
    void makeBalloon(string color, float x, float y, float w, float h, Path path) {
        GameObject sprite = makeSprite("balloon", mColorMap[color], x, y, w, h);
        sprite.assignScript(mBalloonScriptMap[color](path));
        mBalloons ~= sprite;
        mGameObjects ~= sprite;
    }  

    void makeTower(float x, float y, float w, float h) {
        GameObject tower = makeSprite("tower", "./assets/images/tower_32x32.bmp", x, y, w, h);
        tower.assignScript(new TowerScript(this));
        mTowers ~= tower;
        mGameObjects ~= tower;
    }

    GameObject getNearestBalloon(Vec2f position, float range) {
        GameObject nearest = null;
        float closestDistance = float.max;
        foreach (balloon ; mBalloons) {
            if (balloon is null) {
                continue;
            }
            auto transform = cast(TransformComponent)(balloon.getComponent!(ComponentType.TRANSFORM)());
            if (transform is null) {
                continue;
            }
            Vec2f delta = transform.getPos() - position;
            float distance = cast(float)delta.magnitude();
            if (distance <= range && distance < closestDistance) {
                closestDistance = distance;
                nearest = balloon;
            }
        }
        return nearest;
    }

    void destroyBalloon(GameObject balloon) {
        if (balloon is null) {
            return;
        }
        removeFromArray(mBalloons, balloon);
        queueRemoval(balloon);
    }

    void destroyBullet(GameObject bullet) {
        if (bullet is null) {
            return;
        }
        removeFromArray(mBullets, bullet);
        queueRemoval(bullet);
    }

    void spawnBullet(Vec2f startPos, GameObject target) {
        if (target is null) {
            return;
        }
        GameObject bullet = makeSprite("bullet", "./assets/images/bullet_16x16.bmp", startPos.x, startPos.y, 16, 16);
        bullet.assignScript(new BulletScript(this, target.getId()));
        mBullets ~= bullet;
        mGameObjects ~= bullet;
    }

    GameObject getBalloonById(size_t id) {
        foreach (balloon ; mBalloons) {
            if (balloon !is null && balloon.getId() == id) {
                return balloon;
            }
        }
        return null;
    }

    void processPendingRemovals() {
        foreach (go ; mPendingRemoval) {
            removeFromArray(mGameObjects, go);
        }
        mPendingRemoval.length = 0;
    }

    private:
    // makes a generic sprite 
    GameObject makeSprite(string name, string texturePath, float x, float y, float w, float h) {
        writeln("Creating ", name, " GameObject");
        GameObject go = new GameObject(this);
        writeln(name, " GameObject created succesfully with id ", go.getId());
        go.addComponent!(ComponentType.TRANSFORM)(new TransformComponent(x, y, w, h));
        go.addComponent!(ComponentType.TEXTURE)(new TextureComponent(mRenderer, texturePath));
        return go;
    }

    void queueRemoval(GameObject go) {
        foreach (existing ; mPendingRemoval) {
            if (existing is go) {
                return;
            }
        }
        mPendingRemoval ~= go;
    }

    void removeFromArray(ref GameObject[] arr, GameObject target) {
        for (size_t i = 0; i < arr.length; ++i) {
            if (arr[i] is target) {
                size_t lastIdx = arr.length - 1;
                arr[i] = arr[lastIdx];
                size_t newLength = arr.length - 1;
                arr.length = newLength;
                return;
            }
        }
    }

    void processCurrentWave() {
        // Check if current wave is done
        if (mBalloons.length == 0) {
            if (mWaveIdx < mWaves.length) {
                mWaves[mWaveIdx].start(); // load all balloons in for wave
                mWaveIdx += 1;
            }
        }
    }       
}
