module gameapplication;

import sdl_abstraction;
import bindbc.sdl;

import std.string;
import std.stdio;
import std.algorithm;
import std.json;
import std.conv;

import scenes.scene;
import scenes.mainmenuscene;
import scenes.gameplayscene;
import scenes.leveleditorscene;
import utility.tilemap;
import utility.path;
import utility.info;
import utility.gui;

enum GameState
{
    MAIN_MENU,
    GAMEPLAY,
    LEVEL_EDITOR,
    QUIT
}

struct GameApplication
{
    SDL_Window* mWindow;
    SDL_Renderer* mRenderer;

    TileSet[string] mTileSets; // map from category (ground, balloons, tower) to tilset

    // Settings
    string[int][string] mIdxToName; // category -> idx -> name
    int[string][string] mNameToIdx; // category -> name -> idx
    Info[string][string] mNameToInfo; // name -> info

    string[int] mGameplayScenes; // map from 'selected map idx' to gameplay scene json file
    string mGameplaySceneFilepath;
    MainMenuScene mMenuScene;
    LevelEditorScene mLevelEditorScene;

    Scene mCurrentScene;
    GameState mGameState;

    bool mGameRunning;
    int mSelectedMap;

    Popup mPopup;

    this(string title, string[] args)
    {
        mWindow = SDL_CreateWindow(title.toStringz, 640, 480, SDL_WINDOW_ALWAYS_ON_TOP);
        mRenderer = SDL_CreateRenderer(mWindow, null);

        import utility.resourcemanager;
        ResourceManager.getInstance().initAudio();

        mGameRunning = true;
        mGameState = GameState.MAIN_MENU;
        mSelectedMap = -1;

        mPopup = null;

        loadGameData(args[1]);
    }

    ~this()
    {
        SDL_DestroyRenderer(mRenderer);
        SDL_DestroyWindow(mWindow);
    }

    void loadGameData(string filepath)
    {
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        // load settings
        loadSettings(j["settings"].str);

        // load tilesets
        foreach (category, tilesetFilepath; j["tilesets"].object)
        {
            mTileSets[category] = new TileSet(tilesetFilepath.str);
        }

        // load scenes
        // Start with main menu
        mMenuScene = new MainMenuScene(&this, mRenderer, j["mainMenuScene"].str);
        mCurrentScene = mMenuScene;
        // Level Editor
        mLevelEditorScene = new LevelEditorScene(&this, mRenderer, j["levelEditorScene"].str);
        // Gameplay
        mGameplaySceneFilepath = j["gameplayScene"].str;
        foreach (levelNumber, levelFilepath; j["levels"].object)
        {
            int mapIdx = levelNumber.to!int;
            mGameplayScenes[mapIdx] = levelFilepath.str;
        }
    }

    void loadSettings(string filepath)
    { // "/assets/jsons/settings.json"
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        foreach (string color, ref JSONValue colorInfo; j["balloons"])
        {
            int colorIdx = cast(int) colorInfo["tileIdx"].integer;
            mapIdxName("balloons", colorIdx, color);

            float width = colorInfo["width"].floating;
            float height = colorInfo["height"].floating;
            float speed = colorInfo["speed"].floating;
            if ("splitColor" in colorInfo)
            {
                string splitColor = colorInfo["splitColor"].str;
                int splitCount = cast(int) colorInfo["splitCount"].integer;
                mNameToInfo["balloons"][color] = new BalloonInfo(width, height, speed, splitColor, splitCount);
            }
            else
            {
                mNameToInfo["balloons"][color] = new BalloonInfo(width, height, speed);
            }
        }

        foreach (string tower, ref JSONValue towerInfo; j["towers"])
        {
            int towerIdx = cast(int) towerInfo["tileIdx"].integer;
            mapIdxName("towers", towerIdx, tower);

            float width = towerInfo["width"].floating;
            float height = towerInfo["height"].floating;
            string bullet = towerInfo["bullet"].str;
            string script = towerInfo["script"].str;
            int cost = cast(int) towerInfo["cost"].integer;
            long attackRange = towerInfo["attackRange"].integer;
            long cooldownMS = towerInfo["cooldownMS"].integer;
            mNameToInfo["towers"][tower] = new TowerInfo(width, height, bullet, script, cost, attackRange, cooldownMS);
        }

        foreach (string bullet, ref JSONValue bulletInfo; j["bullets"])
        {
            int bulletIdx = cast(int) bulletInfo["tileIdx"].integer;
            mapIdxName("bullets", bulletIdx, bullet);

            float width = bulletInfo["width"].floating;
            float height = bulletInfo["height"].floating;
            float speed = bulletInfo["speed"].floating;
            mNameToInfo["bullets"][bullet] = new BulletInfo(width, height, speed);
        }
    }

