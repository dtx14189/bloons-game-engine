module leveleditor.tileselectoreditor;

import bindbc.sdl;

import std.math;
import std.conv;

import leveleditor.editor;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;

class TileSelectorEditor : Editor {
    SDL_Renderer* mRenderer;
    SDL_FRect mRect;

    Tilemap* mTilemap; // reference to current tilemap on canvas
    TileSet mTileSet;

    int mTileSize;
    
    SDL_FRect mPaletteRect;
    int mPaletteRows;
    int mPaletteCols;

    int mSelectedTile;
    int mHoveredRow; // -1 if no hovered row
    int mHoveredCol; // -1 if no hovered col
    SDL_FRect[int] mTileToPaletteLoc; // map from tileIdx to location on palette

    int mSelectedWave;
    int mSaveMap;

    Button[] mButtons;

    this(SDL_Renderer* renderer, TileSet tileSet) {
        mRenderer = renderer;
        mRect = SDL_FRect(480, 0, 160, 480);
        mTileSet = tileSet;
        mSelectedTile = -1;
        mHoveredRow = -1;
        mHoveredCol = -1;

        mSelectedWave = -1;
        mSaveMap = -1;

        mTileSize = 40;
        createPalette();
        createWaveButtons();
        createSaveButtons();   
    }

    void createPalette() {
        mPaletteRect.x = mRect.x + mTileSize;
        mPaletteRect.y = mRect.y + mTileSize;
        mPaletteRect.w = mRect.w - 2 * mTileSize;
        mPaletteRect.h = mRect.h/2.0 - 2 * mTileSize;

        mPaletteRows = cast(int)(mPaletteRect.h) / mTileSize;
        mPaletteCols = cast(int)(mPaletteRect.w) / mTileSize;

        for (int i = 0; i < mTileSet.getNumTiles(); ++i) {
            int row = i / mPaletteCols;
            int col = i % mPaletteCols;
            float tileX = mPaletteRect.x + col * mTileSize;
            float tileY = mPaletteRect.y + row * mTileSize;
            mTileToPaletteLoc[i] = SDL_FRect(tileX, tileY, mTileSize, mTileSize);
        }
    }

    void createWaveButtons() {
        // Create wave selector buttons
        float centerX = mRect.x + mRect.w/2.0;
        float startY = mRect.y + mRect.h/2.0;
        float buttonWidth = 110;
        float buttonHeight = 30;
        float spacing = buttonHeight + 10;

        mButtons ~= Button(centerX - buttonWidth/2, startY, buttonWidth, buttonHeight, "WAVE 1", -1, 0);
        // mButtons ~= Button(centerX - buttonWidth/2, startY + spacing, buttonWidth, buttonHeight, "WAVE 2", -1, 1);
    }

    void createSaveButtons() {
        float startX = mRect.x + 60;
        float y = mRect.y + mRect.h - 25;
        float buttonWidth = 20;
        float buttonHeight = 20;
        float spacing = 25;
        for (int i = 0; i <= 3; ++i) {
            mButtons ~= Button(startX + spacing * i, y, buttonWidth, buttonHeight, (i+1).to!string, i, -1);
        }
    }

