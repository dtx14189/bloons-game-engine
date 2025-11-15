module gameapplication;

import sdl_abstraction;
import bindbc.sdl;

import std.string;
import std.stdio;
import std.algorithm;
import std.json;
import std.conv;

import scene;
import mainmenuscene;
import gameplayscene;

enum GameState {
    MAIN_MENU,
    GAMEPLAY,
    QUIT
}

struct GameApplication {
    SDL_Window* mWindow;
    SDL_Renderer* mRenderer;

    GameplayScene[int] mGameplayScenes; // map from 'selected map idx' to gameplay scene
    MainMenuScene mMenuScene;

    Scene mCurrentScene;
    GameState mGameState;

    bool mGameRunning;
    int mSelectedMap;

    this(string title, string[] args) {
        mWindow = SDL_CreateWindow(title.toStringz, 640, 480, SDL_WINDOW_ALWAYS_ON_TOP);
        mRenderer = SDL_CreateRenderer(mWindow, null);

        mGameRunning = true;
        mGameState = GameState.MAIN_MENU;
        mSelectedMap = -1;

        // Start with main menu
        mMenuScene = new MainMenuScene(mRenderer);
        mCurrentScene = mMenuScene;
        
        loadGameData(args[1]);
    }

    ~this() {
        SDL_DestroyRenderer(mRenderer);
        SDL_DestroyWindow(mWindow);
    }

    void loadGameData(string filepath) {
        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);

        foreach (sceneNumber, sceneFilepath ; j["scenes"].object) {
            int mapIdx = sceneNumber.to!int - 1;
            mGameplayScenes[mapIdx] = new GameplayScene(mRenderer, sceneFilepath.str);
        }
    }

    void input() {
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_EVENT_QUIT) {
                mGameRunning = false;
                return;
            }

            // Pass input to current scene
            if (mCurrentScene !is null) {
                mCurrentScene.handleInput(event);
            }
        }
    }

    void update() {
        static bool firstGameplayUpdate = true;
        
        if (mCurrentScene !is null) {
            mCurrentScene.update();
        }

        // Check for scene transitions
        if (mGameState == GameState.MAIN_MENU) {
            MainMenuScene menuScene = cast(MainMenuScene)mCurrentScene;
            if (menuScene !is null && menuScene.shouldStartGame()) {
                mSelectedMap = menuScene.getSelectedMap();
                switchToGameplay();
            }
            if (menuScene !is null && menuScene.shouldQuit()) {
                mGameRunning = false;
            }
        } else if (mGameState == GameState.GAMEPLAY) {
            if (firstGameplayUpdate) {
                writeln("First gameplay update");
                firstGameplayUpdate = false;
            }
            GameplayScene gameScene = cast(GameplayScene)mCurrentScene;
            if (gameScene !is null && gameScene.shouldReturnToMenu()) {
                switchToMainMenu();
            }
        }
    }

    void render() {
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        SDL_RenderClear(mRenderer);
        
        if (mCurrentScene !is null) {
            mCurrentScene.render();
        }
        
        SDL_RenderPresent(mRenderer);
    }

    void switchToMainMenu() {
        writeln("Switching to main menu");
        mMenuScene.mStartGame = false;
        mCurrentScene = mMenuScene;
        mGameState = GameState.MAIN_MENU;
        
        writeln("Switched to main menu");
    }

    void switchToGameplay() {
        writeln("Switching to gameplay with map ", mSelectedMap);
        
        writeln("Creating gameplay scene...");
        mGameplayScenes[mSelectedMap].mReturnToMenu = false;
        mCurrentScene = mGameplayScenes[mSelectedMap];
        mGameState = GameState.GAMEPLAY;
        writeln("Swtiched to gameplay scene successfully!");
    }

    void advanceFrame() {
        input();
        update();
        render();
    }

    void run() {
        while (mGameRunning) {
            advanceFrame();
        }
    }
}
