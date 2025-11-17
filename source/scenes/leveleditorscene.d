module scenes.leveleditorscene;

import bindbc.sdl;

import std.stdio : writeln;
import std.json;
import std.file : write;
import std.conv;

import leveleditor.editor;
import leveleditor.tileselectoreditor;
import leveleditor.waveeditor;
import scenes.scene;
import utility.vec2;
import utility.path;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;

struct TilemapCanvas {
    // behaves differently depending on if in TileSelectorEditor or WaveEditor
    EditorState mEditorState;

    SDL_Renderer* mRenderer;
    SDL_FRect mRect;

    Tilemap mTilemap;

    TileSelectorEditor mTileSelectorEditor; // lets us retrieve the selected tile

    int mHoveredRow; // -1 if no hovered row
    int mHoveredCol; // -1 if no hovered col

    Path mPath; // "current" path corresponding to the current wave being edited

    this(SDL_Renderer* renderer, TileSet tileSet, TileSelectorEditor tileSelectorEditor) {
        mRenderer = renderer;
        mRect = SDL_FRect(0, 0, 480, 480);
        mTileSelectorEditor = tileSelectorEditor;

        mHoveredRow = -1;
        mHoveredCol = -1;

        // Create tilemap
        writeln("Creating tilemap...");
        mTilemap = Tilemap(mRenderer, tileSet);
        writeln("Tilemap created succesfully!");
    }

    void handleInput(SDL_Event event) {
        mHoveredRow = -1;
        mHoveredCol = -1;
        float mouseX, mouseY;
        int mask = SDL_GetMouseState(&mouseX, &mouseY);
        if (inBounds(mouseX, mouseY)) {
            SDL_Point selected = mTilemap.coordsToIndices(mouseX, mouseY);
            if (mEditorState == EditorState.TILE_SELECTOR) {
                mHoveredRow = selected.x;
                mHoveredCol = selected.y;

                if (mask == SDL_BUTTON_LEFT) {
                    int selectedTile = mTileSelectorEditor.getSelectedTile();
                    if (selectedTile != -1) {
                        mTilemap.setTile(selectedTile, mHoveredRow, mHoveredCol);
                    }
                }
            } else if (mEditorState == EditorState.WAVE_EDITOR) {
                if (mTilemap.isPathTile(selected.x, selected.y)) {
                    mHoveredRow = selected.x;
                    mHoveredCol = selected.y;
                    if (mask == SDL_BUTTON_LEFT) {
                        // If first point in path, make sure it's on the left side of tilemap
                        if (!mPath.isEmpty() || mTilemap.isValidStartPos(mHoveredRow, mHoveredCol)) {
                            buildPath();
                        }
                    }
                }
            }
        }
    }    

    void update() {

    }

    void render() {
        // Create a blank (white) canvas
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // Draw tiles
        mTilemap.render();

        // Draw border around hovered tile
        if (mHoveredRow != -1 && mHoveredCol != -1) {
            SDL_FPoint coords = mTilemap.indicesToCoords(mHoveredRow, mHoveredCol);
            int tileSize = mTilemap.getTileSize();
            float x = mRect.x + coords.x - tileSize/2.0;
            float y = mRect.y + coords.y - tileSize/2.0;
            drawRect(mRenderer, x, y, tileSize, tileSize, 2, 0, 255, 255);
        }

        // Draw path
        if (mEditorState == EditorState.WAVE_EDITOR) {
            if (mPath is null) {
                writeln("Current path is null");
            } else {
                mPath.render(mRenderer);
            }
        }   
        
        drawEsc(mRenderer);
    }

    void setEditorState(EditorState state) {
        mEditorState = state;
    }

    void setPath(Path path) {
        mPath = path;
    }

    void buildPath() {
        // Find current last point's row and col
        Vec2f lastPointLoc = mPath.getEndLoc();
        if (lastPointLoc.x != -1 && lastPointLoc.y != -1) {
            SDL_Point lastPointRowCol = mTilemap.coordsToIndices(lastPointLoc.x, lastPointLoc.y);
            int lastPointRow = lastPointRowCol.x;
            int lastPointCol = lastPointRowCol.y;

            if (lastPointRow != mHoveredRow || lastPointCol != mHoveredCol) {
                // find shortestPath and append to mPath
                SDL_Point[] shortestPath = mTilemap.findShortestPath(lastPointRow, lastPointCol, mHoveredRow, mHoveredCol);
                if (shortestPath.length == 0) { // if no path, then it's not connected
                    return;
                }
                for (int i = 0; i < shortestPath.length; ++i) {
                    SDL_Point point = shortestPath[i];
                    SDL_FPoint coords = mTilemap.indicesToCoords(point.x, point.y);
                    mPath.addPoint(coords.x, coords.y);
                }
            }  
        }

        SDL_FPoint hoveredCoords = mTilemap.indicesToCoords(mHoveredRow, mHoveredCol);
        mPath.addWaypoint(hoveredCoords.x, hoveredCoords.y);
    }

