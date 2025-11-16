module leveleditor.editor;

import bindbc.sdl;

abstract class Editor {
    abstract void handleInput(SDL_Event event);
    abstract void update();
    abstract void render();
}
