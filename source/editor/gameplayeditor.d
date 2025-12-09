module editor.gameplayeditor;

import bindbc.sdl;

import std.conv;

import editor.editor;
import scenes.scene;
import scenes.gameplayscene;
import utility.info;
import utility.tilemap;
import utility.palette;
import utility.textrenderer;
import utility.gui;
import utility.resourcemanager;

class GameplayEditor : Editor
{
    Palette mPalette;
    string mBackgroundImagePath = null; // Path to background image

    this(Scene scene, SDL_Renderer* renderer, TileSet tileSet)
    {
        super(scene, renderer);

        // Construct palette (positioned below the Wave/Money/Health text)
        float margin = 40;
        float topOffset = 70; // Space for game data text at top
        float x = mRect.x + margin;
        float y = mRect.y + topOffset;
        float w = mRect.w - 2 * margin;
        float h = mRect.h / 2.0 - topOffset - margin;
        mPalette = Palette(renderer, tileSet, x, y, w, h);

        mButtons ~= Button(ButtonType.WAVE, mRect.x + mRect.w / 2 - 110 / 2, 445,
                110, 25, "START WAVE");
    }

    override void handleInput(SDL_Event event)
    {
        mPalette.handleInput(event);

        if (event.type == SDL_EVENT_MOUSE_MOTION)
        {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            foreach (ref button; mButtons)
            {
                button.mIsHovered = button.contains(mouseX, mouseY);
            }
        }
        else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN)
        {
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                float mouseX = event.button.x;
                float mouseY = event.button.y;
                handleMouseClick(mouseX, mouseY);
            }
        }
    }

    override void update()
    {

    }

    override void render()
    {
        if (mBackgroundImagePath !is null)
        {
            SDL_Texture* bgTexture = ResourceManager.getInstance()
                .loadImageResource(mRenderer, mBackgroundImagePath);
            SDL_RenderTexture(mRenderer, bgTexture, null, &mRect);
        }
        else
        {
            // Fallback: Create a grey background
            SDL_SetRenderDrawColor(mRenderer, 80, 80, 80, SDL_ALPHA_OPAQUE);
            SDL_RenderFillRect(mRenderer, &mRect);
        }

        // render palette
        mPalette.render();

        // render info of selected tower
        displayInfo(mPalette.getSelectedTile());

        foreach (ref button; mButtons)
        {
            if (button.mType == ButtonType.WAVE)
            {
                if ((cast(GameplayScene) mScene).isWaveReady())
                {
                    if (button.mType == ButtonType.WAVE)
                    {
                        button.render(mRenderer, 1.0);
                    }
                }
            }
            else
            {
                button.render(mRenderer, 1.0);
            }
        }
    }

    int getSelectedTile()
    {
        return mPalette.getSelectedTile();
    }

    void assignBackground(string backgroundImagePath)
    {
        mBackgroundImagePath = backgroundImagePath;
    }

protected:
    override void clickButton(ref Button button)
    {
        switch (button.mType)
        {
        case ButtonType.WAVE:
            if ((cast(GameplayScene) mScene).isWaveReady())
            {
                (cast(GameplayScene) mScene).startWave();
            }
            break;
        default:
            break;
        }
    }

private:
    void displayInfo(int towerIdx)
    {
        if (towerIdx == -1)
        {
            return;
        }
        ref app = mScene.mApp;
        TowerInfo towerInfo = cast(TowerInfo) app.getInfo("towers",
                app.getName("towers", towerIdx));
        int cost = towerInfo.mCost;
        long attackRange = towerInfo.mAttackRange;
        long cooldownMS = towerInfo.mCooldownMS;

        float scale = 1.0;
        string costText = "COSTS " ~ cost.to!string;
        string attackRangeText = "ATTACK RANGE " ~ attackRange.to!string;
        string cooldownMSText = "COOLDOWN " ~ cooldownMS.to!string;
        float textX = mRect.x + 10;
        float textY = mRect.y + mRect.h / 2;
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        TextRenderer.renderText(mRenderer, costText, textX, textY, scale);
        TextRenderer.renderText(mRenderer, attackRangeText, textX, textY + scale * 18, scale);
        TextRenderer.renderText(mRenderer, cooldownMSText, textX, textY + scale * 2 * 18, scale);
    }
}
