module gameapplication;

import sdl_abstraction;
import bindbc.sdl;

import std.string;

import scene;

struct GameApplication {
    SDL_Window* mWindow;
    SDL_Renderer* mRenderer;

    Scene mScene;

    bool mGameRunning;

    this(string title) {
        mWindow = SDL_CreateWindow(title.toStringz, 640, 480, SDL_WINDOW_ALWAYS_ON_TOP);
        mRenderer = SDL_CreateRenderer(mWindow, null);

        mGameRunning = true;  

        mScene = Scene(mRenderer, "temp");
    }

    ~this() {

    }

    void input() {
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_EVENT_QUIT) {
                mGameRunning = false;
            }
        }
    }

    void update() {

    }

    void render() {
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        SDL_RenderClear(mRenderer);
        mScene.render();
        SDL_RenderPresent(mRenderer);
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
