module editor.tileselectoreditor;

import bindbc.sdl;

import std.conv;
import std.stdio : writeln;

import editor.editor;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.palette;

class TileSelectorEditor : Editor {
    Tilemap* mTilemap; // reference to current tilemap on canvas

    Palette mPalette;

    Button[] mButtons;
    int mNumWaves;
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

        mNumWaves = 0;
        mSelectedWave = -1;
        mSaveMap = -1;

        createButtons();  
    }
    
    void createButtons() {
        createSaveButtons();

        // Create 'add wave' button
        float addWaveX = mRect.x + mRect.w / 2 + getTextWidth("WAVES", 1.0) / 2 + 5;
        mButtons ~= Button(ButtonType.ADD, addWaveX, mRect.y + mRect.h / 2 - 22, 18, 18, "+");
    }

    void createSaveButtons() {
        float startX = mRect.x + 60;
        float y = mRect.y + mRect.h - 25;
        float buttonWidth = 20;
        float buttonHeight = 20;
        float spacing = 25;
        for (int i = 1; i <= 4; ++i) {
            mButtons ~= Button(ButtonType.MAP, startX + spacing * (i-1), y, buttonWidth, buttonHeight, i.to!string, i);
        }
    }

    override void handleInput(SDL_Event event) {
        mPalette.handleInput(event);
        if (event.type == SDL_EVENT_MOUSE_MOTION) {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            if (inBounds(mouseX, mouseY)) {
                foreach (ref button ; mButtons) {
                    button.mIsHovered = button.contains(mouseX, mouseY);
                }
            } 
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
                float mouseX = event.button.x;
                float mouseY = event.button.y;
                foreach (ref button ; mButtons) {
                    if (button.contains(mouseX, mouseY)) {
                        if (mTilemap.isValid()) {
                            switch (button.mType) {
                                case ButtonType.MAP:
                                    mSaveMap = button.mNum;
                                    break;
                                case ButtonType.WAVE:
                                    mSelectedWave = button.mNum;
                                    break;
                                default:
                            }
                        } 
                        switch (button.mType) {
                            case ButtonType.ADD:
                                addWaveButton();
                                break;
                            default:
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
        foreach (ref button; mButtons) {
            button.render(mRenderer, 1.0);
        }

        // Draw text "Waves" centered
        float textX = mRect.x + mRect.w / 2 - getTextWidth("WAVES", 1.0) / 2;
        float textY = mRect.y + mRect.h / 2 - 18;
        TextRenderer.renderText(mRenderer, "WAVES", textX, textY);

        // Draw text 'SAVE'
        TextRenderer.renderText(mRenderer, "SAVE", mRect.x + 10, mRect.y + mRect.h - 21);  
    }

    void addWaveButton() {
        mNumWaves += 1;
        writeln("Adding button for wave ", mNumWaves);
        float margin = 20;
        float startX = mRect.x + margin;
        float startY = mRect.y + mRect.h/2.0;
        float size = 25;
        int numCols = 4; // number of buttons in one row
        float spacing = (mRect.w - 2 * margin - numCols * size) / (numCols - 1);

        int row = (mNumWaves - 1) / numCols;
        int col = (mNumWaves - 1) % numCols;
        float x = startX + col * (size + spacing);
        float y = startY + row * (size + spacing);

        mButtons ~= Button(ButtonType.WAVE, x, y, size, size, mNumWaves.to!string, mNumWaves);
        writeln("Succesfully added button for wave ", mNumWaves);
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
