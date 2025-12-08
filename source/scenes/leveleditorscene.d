module scenes.leveleditorscene;

import bindbc.sdl;

import std.stdio : writeln;
import std.json;
import std.file : write, mkdirRecurse;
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
import gameapplication;

enum EditorState
{
    TILE_SELECTOR,
    WAVE_EDITOR
}

class LevelEditorScene : Scene
{
    bool mReturnToMenu;
    EditorState mEditorState;

    Editor mCurrentEditor;
    TilemapCanvas mCurrentCanvas;

    TileSelectorEditor mTileSelectorEditor;
    TileSelectorCanvas mTileSelectorCanvas;

    WaveEditor[int] mWaveEditors; // waveNo -> waveEditor, waveNo starts at 1
    WaveCanvas mWaveCanvas;

    this(GameApplication* app, SDL_Renderer* renderer, string filepath)
    {
        super(app, renderer);
        writeln("LevelEditorScene constructor called");
        mReturnToMenu = false;

        // Create tilemap
        writeln("Creating tilemap...");
        Tilemap tilemap = new Tilemap(mRenderer, mApp.getTileSet("ground"));
        writeln("Tilemap created succesfully");

        mTileSelectorEditor = new TileSelectorEditor(this, mRenderer, mApp.getTileSet("ground"));
        mTileSelectorCanvas = new TileSelectorCanvas(mRenderer, tilemap, mTileSelectorEditor);
        mTileSelectorEditor.setTilemap(mTileSelectorCanvas.getTilemap());

        mWaveCanvas = new WaveCanvas(mRenderer, tilemap);

        mCurrentEditor = mTileSelectorEditor;
        mCurrentCanvas = mTileSelectorCanvas;
    }

    override void handleInput(SDL_Event event)
    {
        // ESC to return to menu
        if (event.type == SDL_EVENT_KEY_DOWN)
        {
            if (event.key.key == SDLK_ESCAPE)
            {
                mReturnToMenu = true;
            }
        }

        mCurrentEditor.handleInput(event);
        mCurrentCanvas.handleInput(event);
    }

    override void update()
    {
        mCurrentEditor.update();
        mCurrentCanvas.update();

        // Check for dirty bit in tileSelectorCanvas
        if (mEditorState == EditorState.TILE_SELECTOR)
        {
            if (mTileSelectorCanvas.mIsDirty)
            {
                foreach (_, ref waveEditor; mWaveEditors)
                {
                    waveEditor.clearPath();
                }
                mTileSelectorCanvas.mIsDirty = false;
            }
        }

        // Check for editor transitions
        if (mEditorState == EditorState.TILE_SELECTOR)
        {
            TileSelectorEditor tileSelectorEditor = cast(TileSelectorEditor) mCurrentEditor;
            if (tileSelectorEditor !is null)
            {
                if (tileSelectorEditor.shouldGoToWaveEditor())
                {
                    switchToWaveEditor(tileSelectorEditor.getSelectedWave());
                }
                else if (tileSelectorEditor.shouldSaveMap())
                {
                    saveMap(tileSelectorEditor.getMapToSave());
                }
            }
        }
        else if (mEditorState == EditorState.WAVE_EDITOR)
        {
            WaveEditor waveEditor = cast(WaveEditor) mCurrentEditor;
            if (waveEditor !is null)
            {
                if (waveEditor.shouldReturnToTileSelectorEditor())
                {
                    switchToTileSelectorEditor();
                }
            }
        }
    }

    override void render()
    {
        mCurrentCanvas.render();
        mCurrentEditor.render();

        // draw Esc
        drawEsc(mRenderer);
    }

    void switchToWaveEditor(int selectedWave)
    {
        writeln("Switching to wave editor ", selectedWave);
        WaveEditor selectedWaveEditor = getWaveEditor(selectedWave);
        selectedWaveEditor.reset();
        mCurrentEditor = selectedWaveEditor;
        mCurrentCanvas = mWaveCanvas;
        mWaveCanvas.setWaveEditor(selectedWaveEditor);
        mEditorState = EditorState.WAVE_EDITOR;
        writeln("Swtiched to wave editor ", selectedWave);
    }

    void switchToTileSelectorEditor()
    {
        writeln("Switching to tile selector editor");
        mTileSelectorEditor.reset();
        mCurrentEditor = mTileSelectorEditor;
        mCurrentCanvas = mTileSelectorCanvas;
        mEditorState = EditorState.TILE_SELECTOR;
        writeln("Switched to tile selector editor");
    }

    void saveMap(int mapNo)
    {
        writeln("Saving map " ~ mapNo.to!string);

        string mapDirFilepath = "./assets/jsons/map" ~ (mapNo.to!string);
        mkdirRecurse(mapDirFilepath);

        // save tilemap
        writeln("Saving tilemap...");
        string tilemapFilepath = mapDirFilepath ~ "/tilemap.json";
        mCurrentCanvas.save(tilemapFilepath);
        writeln("Successfully saved tilemap");

        // save wave information
        string[string] waveFiles;
        writeln("Saving wave information...");
        for (int waveNo = 1; waveNo <= mTileSelectorEditor.mNumWaves; ++waveNo)
        {
            WaveEditor waveEditor = getWaveEditor(waveNo);
            string waveDirFilepath = mapDirFilepath ~ "/wave" ~ (waveNo).to!string;
            mkdirRecurse(waveDirFilepath);
            string waveFilepath = waveEditor.save(waveDirFilepath); // wave.json
            waveFiles[waveNo.to!string] = waveFilepath;
        }
        writeln("Successfully saved wave information");

        JSONValue j;
        j["tilemap"] = JSONValue(tilemapFilepath);
        j["numWaves"] = JSONValue(mWaveEditors.length);
        j["waves"] = JSONValue(waveFiles);
        j["money"] = JSONValue(100);
        j["health"] = JSONValue(100);

        write(mapDirFilepath ~ "/level.json", j.toString);

        mTileSelectorEditor.reset();
        writeln("Succesfully saved map " ~ mapNo.to!string);
    }

    bool shouldReturnToMenu()
    {
        return mReturnToMenu;
    }

    void reset()
    {
        mReturnToMenu = false;
        switchToTileSelectorEditor();
    }

private:
    WaveEditor getWaveEditor(int waveNo)
    {
        if (waveNo !in mWaveEditors)
        {
            WaveEditor waveEditor = new WaveEditor(this, mRenderer);
            mWaveEditors[waveNo] = waveEditor;
        }
        return mWaveEditors[waveNo];
    }
}
