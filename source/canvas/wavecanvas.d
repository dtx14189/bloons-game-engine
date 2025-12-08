module canvas.wavecanvas;

import bindbc.sdl;

import canvas.tilemapcanvas;
import editor.waveeditor;
import utility.tilemap;
import utility.vec2;

class WaveCanvas : TilemapCanvas
{
    WaveEditor mWaveEditor; // lets us retrieve the path being edited

    this(SDL_Renderer* renderer, Tilemap tilemap)
    {
        super(renderer, tilemap);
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
            if (mTilemap.isPathTile(selected.x, selected.y))
            {
                mHoveredRow = selected.x;
                mHoveredCol = selected.y;
                if (mask == SDL_BUTTON_LEFT)
                {
                    // If first point in path, make sure it's on the left side of tilemap
                    if (!mWaveEditor.getPath().isEmpty()
                            || mTilemap.isValidStartPos(mHoveredRow, mHoveredCol))
                    {
                        buildPath();
                    }
                }
            }
        }
    }

    void buildPath()
    {
        // Find current last point's row and col
        Vec2f lastPointLoc = mWaveEditor.getPath.getEndLoc();
        if (lastPointLoc.x != -1 && lastPointLoc.y != -1)
        {
            SDL_Point lastPointRowCol = mTilemap.coordsToIndices(lastPointLoc.x, lastPointLoc.y);
            int lastPointRow = lastPointRowCol.x;
            int lastPointCol = lastPointRowCol.y;

            if (lastPointRow != mHoveredRow || lastPointCol != mHoveredCol)
            {
                // find shortestPath and append to mPath
                SDL_Point[] shortestPath = mTilemap.findShortestPath(lastPointRow,
                        lastPointCol, mHoveredRow, mHoveredCol);
                if (shortestPath == null)
                { // if no path, then it's not connected
                    return;
                }
                for (int i = 0; i + 1 < shortestPath.length; ++i)
                {
                    SDL_Point point = shortestPath[i];
                    SDL_FPoint coords = mTilemap.indicesToCoords(point.x, point.y);
                    mWaveEditor.getPath().addPoint(coords.x, coords.y);
                }
            }
        }

        SDL_FPoint hoveredCoords = mTilemap.indicesToCoords(mHoveredRow, mHoveredCol);
        mWaveEditor.getPath().addWaypoint(hoveredCoords.x, hoveredCoords.y);
    }

    override void update()
    {
    }

    override void render()
    {
        super.render();
    }

    void setWaveEditor(WaveEditor waveEditor)
    {
        mWaveEditor = waveEditor;
    }
}
