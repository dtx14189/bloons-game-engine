module editor.editor;

import bindbc.sdl;

import scenes.scene;
import utility.gui;

abstract class Editor
{
    Scene mScene;
    SDL_Renderer* mRenderer;
    SDL_FRect mRect;
    Button[] mButtons;

    this(Scene scene, SDL_Renderer* renderer)
    {
        mScene = scene;
        mRenderer = renderer;
        mRect = SDL_FRect(480, 0, 160, 480);
    }

    abstract void handleInput(SDL_Event event);
    abstract void update();
    abstract void render();

protected:
    void handleMouseClick(float mouseX, float mouseY)
    {
        foreach (ref button; mButtons)
        {
            if (button.contains(mouseX, mouseY))
            { // button clicked
                clickButton(button);
            }
        }
    }

    abstract void clickButton(ref Button button);
}
