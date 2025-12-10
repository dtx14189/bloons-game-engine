module canvas.tileselectorcanvas;

import bindbc.sdl;

import canvas.tilemapcanvas;
import editor.tileselectoreditor;
import utility.tilemap;

class TileSelectorCanvas : TilemapCanvas
{
    TileSelectorEditor mTileSelectorEditor; // lets us retrieve the selected tile
    bool mIsDirty; // just like 'dirty bit', it indicates if modified

    this(SDL_Renderer* renderer, Tilemap tilemap, TileSelectorEditor tileSelectorEditor)
    {
        super(renderer, tilemap);
        mTileSelectorEditor = tileSelectorEditor;
        mIsDirty = false;
    }

    override void handleInput(SDL_Event event)
    {
        mHoveredRow = -1;
        mHoveredCol = -1;
        float mouseX, mouseY;
        int mask = SDL_GetMouseState(&mouseX, &mouseY);
        if (inBounds(mouseX, mouseY))
        {
            SDL_Point selected = mTilemap.coordsToIndices(mouseX, mouseY);
            mHoveredRow = selected.x;
            mHoveredCol = selected.y;

            if (mask == SDL_BUTTON_LEFT)
            {
                int selectedTile = mTileSelectorEditor.getSelectedTile();
                if (selectedTile != -1)
                {
                    // mark as dirty if placed path tile or replaced tile is path
                    if (mTileSelectorEditor.mTilemap.mTileSet.checkTileName(selectedTile, "path")
                        || mTileSelectorEditor.mTilemap.isPathTile(mHoveredRow, mHoveredCol))
                    {
                        mIsDirty = true;
                    }
                    mTilemap.setTile(selectedTile, mHoveredRow, mHoveredCol);
                }
            }
        }
    }

    override void update()
    {
    }

    override void render()
    {
        super.render();
    }
}
