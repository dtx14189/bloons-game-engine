module editor.tileselectoreditor;

import bindbc.sdl;

import std.conv;
import std.stdio : writeln;

import editor.editor;
import scenes.scene;
import scenes.leveleditorscene;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.resourcemanager;
import utility.palette;

class TileSelectorEditor : Editor
{
    const int mWaveLimit = 20;

    Tilemap mTilemap; // reference to current tilemap on canvas

    Palette mPalette;

    int mNumWaves;
    int mSelectedWave;
    int mSaveMap;

    this(Scene scene, SDL_Renderer* renderer, TileSet tileSet)
    {
        super(scene, renderer);

        // Construct palette
        float margin = 40;
        float x = mRect.x + margin;
        float y = mRect.y + margin;
        float w = mRect.w - 2 * margin;
        float h = mRect.h / 2.0 - 2 * margin;
        mPalette = Palette(renderer, tileSet, x, y, w, h);

        mNumWaves = 0;
        mSelectedWave = -1;
        mSaveMap = -1;

        createButtons();
    }

    void createButtons()
    {
        createSaveButtons();

        // Create 'add wave' button
        float addWaveX = mRect.x + mRect.w / 2 + getTextWidth("WAVES", 1.0) / 2 + 5;
        mButtons ~= Button(ButtonType.ADD, addWaveX, mRect.y + mRect.h / 2 - 22, 18, 18, "+");
    }

    void createSaveButtons()
    {
        float startX = mRect.x + 60;
        float y = mRect.y + mRect.h - 25;
        float buttonWidth = 20;
        float buttonHeight = 20;
        float spacing = 25;
        for (int i = 1; i <= 4; ++i)
        {
            mButtons ~= Button(ButtonType.MAP, startX + spacing * (i - 1), y,
                    buttonWidth, buttonHeight, i.to!string, i);
        }
    }

    override void handleInput(SDL_Event event)
    {
        mPalette.handleInput(event);
        switch (event.type)
        {
        case SDL_EVENT_KEY_DOWN:
            if (event.key.key == SDLK_ESCAPE)
            {
                (cast(LevelEditorScene)mScene).mReturnToMenu = true;
            }
            break;
        case SDL_EVENT_MOUSE_MOTION:
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            if (inBounds(mouseX, mouseY))
            {
                foreach (ref button; mButtons)
                {
                    button.mIsHovered = button.contains(mouseX, mouseY);
                }
            }
            break;
        case SDL_EVENT_MOUSE_BUTTON_DOWN:
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                float mouseX = event.button.x;
                float mouseY = event.button.y;
                handleMouseClick(mouseX, mouseY);
            }
            break;
        default:
            break;
        }
    }

    override void update()
    {

    }

    override void render()
    {
        // // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 80, 80, 80, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // render palette
        mPalette.render();

        // Draw buttons
        foreach (ref button; mButtons)
        {
            button.render(mRenderer, 1.0);
        }

        // Draw text "Waves" centered
        float textX = mRect.x + mRect.w / 2 - getTextWidth("WAVES", 1.0) / 2;
        float textY = mRect.y + mRect.h / 2 - 18;
        TextRenderer.renderText(mRenderer, "WAVES", textX, textY);

        // Draw text 'SAVE'
        TextRenderer.renderText(mRenderer, "SAVE", mRect.x + 10, mRect.y + mRect.h - 20);
    }

    void addWaveButton()
    {
        if (mNumWaves >= mWaveLimit)
        {
            return;
        }
        mNumWaves += 1;
        writeln("Adding button for wave ", mNumWaves);
        float margin = 20;
        float startX = mRect.x + margin;
        float startY = mRect.y + mRect.h / 2.0;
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

    int getSelectedTile()
    {
        return mPalette.getSelectedTile();
    }

    bool shouldGoToWaveEditor()
    {
        return mSelectedWave != -1;
    }

    int getSelectedWave()
    {
        return mSelectedWave;
    }

    bool shouldSaveMap()
    {
        return mSaveMap != -1;
    }

    int getMapToSave()
    {
        return mSaveMap;
    }

    void setTilemap(Tilemap tilemap)
    {
        mTilemap = tilemap;
    }

    void reset()
    {
        mSelectedWave = -1;
        mSaveMap = -1;
        mPalette.reset();
    }

protected:
    override void clickButton(ref Button button)
    {
        switch (button.mType)
        {
        case ButtonType.MAP:
            if (mTilemap.isValid())
            {
                mSaveMap = button.mNum;
            }
            else
            {
                createInvalidTilemapPopup();
            }
            break;
        case ButtonType.WAVE:
            if (mTilemap.isValid())
            {
                mSelectedWave = button.mNum;
            }
            else
            {   
                createInvalidTilemapPopup();
            }
            break;
        case ButtonType.ADD:
            addWaveButton();
            break;
        default:
            break;
        }
    }

private:
    bool inBounds(float x, float y)
    {
        return (mRect.x <= x && x < mRect.x + mRect.w && mRect.y <= y && y < mRect.y + mRect.h);
    }

    void createInvalidTilemapPopup() 
    {
        string[] lines;
        lines ~= "--ERROR--";
        lines ~= "NO PATH OR INVALID TILEMAP";
        lines ~= "";
        lines ~= "EVERY PATH MUST STRETCH ACROSS ENTIRE WIDTH"; 
        mScene.mApp.createPopup(lines);
    }
}
