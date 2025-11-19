module editor.tileselectoreditor;

import bindbc.sdl;

import std.conv;

import editor.editor;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.palette;

class TileSelectorEditor : Editor {
    Tilemap* mTilemap; // reference to current tilemap on canvas

    Palette mPalette;

    Button[] mButtons;
    int mSelectedWave;
    int mSaveMap;

    this(SDL_Renderer* renderer, TileSet tileSet) {
        super(renderer);

        // Construct palette
        float margin = 40;
        float x = mRect.x + margin;
        float y = mRect.y + margin;
        float w = mRect.w - 2 * margin;
        float h = mRect.h/2.0 - 2 * margin;
        mPalette = Palette(renderer, tileSet, x, y, w, h);

        mSelectedWave = -1;
        mSaveMap = -1;

        createWaveButtons();
        createSaveButtons();   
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
        mPalette.handleInput(event);
        if (event.type == SDL_EVENT_MOUSE_MOTION) {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            if (inBounds(mouseX, mouseY)) {
                foreach (ref button ; mButtons) {
                    button.isHovered = button.contains(mouseX, mouseY);
                }
            } 
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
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
        mPalette.render();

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

    int getSelectedTile() { return mPalette.getSelectedTile(); }

    bool shouldGoToWaveEditor() { return mSelectedWave != -1; }
    int getSelectedWave() { return mSelectedWave; }

    bool shouldSaveMap() { return mSaveMap != -1; }
    int getMapToSave() { return mSaveMap; }

    void setTilemap(Tilemap* tilemap) { mTilemap = tilemap; }

    void reset() {
        mSelectedWave = -1;
        mSaveMap = -1;
        mPalette.reset();
    }

    private:
    bool inBounds(float x, float y) {
        return (mRect.x <= x && x < mRect.x + mRect.w 
                && mRect.y <= y && y < mRect.y + mRect.h);
    }
}
