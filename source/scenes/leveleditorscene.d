module scenes.leveleditorscene;

import bindbc.sdl;

import std.stdio : writeln;
import std.json;
import std.file : write;
import std.conv;

import canvas.tilemapcanvas;
import canvas.tileselectorcanvas;
import canvas.wavecanvas;
import editor.editor;
import editor.tileselectoreditor;
import editor.waveeditor;
import scenes.scene;
import utility.gui;
import utility.tilemap;

enum EditorState {
    TILE_SELECTOR,
    WAVE_EDITOR
}

class LevelEditorScene : Scene {
    bool mReturnToMenu;
    EditorState mEditorState;

    Editor mCurrentEditor;
    TilemapCanvas mCurrentCanvas;

    TileSelectorEditor mTileSelectorEditor;
    TileSelectorCanvas mTileSelectorCanvas;

    WaveEditor mWaveEditor;
    WaveCanvas mWaveCanvas;

    this(SDL_Renderer* renderer, string filepath) {
        super(renderer);
        writeln("LevelEditorScene constructor called");
        mReturnToMenu = false;

        // Create tileset
        writeln("Creating ground tileset...");
        TileSet groundTileSet = TileSet("./assets/jsons/tilesets/ground.json");
        writeln("Ground tileset created");

        // Create tilemap
        writeln("Creating tilemap...");
        Tilemap tilemap = new Tilemap(mRenderer, groundTileSet);
        writeln("Tilemap created succesfully");

        mTileSelectorEditor = new TileSelectorEditor(mRenderer, groundTileSet);
        mTileSelectorCanvas = new TileSelectorCanvas(mRenderer, tilemap, mTileSelectorEditor);
        mTileSelectorEditor.setTilemap(mTileSelectorCanvas.getTilemap());

        mWaveEditor = new WaveEditor(mRenderer);
        mWaveCanvas = new WaveCanvas(mRenderer, tilemap, mWaveEditor);
        mWaveEditor.setTilemap(mWaveCanvas.getTilemap());

        mCurrentEditor = mTileSelectorEditor;
        mCurrentCanvas = mTileSelectorCanvas;
    }

    override void handleInput(SDL_Event event) {
        // ESC to return to menu
        if (event.type == SDL_EVENT_KEY_DOWN) {
            if (event.key.key == SDLK_ESCAPE) {
                mReturnToMenu = true;
            }
        }

        mCurrentEditor.handleInput(event);
        mCurrentCanvas.handleInput(event);
    }

    override void update() {
        mCurrentEditor.update();
        mCurrentCanvas.update();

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
        mCurrentCanvas.render();
        mCurrentEditor.render();
        
        // draw Esc
        drawEsc(mRenderer);
    }

    void switchToWaveEditor() {
        writeln("Switching to wave editor");
        mWaveEditor.reset();
        mCurrentEditor = mWaveEditor;
        mCurrentCanvas = mWaveCanvas;
        mEditorState = EditorState.WAVE_EDITOR;
        writeln("Swtiched to wave editor");
    }

    void switchToTileSelectorEditor() {
        writeln("Switching to tile selector editor");
        mTileSelectorEditor.reset();
        mCurrentEditor = mTileSelectorEditor;
        mCurrentCanvas = mTileSelectorCanvas;
        mEditorState = EditorState.TILE_SELECTOR;
        writeln("Switched to tile selector editor");
    }

    void saveMap(int mapIdx) {
        writeln("Saving map "~mapIdx.to!string);
        // save tilemap
        writeln("Saving tilemap...");
        mCurrentCanvas.save(mapIdx);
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
}
