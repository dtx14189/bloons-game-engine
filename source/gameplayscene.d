module gameplayscene;

import bindbc.sdl;

import std.algorithm;
import std.json;

import scene;
import tilemap;
import gameobject;
import textrenderer;
import std.stdio;
import component;
import scripts.balloon;

class GameplayScene : Scene {
    Tilemap mTilemap;
    GameObject[] mGameObjects;
    bool mReturnToMenu;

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

        // parse json for tilemap
        writeln("Parsing json to construct tilemap...");
        int[][] grid;
        foreach (rowJson ; j["tilemap"].array) {
            int[] row;
            foreach (cell ; rowJson.array) {
                row ~= cast(int)(cell.integer);
            }
            grid ~= row;
        }
        writeln("Finished parsing json for tilemap");

        // Create tilemap
        writeln("Creating tilemap...");
        mTilemap = Tilemap(mRenderer, tileSet, grid);
        writeln("Tilemap created successfully!");

        // parse json for balloon path
        writeln("Parsing json to construct balloon path");
        Path path = new Path();
        foreach (indices ; j["path"].array) {
            int r = cast(int)(indices.array[0].integer);
            int c = cast(int)(indices.array[1].integer);
            SDL_FPoint coords = mTilemap.tilemapIndicesToCoords(r, c);
            path.addPoint(coords.x, coords.y);
        }
        writeln("Finished parsing json for balloon path");

        // add balloons with path
        makeBalloon(0, 0, 40, 40, path);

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

        // Draw ESC hint background
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        SDL_FRect hintRect = SDL_FRect(10, 10, 140, 25);
        SDL_RenderFillRect(mRenderer, &hintRect);
        
        // Draw hint border
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderRect(mRenderer, &hintRect);
        
        // Draw text "PRESS ESC"
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        TextRenderer.renderText(mRenderer, "PRESS ESC", 18, 16, 0.8);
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
