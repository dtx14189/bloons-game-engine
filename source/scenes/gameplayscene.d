module scenes.gameplayscene;

import bindbc.sdl;

import std.algorithm;
import std.json;
import std.math;
import std.stdio;

import canvas.gameplaycanvas;
import editor.gameplayeditor;
import scenes.scene;
import scripts.balloon;
import scripts.tower;
import scripts.bullet;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.vec2;
import utility.path;
import component;
import gameobject;

class GameplayScene : Scene {
    // abstraction for a wave of ballons
    struct Wave { 
        GameplayScene mScene;

        long mStartTick;
        int mBalloonCount; // total balloon count for the wave
        int mSpawned; // balloons already spawned
        long mInterval;
        Vec2f mSpawnpoint;
        Path mPath;

        this(GameplayScene scene, long startTick, int count, Path path) {
            mScene = scene;
                
            mStartTick = startTick;
            mBalloonCount = count;
            mPath = path;

            mSpawned = 0;
            mInterval = 200;

            Vec2f start = path.getStartLoc();
            mSpawnpoint = Vec2f(start.x - mScene.mGameplayCanvas.getTilemap().getTileSize(), start.y);
        }

        bool spawnBalloon(long curTick) {
            long intervalsPassed  = (curTick - mStartTick) / mInterval;
            if (intervalsPassed >= mSpawned) {
                mScene.makeBalloon(mSpawnpoint.x, mSpawnpoint.y, 40, 40, mPath);
                mSpawned += 1;
            }
            return (mSpawned == mBalloonCount);
        }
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
    int mWaveIdx;

    this(SDL_Renderer* renderer, string filepath) {
        super(renderer);
        writeln("GameplayScene constructor called");
        mReturnToMenu = false;

        loadSceneData(filepath); 
    }

    void loadSceneData(string filepath) {
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        // Create tileset
        writeln("Creating tileset...");
        TileSet tileSet = TileSet("./assets/images/ground.bmp");
        writeln("Tileset created");

        // Create tilemap
        writeln("Creating tilemap...");
        string tilemapFilepath = j["tilemap"].str;
        Tilemap tilemap = new Tilemap(mRenderer, tileSet, tilemapFilepath);
        writeln("Tilemap created successfully!");

        mGameplayEditor = new GameplayEditor(mRenderer, tileSet);
        mGameplayCanvas = new GameplayCanvas(mRenderer, this, tilemap, mGameplayEditor);

        // setup GameObject lists
        mBalloons = [];
        mTowers = [];
        mPendingRemoval = [];
        mBullets = [];

        // Create balloon path
        writeln("Creating balloon path...");
        string pathFilepath = j["path"].str;
        Path path = new Path(pathFilepath);
        writeln("Balloon path created succesfully");

        // start wave of balloons with path
        mWaveIdx = 0;
        if (!path.isEmpty()) {
            mWaves ~= Wave(this, SDL_GetTicks(), 10, path);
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

    override void update() {
        // Game logic will go here
        if (mWaveIdx < mWaves.length && mWaves[mWaveIdx].spawnBalloon(SDL_GetTicks())) {
            mWaveIdx += 1;
        }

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
        
        // Render the tilemap & editor
        mGameplayCanvas.render();
        mGameplayEditor.render();

        // Render game objects
        foreach (ref go ; mGameObjects) {
            go.render();
        }

        drawEsc(mRenderer);
    }

    bool shouldReturnToMenu() {
        return mReturnToMenu;
    }

    // makes a balloon sprite with (x,y) position, width w, and height h
    // Note: this (x,y) position refers to the center of the sprite
    void makeBalloon(float x, float y, float w, float h, Path path) {
        GameObject sprite = makeSprite("balloon", "./assets/images/balloon.bmp", x, y, w, h);
        sprite.assignScript(new BalloonScript(path));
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
}
