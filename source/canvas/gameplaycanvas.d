module canvas.gameplaycanvas;

import bindbc.sdl;

import canvas.tilemapcanvas;
import editor.gameplayeditor;
import scenes.gameplayscene;
import utility.tilemap;

class GameplayCanvas : TilemapCanvas
{
    GameplayScene mGameplayScene;
    GameplayEditor mGameplayEditor;
    bool[][] mTowerOccupied;

    this(SDL_Renderer* renderer, GameplayScene gameplayScene, Tilemap tilemap,
            GameplayEditor gameplayEditor)
    {
        super(renderer, tilemap);
        mGameplayScene = gameplayScene;
        mGameplayEditor = gameplayEditor;
        mTowerOccupied = new bool[][](tilemap.getNumRows());
        for (int row = 0; row < mTowerOccupied.length; ++row)
        {
            mTowerOccupied[row] = new bool[](tilemap.getNumCols());
        }
    }

    override void handleInput(SDL_Event event)
    {
        if (event.type == SDL_EVENT_MOUSE_MOTION)
        {
            mHoveredRow = -1;
            mHoveredCol = -1;

            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            SDL_Point hovered = mTilemap.coordsToIndices(mouseX, mouseY);
            if (inBounds(mouseX, mouseY) && canPlaceTower(hovered.x, hovered.y))
            {
                mHoveredRow = hovered.x;
                mHoveredCol = hovered.y;
            }
        }
        else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN)
        {
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                int selectedTile = mGameplayEditor.getSelectedTile();
                if (selectedTile != -1)
                {
                    placeTower(selectedTile, cast(float) event.button.x, cast(float) event.button.y);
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

private:
    void placeTower(int towerIdx, float mouseX, float mouseY)
    {
        if (mTilemap is null || mTowerOccupied.length == 0)
        {
            return;
        }
        SDL_Point tileIdx = mTilemap.coordsToIndices(mouseX, mouseY);
        int row = tileIdx.x;
        int col = tileIdx.y;
        if (!canPlaceTower(row, col))
        {
            return;
        }
        if (!mGameplayScene.canAffordTower(towerIdx))
        {
            return;
        }
        SDL_FPoint tileCenter = mTilemap.indicesToCoords(row, col);
        float towerSize = mTilemap.getTileSize();
        mGameplayScene.makeTower(towerIdx, tileCenter.x, tileCenter.y, towerSize, towerSize);
        mTowerOccupied[row][col] = true;
    }

    bool canPlaceTower(int row, int col)
    {
        if (mTowerOccupied.length == 0)
        {
            return false;
        }
        if (row < 0 || row >= mTowerOccupied.length)
        {
            return false;
        }
        if (col < 0 || col >= mTowerOccupied[0].length)
        {
            return false;
        }
        if (mTilemap.isPathTile(row, col))
        {
            return false;
        }
        return !mTowerOccupied[row][col];
    }
}
