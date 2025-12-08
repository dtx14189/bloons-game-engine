module scenes.scene;

import bindbc.sdl;

import gameapplication;

// Base class for all scenes
class Scene
{
    GameApplication* mApp;
    SDL_Renderer* mRenderer;

    this(GameApplication* app, SDL_Renderer* renderer)
    {
        mApp = app;
        mRenderer = renderer;
    }

    // Virtual methods to be overridden by derived classes
    void handleInput(SDL_Event event)
    {
        // Override in derived classes
    }

    void update()
    {
        // Override in derived classes
    }

    void render()
    {
        // Override in derived classes
    }
}
