module scenes.gameplayscene;

import bindbc.sdl;

import std.algorithm;
import std.json;
import std.math;
import std.stdio;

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
            mSpawnpoint = Vec2f(start.x - mScene.mTilemap.getTileSize(), start.y);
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

    Tilemap mTilemap;
    GameObject[] mGameObjects;
    GameObject[] mBalloons;
    GameObject[] mTowers;
    GameObject[] mBullets;
    GameObject[] mPendingRemoval;
    bool[][] mTowerOccupied;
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
        mTilemap = new Tilemap(mRenderer, tileSet, tilemapFilepath);
        writeln("Tilemap created successfully!");
        mBalloons = [];
        mTowers = [];
        mPendingRemoval = [];
        mTowerOccupied = new bool[][](mTilemap.getNumRows());
        for (int row = 0; row < mTowerOccupied.length; ++row) {
            mTowerOccupied[row] = new bool[](mTilemap.getNumCols());
        }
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
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
                placeTower(cast(float)event.button.x, cast(float)event.button.y);
            }
        }
    }

    override void update() {
        // Game logic will go here
        if (mWaveIdx < mWaves.length && mWaves[mWaveIdx].spawnBalloon(SDL_GetTicks())) {
            mWaveIdx += 1;
        }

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
        
        // Render the tilemap
        try {
            mTilemap.render();
        } catch (Exception e) {
            writeln("ERROR rendering tilemap: ", e.msg);
        }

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

    void placeTower(float mouseX, float mouseY) {
        if (mTilemap is null || mTowerOccupied.length == 0) {
            return;
        }
        SDL_Point tileIdx = mTilemap.coordsToIndices(mouseX, mouseY);
        int row = tileIdx.x;
        int col = tileIdx.y;
        if (!canPlaceTower(row, col)) {
            return;
        }
        SDL_FPoint tileCenter = mTilemap.indicesToCoords(row, col);
        float towerSize = mTilemap.getTileSize();
        makeTower(tileCenter.x, tileCenter.y, towerSize, towerSize);
        mTowerOccupied[row][col] = true;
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

    bool canPlaceTower(int row, int col) {
        if (mTowerOccupied.length == 0) {
            return false;
        }
        if (row < 0 || row >= mTowerOccupied.length) {
            return false;
        }
        if (col < 0 || col >= mTowerOccupied[0].length) {
            return false;
        }
        if (mTilemap.isPathTile(row, col)) {
            return false;
        }
        return !mTowerOccupied[row][col];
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
