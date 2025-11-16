module scenes.scene;

import bindbc.sdl;

// Base class for all scenes
class Scene {
    SDL_Renderer* mRenderer;

    this(SDL_Renderer* renderer) {
        mRenderer = renderer;
    }

    // Virtual methods to be overridden by derived classes
    void handleInput(SDL_Event event) {
        // Override in derived classes
    }

    void update() {
        // Override in derived classes
    }

    void render() {
        // Override in derived classes
    }
}
