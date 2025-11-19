module editor.gameplayeditor;

import bindbc.sdl;

import editor.editor;
import utility.tilemap;

class GameplayEditor : Editor {
    SDL_Renderer* mRenderer;
    TileSet mTileSet;

    this(SDL_Renderer* renderer, TileSet tileSet) {
        mRenderer = renderer;
        mTileSet = tileSet;
    }

    override void handleInput(SDL_Event event) {
        
    }

    override void update() {

    }

    override void render() {
        
    }
}
