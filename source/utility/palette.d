module utility.palette;

import bindbc.sdl;

import std.math;

import utility.tilemap;
import utility.gui;

struct Palette
{
    SDL_Renderer* mRenderer;
    TileSet mTileSet;
    int mTileSize;

    SDL_FRect mRect;
    int mRows;
    int mCols;

    SDL_FRect[int] mTileToPaletteLoc; // map from tileIdx to location on palette
    int mSelectedTile;
    int mHoveredRow; // -1 if no hovered row
    int mHoveredCol; // -1 if no hoveredCol

    this(SDL_Renderer* renderer, TileSet tileSet, float x, float y, float w, float h)
    {
        mRenderer = renderer;
        mTileSet = tileSet;
        mTileSize = 40;

        mRect = SDL_FRect(x, y, w, h);
        mRows = cast(int)(mRect.h) / mTileSize;
        mCols = cast(int)(mRect.w) / mTileSize;

        for (int i = 0; i < mTileSet.getNumTiles(); ++i)
        {
            int row = i / mCols;
            int col = i % mCols;
            float tileX = mRect.x + col * mTileSize;
            float tileY = mRect.y + row * mTileSize;
            mTileToPaletteLoc[i] = SDL_FRect(tileX, tileY, mTileSize, mTileSize);
        }

        mSelectedTile = -1;
        mHoveredRow = -1;
        mHoveredCol = -1;
    }

    void handleInput(SDL_Event event)
    {
        if (event.type == SDL_EVENT_MOUSE_MOTION)
        {
            mHoveredRow = -1;
            mHoveredCol = -1;

            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            if (inBounds(mouseX, mouseY))
            {
                mHoveredRow = cast(int)(floor((mouseY - mRect.y) / mTileSize));
                mHoveredCol = cast(int)(floor((mouseX - mRect.x) / mTileSize));
                int hoveredTileIdx = mHoveredRow * mCols + mHoveredCol;
                if (mHoveredRow < 0 || mHoveredCol < 0 || !mTileSet.isValidTile(hoveredTileIdx))
                {
                    mHoveredRow = -1;
                    mHoveredCol = -1;
                }
            }
        }
        else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN)
        {
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                if (mHoveredRow != -1 && mHoveredCol != -1)
                {
                    mSelectedTile = mHoveredRow * mCols + mHoveredCol;
                }
            }
        }
    }

    void render()
    {
        // Render palette
        foreach (tileIdx, loc; mTileToPaletteLoc)
        {
            mTileSet.renderTile(mRenderer, tileIdx, loc.x, loc.y, loc.w);
        }

        // Draw border around hovered tile
        if (mHoveredRow != -1 && mHoveredCol != -1)
        {
            int hoveredTile = mHoveredRow * mCols + mHoveredCol;
            SDL_FRect loc = mTileToPaletteLoc[hoveredTile];
            drawRect(mRenderer, loc.x, loc.y, loc.w, loc.h, 2, 0, 255, 255);
        }

        // Draw border around selected tile
        if (mSelectedTile in mTileToPaletteLoc)
        {
            SDL_FRect loc = mTileToPaletteLoc[mSelectedTile];
            drawRect(mRenderer, loc.x, loc.y, loc.w, loc.h, 2, 255, 0, 0);
        }
    }

    int getSelectedTile()
    {
        return mSelectedTile;
    }

    void reset()
    {
        mSelectedTile = -1;
    }

private:
    bool inBounds(float x, float y)
    {
        return (mRect.x <= x && x < mRect.x + mRect.w && mRect.y <= y && y < mRect.y + mRect.h);
    }
}