    void save(int mapIdx) {
        mTilemap.save(mapIdx);
    }

    Tilemap* getTilemap() { return &mTilemap; }

    private:
    bool inBounds(float x, float y) {
        return (mRect.x <= x && x < mRect.x + mRect.w 
                && mRect.y <= y && y < mRect.y + mRect.h);
    }
}

enum EditorState {
    TILE_SELECTOR,
    WAVE_EDITOR
}

class LevelEditorScene : Scene {
    Editor mCurrentEditor;
    TilemapCanvas mTilemapCanvas;
    bool mReturnToMenu;

    TileSelectorEditor mTileSelectorEditor;
    WaveEditor mWaveEditor;

    EditorState mEditorState;

    this(SDL_Renderer* renderer, string filepath) {
        super(renderer);
        writeln("LevelEditorScene constructor called");
        mReturnToMenu = false;

        // Create tileset
        writeln("Creating tileset...");
        TileSet tileSet = TileSet("./assets/images/ground.bmp");
        writeln("Tileset created");

        mTileSelectorEditor = new TileSelectorEditor(mRenderer, tileSet);
        mWaveEditor = new WaveEditor(mRenderer);
        mTilemapCanvas = TilemapCanvas(renderer, tileSet, mTileSelectorEditor);

        mTileSelectorEditor.setTilemap(mTilemapCanvas.getTilemap());
        mWaveEditor.setTilemap(mTilemapCanvas.getTilemap());
        

        mCurrentEditor = mTileSelectorEditor;
    }

    override void handleInput(SDL_Event event) {
        // ESC to return to menu
        if (event.type == SDL_EVENT_KEY_DOWN) {
            if (event.key.key == SDLK_ESCAPE) {
                mReturnToMenu = true;
            }
        }

        mCurrentEditor.handleInput(event);
        mTilemapCanvas.handleInput(event);
    }

    override void update() {
        mCurrentEditor.update();
        mTilemapCanvas.update();

        // Check for editor transitions
        if (mEditorState == EditorState.TILE_SELECTOR) {
            TileSelectorEditor tileSelectorEditor = cast(TileSelectorEditor)mCurrentEditor;
            if (tileSelectorEditor !is null) {
                if (tileSelectorEditor.shouldGoToWaveEditor()) {
                    switchToWaveEditor();
                } else if (tileSelectorEditor.shouldSaveMap()) {
                    saveMap(tileSelectorEditor.getMapToSave());
                }
            }
        } else if (mEditorState == EditorState.WAVE_EDITOR) {
            WaveEditor waveEditor = cast(WaveEditor)mCurrentEditor;
            if (waveEditor !is null) {
                if (waveEditor.shouldReturnToTileSelectorEditor()) {
                    switchToTileSelectorEditor();
                }
            }
        }
    }

    override void render() {
        mCurrentEditor.render();
        mTilemapCanvas.render();
    }

    void switchToWaveEditor() {
        writeln("Switching to wave editor");
        mWaveEditor.reset();
        mCurrentEditor = mWaveEditor;
        mTilemapCanvas.setPath(mWaveEditor.getPath());
        setEditorState(EditorState.WAVE_EDITOR);
        writeln("Swtiched to wave editor");
    }

    void switchToTileSelectorEditor() {
        writeln("Switching to tile selector editor");
        mTileSelectorEditor.reset();
        mCurrentEditor = mTileSelectorEditor;
        setEditorState(EditorState.TILE_SELECTOR);
        writeln("Switched to tile selector editor");
    }

    void saveMap(int mapIdx) {
        writeln("Saving map "~mapIdx.to!string);
        // save tilemap
        writeln("Saving tilemap...");
        mTilemapCanvas.save(mapIdx);
        writeln("Successfully saved tilemap");

        // save wave information
        writeln("Saving wave information...");
        mWaveEditor.save(mapIdx);
        writeln("Successfully saved wave information");

        string directory = "./assets/jsons/map"~(mapIdx+1).to!string~"/";

        JSONValue j;
        j["tilemap"] = JSONValue(directory~"tilemap.json");
        j["path"] = JSONValue(directory~"path.json");

        write(directory~"level.json", j.toString);

        mTileSelectorEditor.reset();
        writeln("Succesfully saved map "~mapIdx.to!string);
    }

    bool shouldReturnToMenu() {
        return mReturnToMenu;
    }

    void reset() {
        mReturnToMenu = false;
        switchToTileSelectorEditor();
    }

    void setEditorState(EditorState state) {
        mTilemapCanvas.setEditorState(state);
        mEditorState = state;
    }
}
