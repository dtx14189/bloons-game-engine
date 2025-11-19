module editor.gameplayeditor;

import bindbc.sdl;

import editor.editor;
import utility.tilemap;

class GameplayEditor : Editor {
    TileSet mTileSet;

    this(SDL_Renderer* renderer, TileSet tileSet) {
        super(renderer);
        mTileSet = tileSet;
    }

    override void handleInput(SDL_Event event) {
        
    }

    override void update() {

    }

    override void render() {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 160, 160, 160, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);
    }
}
