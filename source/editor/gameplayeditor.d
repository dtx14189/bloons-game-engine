module editor.gameplayeditor;

import bindbc.sdl;

import editor.editor;
import utility.tilemap;
import utility.palette;

class GameplayEditor : Editor {
    Palette mPalette;

    this(SDL_Renderer* renderer, TileSet tileSet) {
        super(renderer);

        // Construct palette
        float margin = 40;
        float x = mRect.x + margin;
        float y = mRect.y + margin;
        float w = mRect.w - 2 * margin;
        float h = mRect.h/2.0 - 2 * margin;
        mPalette = Palette(renderer, tileSet, x, y, w, h);
    }

    override void handleInput(SDL_Event event) {
        mPalette.handleInput(event);
    }

    override void update() {

    }

    override void render() {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 160, 160, 160, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // render palette
        mPalette.render();
    }

    int getSelectedTile() { return mPalette.getSelectedTile(); }
}
