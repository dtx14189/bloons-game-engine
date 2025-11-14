module gameapplication;

import sdl_abstraction;
import bindbc.sdl;

import std.string;
import std.stdio;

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

    Scene mCurrentScene;
    GameState mGameState;

    bool mGameRunning;
    int mSelectedMap;

    this(string title) {
        mWindow = SDL_CreateWindow(title.toStringz, 640, 480, SDL_WINDOW_ALWAYS_ON_TOP);
        mRenderer = SDL_CreateRenderer(mWindow, null);

        mGameRunning = true;
        mGameState = GameState.MAIN_MENU;
        mSelectedMap = -1;

        // Start with main menu
        mCurrentScene = new MainMenuScene(mRenderer);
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
        mCurrentScene = null;  // Let GC clean up old scene
        mCurrentScene = new MainMenuScene(mRenderer);
        mGameState = GameState.MAIN_MENU;
        writeln("Main menu created");
    }

    void switchToGameplay() {
        writeln("Switching to gameplay with map ", mSelectedMap);
        mCurrentScene = null;  // Let GC clean up old scene
        
        writeln("Creating gameplay scene...");
        mCurrentScene = new GameplayScene(mRenderer, mSelectedMap);
        mGameState = GameState.GAMEPLAY;
        writeln("Gameplay scene created successfully!");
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