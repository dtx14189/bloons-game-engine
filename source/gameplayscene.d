module gameplayscene;

import bindbc.sdl;
import scene;
import tilemap;
import gameobject;
import textrenderer;
import std.stdio;

class GameplayScene : Scene {
    Tilemap mTilemap;
    GameObject[] mGameObjects;
    int mMapIndex;
    bool mReturnToMenu;

    this(SDL_Renderer* renderer, int mapIndex) {
        super(renderer);
        writeln("GameplayScene constructor called with map ", mapIndex);
        mMapIndex = mapIndex;
        mReturnToMenu = false;

        // Create tileset
        writeln("Creating tileset...");
        TileSet tileSet = TileSet("./assets/images/ground.bmp");
        writeln("Tileset created");
        
        // Create tilemap
        writeln("Creating tilemap...");
        mTilemap = Tilemap(renderer, tileSet, mapIndex);
        writeln("Tilemap created successfully!");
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
}