module editor.editor;

import bindbc.sdl;

abstract class Editor {
    SDL_Renderer* mRenderer;
    SDL_FRect mRect;

    this(SDL_Renderer* renderer) {
        mRenderer = renderer;
        mRect = SDL_FRect(480, 0, 160, 480);
    }

    abstract void handleInput(SDL_Event event);
    abstract void update();
    abstract void render();
}
