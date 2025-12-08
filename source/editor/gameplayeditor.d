module editor.gameplayeditor;

import bindbc.sdl;

import std.conv;

import editor.editor;
import scenes.scene;
import utility.info;
import utility.tilemap;
import utility.palette;
import utility.textrenderer;
import utility.gui;

class GameplayEditor : Editor
{
    Palette mPalette;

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
    }

    override void handleInput(SDL_Event event)
    {
        mPalette.handleInput(event);
    }

    override void update()
    {

    }

    override void render()
    {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 160, 160, 160, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // render palette
        mPalette.render();

        // render cost of selected tower
        int selectedTower = mPalette.getSelectedTile();
        if (selectedTower != -1)
        {
            ref app = mScene.mApp;
            TowerInfo towerInfo = cast(TowerInfo) app.getInfo("towers",
                    app.getName("towers", selectedTower));
            int cost = towerInfo.mCost;

            string costText = "COSTS " ~ cost.to!string;
            float textX = mRect.x + mRect.w / 2 - getTextWidth(costText, 1.5) / 2;
            float textY = mRect.y + mRect.h / 2;
            SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
            TextRenderer.renderText(mRenderer, costText, textX, textY, 1.5);
        }
    }

    int getSelectedTile()
    {
        return mPalette.getSelectedTile();
    }
}
