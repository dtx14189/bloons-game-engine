module gameapplication;

import sdl_abstraction;
import bindbc.sdl;

import std.string;

struct GameApplication {
    SDL_Window* mWindow;
    SDL_Renderer* mRenderer;

    bool mGameRunning;

    this(string title) {
        mWindow = SDL_CreateWindow(title.toStringz, 640, 480, SDL_WINDOW_ALWAYS_ON_TOP);
        mRenderer = SDL_CreateRenderer(mWindow, null);

        mGameRunning = true;  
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