    override void handleInput(SDL_Event event) {
        if (event.type == SDL_EVENT_MOUSE_MOTION) {
            mHoveredRow = -1;
            mHoveredCol = -1;

            float mouseX = event.motion.x;
            float mouseY = event.motion.y;

            if (inBounds(mouseX, mouseY)) {
                mHoveredRow = cast(int)(floor((mouseY - mPaletteRect.y) / mTileSize));
                mHoveredCol = cast(int)(floor((mouseX - mPaletteRect.x) / mTileSize));
                if (mHoveredRow < 0 || mHoveredCol < 0 || mHoveredRow * mPaletteCols + mHoveredCol >= mTileSet.getNumTiles()) {
                    mHoveredRow = -1;
                    mHoveredCol = -1;
                }

                foreach (ref button ; mButtons) {
                    button.isHovered = button.contains(mouseX, mouseY);
                }
            } 
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
                if (mHoveredRow != -1 && mHoveredCol != -1) {
                    mSelectedTile = mHoveredRow * mPaletteCols + mHoveredCol;
                    if (!mTileSet.isValidTile(mSelectedTile)) {
                        mSelectedTile = -1;
                    }
                }

                float mouseX = event.button.x;
                float mouseY = event.button.y;

                foreach (ref button ; mButtons) {
                    if (button.contains(mouseX, mouseY)) {
                        if (mTilemap.isValid()) {
                            if (button.waveIndex >= 0) { // Wave button clicked   
                                mSelectedWave = button.waveIndex;
                            } else if (button.mapIndex >= 0) { // map save button clicked
                                mSaveMap = button.mapIndex;
                            }
                        } else {
                            // TODO: popup error window
                            // SDL_Window* invalidTilemapPopup = SDL_CreateWindow("Invalid Tilemap", 320, 240, SDL_WINDOW_POPUP_MENU);
                            // import app;
                            // SDL_SetWindowParent(invalidTilemapPopup, g.mApp.mWindow);
                            // SDL_ShowWindow(invalidTilemapPopup);
                            // SDL_Renderer* renderer = SDL_CreateRenderer(invalidTilemapPopup, null);
                            // SDL_SetRenderDrawColor(renderer, 255, 0, 255, SDL_ALPHA_OPAQUE);
                            // SDL_RenderClear(renderer);
                            // SDL_RenderPresent(renderer);
                            // SDL_Delay(5_000);
                            // SDL_DestroyRenderer(renderer);
                            // SDL_DestroyWindow(invalidTilemapPopup);
                        }
                    }
                }
            }
        }
    }

    override void update() {

    }

    override void render() {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 160, 160, 160, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // render palette
        foreach (tileIdx, loc ; mTileToPaletteLoc) {
            mTileSet.renderTile(mRenderer, tileIdx, loc.x, loc.y, loc.w);
        }

        // Draw border around hovered tile
        if (mHoveredRow != -1 && mHoveredCol != -1) {
            int hoveredTile = mHoveredRow * mPaletteCols + mHoveredCol;
            SDL_FRect loc = mTileToPaletteLoc[hoveredTile];
            drawRect(mRenderer, loc.x, loc.y, loc.w, loc.h, 2, 0, 255, 255);
        }

        // Draw border around selected tile
        if (mSelectedTile in mTileToPaletteLoc) {
            SDL_FRect loc = mTileToPaletteLoc[mSelectedTile];
            drawRect(mRenderer, loc.x, loc.y, loc.w, loc.h, 2, 255, 0, 0);
        }

        // Draw buttons
        drawButtons(mRenderer, mButtons);

        // Draw button text
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE); // White text
        foreach (ref button; mButtons) {
            if (button.waveIndex >= 0) {
                float textX = button.rect.x + 28;
                float textY = button.rect.y + button.rect.h / 2 - 6;
                TextRenderer.renderText(mRenderer, button.text, textX, textY, 1.0);
            } else if (button.mapIndex >= 0) {
                float textX = button.rect.x + 6;
                float textY = button.rect.y + button.rect.h / 2 - 6;
                TextRenderer.renderText(mRenderer, button.text, textX, textY, 1.0);
            }
        } 

        // Draw text 'SAVE'
        TextRenderer.renderText(mRenderer, "SAVE", mRect.x + 10, mRect.y + mRect.h - 21);  
    }

    int getSelectedTile() { return mSelectedTile; }

    bool shouldGoToWaveEditor() { return mSelectedWave != -1; }
    int getSelectedWave() { return mSelectedWave; }

    bool shouldSaveMap() { return mSaveMap != -1; }
    int getMapToSave() { return mSaveMap; }

    void setTilemap(Tilemap* tilemap) { mTilemap = tilemap; }

    void reset() {
        mSelectedWave = -1;
        mSaveMap = -1;
        mSelectedTile = -1;
    }

    private:
    bool inBounds(float x, float y) {
        return (mRect.x <= x && x < mRect.x + mRect.w 
                && mRect.y <= y && y < mRect.y + mRect.h);
    }
}
