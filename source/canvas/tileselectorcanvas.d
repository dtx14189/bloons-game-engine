module canvas.tileselectorcanvas;

import bindbc.sdl;

import canvas.tilemapcanvas;
import leveleditor.tileselectoreditor;
import utility.tilemap;

class TileSelectorCanvas : TilemapCanvas {
    TileSelectorEditor mTileSelectorEditor; // lets us retrieve the selected tile

    this(SDL_Renderer* renderer, Tilemap tilemap, TileSelectorEditor tileSelectorEditor) {
        super(renderer, tilemap);
        mTileSelectorEditor = tileSelectorEditor;
    }

    override void handleInput(SDL_Event event) {
        mHoveredRow = -1;
        mHoveredCol = -1;
        float mouseX, mouseY;
        int mask = SDL_GetMouseState(&mouseX, &mouseY);
        if (inBounds(mouseX, mouseY)) {
            SDL_Point selected = mTilemap.coordsToIndices(mouseX, mouseY);
            mHoveredRow = selected.x;
            mHoveredCol = selected.y;

            if (mask == SDL_BUTTON_LEFT) {
                int selectedTile = mTileSelectorEditor.getSelectedTile();
                if (selectedTile != -1) {
                    mTilemap.setTile(selectedTile, mHoveredRow, mHoveredCol);
                }
            }
        }
    }

    override void update() {}

    override void render() {
        super.render();        
    }
}