    void input()
    {
        SDL_Event event;
        while (SDL_PollEvent(&event))
        {
            if (event.type == SDL_EVENT_QUIT)
            {
                mGameRunning = false;
                return;
            }

            // Pass input to current scene
            if (mPopup is null)
            {
                if (mCurrentScene !is null)
                {
                    mCurrentScene.handleInput(event);
                }
            }
            else
            {
                mPopup.handleInput(event);
            }
        }
    }

    void update()
    {
        static bool firstGameplayUpdate = true;

        if (mCurrentScene !is null)
        {
            mCurrentScene.update();
        }

        // Check for scene transitions
        if (mGameState == GameState.MAIN_MENU)
        {
            MainMenuScene menuScene = cast(MainMenuScene) mCurrentScene;
            if (menuScene !is null)
            {
                if (menuScene.shouldStartGame())
                {
                    mSelectedMap = menuScene.getSelectedMap();
                    switchToGameplay();
                }
                else if (menuScene.shouldQuit())
                {
                    mGameRunning = false;
                }
                else if (menuScene.shouldGoToLevelEditor())
                {
                    switchToLevelEditor();
                }
            }
        }
        else if (mGameState == GameState.GAMEPLAY)
        {
            if (firstGameplayUpdate)
            {
                writeln("First gameplay update");
                firstGameplayUpdate = false;
            }
            GameplayScene gameScene = cast(GameplayScene) mCurrentScene;
            if (gameScene !is null && gameScene.shouldReturnToMenu())
            {
                switchToMainMenu();
            }
        }
        else if (mGameState == GameState.LEVEL_EDITOR)
        {
            LevelEditorScene levelEditorScene = cast(LevelEditorScene) mCurrentScene;
            if (levelEditorScene !is null && levelEditorScene.shouldReturnToMenu())
            {
                switchToMainMenu();
            }
        }

        if (mPopup !is null)
        {
            if (mPopup.shouldClose())
            {
                mPopup = null;
            }
        }
    }

    void render()
    {
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        SDL_RenderClear(mRenderer);

        if (mCurrentScene !is null)
        {
            mCurrentScene.render();
        }

        if (mPopup !is null)
        {
            mPopup.render(mRenderer);
        }

        SDL_RenderPresent(mRenderer);
    }

    void switchToMainMenu()
    {
        writeln("Switching to main menu");
        mMenuScene.reset();
        mCurrentScene = mMenuScene;
        mGameState = GameState.MAIN_MENU;
        writeln("Switched to main menu");
    }

    void switchToGameplay()
    {
        writeln("Switching to gameplay with map ", mSelectedMap);
        mCurrentScene = new GameplayScene(&this, mRenderer, mGameplaySceneFilepath, mGameplayScenes[mSelectedMap]);
        mGameState = GameState.GAMEPLAY;
        writeln("Swtiched to gameplay scene successfully!");
    }

    void switchToLevelEditor()
    {
        writeln("Switching to level editor");
        mLevelEditorScene.reset();
        mCurrentScene = mLevelEditorScene;
        mGameState = GameState.LEVEL_EDITOR;
        writeln("Switched to level editor scene successfully!");
    }

    void advanceFrame()
    {
        input();
        update();
        render();
    }

    void run()
    {
        while (mGameRunning)
        {
            advanceFrame();
        }
    }

    TileSet getTileSet(string category)
    {
        if (category !in mTileSets)
        {
            return null;
        }
        return mTileSets[category];
    }

    int getIdx(string category, string name)
    {
        return mNameToIdx[category][name];
    }

    string getName(string category, int idx)
    {
        return mIdxToName[category][idx];
    }

    Info getInfo(string category, string name)
    {
        return mNameToInfo[category][name];
    }

    void createPopup(string message)
    {
        float w = 400;
        float h = 200;
        float x = 320 - w / 2;
        float y = 240 - h / 2;
        mPopup = new Popup(message, x, y, w, h);
    }

private:
    void mapIdxName(string category, int idx, string name)
    {
        mIdxToName[category][idx] = name;
        mNameToIdx[category][name] = idx;
    }
}
