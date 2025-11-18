module scenes.gameplayscene;

import bindbc.sdl;

import std.algorithm;
import std.json;
import std.stdio;

import scenes.scene;
import scripts.balloon;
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
    }

    override void update() {
        // Game logic will go here
        if (mWaveIdx < mWaves.length && mWaves[mWaveIdx].spawnBalloon(SDL_GetTicks())) {
            mWaveIdx += 1;
        }

        foreach (ref go ; mGameObjects) {
            go.update();
        }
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
        GameObject sprite = makeSprite("balloon", x, y, w, h);
        sprite.assignScript(new BalloonScript(path));
        mGameObjects ~= sprite;
    }  

    private:
    // makes a generic sprite 
    GameObject makeSprite(string name, float x, float y, float w, float h) {
        writeln("Creating ", name, " GameObject");
        GameObject go = new GameObject(this);
        writeln(name, " GameObject created succesfully with id ", go.getId());
        go.addComponent!(ComponentType.TRANSFORM)(new TransformComponent(x, y, w, h));
        go.addComponent!(ComponentType.TEXTURE)(new TextureComponent(mRenderer, "./assets/images/balloon.bmp")); // file path is hard coded for now
        return go;
    }
}
