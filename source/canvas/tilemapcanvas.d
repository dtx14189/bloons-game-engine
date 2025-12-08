module canvas.tilemapcanvas;

import bindbc.sdl;

import std.stdio : writeln;
import utility.tilemap;
import utility.gui;

// wrapper around tilemap to allow for editing of a tilemap
abstract class TilemapCanvas
{
    SDL_Renderer* mRenderer;
    SDL_FRect mRect;

    int mHoveredRow; // -1 if no hovered row
    int mHoveredCol; // -1 if no hovered col

    Tilemap mTilemap;

    this()
    {
    }

    this(SDL_Renderer* renderer, Tilemap tilemap)
    {
        mRenderer = renderer;
        mRect = SDL_FRect(0, 0, 480, 480);

        mHoveredRow = -1;
        mHoveredCol = -1;

        mTilemap = tilemap;
    }

    abstract void handleInput(SDL_Event event)
    {
    }

    abstract void update()
    {
    }

    abstract void render()
    {
        // Create a blank (white) canvas
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // Draw tiles
        mTilemap.render();

        // Draw border around hovered tile
        if (mHoveredRow != -1 && mHoveredCol != -1)
        {
            SDL_FPoint coords = mTilemap.indicesToCoords(mHoveredRow, mHoveredCol);
            int tileSize = mTilemap.getTileSize();
            float x = mRect.x + coords.x - tileSize / 2.0;
            float y = mRect.y + coords.y - tileSize / 2.0;
            drawRect(mRenderer, x, y, tileSize, tileSize, 2, 0, 255, 255);
        }
    }

    Tilemap getTilemap()
    {
        return mTilemap;
    }

    void save(string filepath)
    {
        mTilemap.save(filepath);
    }

    bool inBounds(float x, float y)
    {
        return (mRect.x <= x && x < mRect.x + mRect.w && mRect.y <= y && y < mRect.y + mRect.h);
    }
}
