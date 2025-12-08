module editor.editor;

import bindbc.sdl;

import scenes.scene;

abstract class Editor
{
    Scene mScene;
    SDL_Renderer* mRenderer;
    SDL_FRect mRect;

    this(Scene scene, SDL_Renderer* renderer)
    {
        mScene = scene;
        mRenderer = renderer;
        mRect = SDL_FRect(480, 0, 160, 480);
    }

    abstract void handleInput(SDL_Event event);
    abstract void update();
    abstract void render();
}
