module leveleditor.waveeditor;

import bindbc.sdl;

import leveleditor.editor;
import scripts.balloon;
import utility.path;
import utility.gui;
import utility.textrenderer;

class WaveEditor : Editor {
    SDL_Renderer* mRenderer;
    SDL_FRect mRect;

    Button[] mButtons;

    bool mReturnToTileSelectorEditor;

    Path mPath; // path the balloons take for the wave

    this(SDL_Renderer* renderer) {
        mRenderer = renderer;
        mRect = SDL_FRect(480, 0, 160, 480);
        mReturnToTileSelectorEditor = false;

        // back arrow button (to go back to tile selector)
        mButtons ~= Button(mRect.x + 10, mRect.y + 10, 20, 20, "<-", -1, -1);

        mPath = new Path();
    }

    override void handleInput(SDL_Event event) {
        if (event.type == SDL_EVENT_MOUSE_MOTION) {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;

            foreach (ref button ; mButtons) {
                button.isHovered = button.contains(mouseX, mouseY);
            }
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
                float mouseX = event.button.x;
                float mouseY = event.button.y;

                foreach (ref button ; mButtons) {
                    if (button.contains(mouseX, mouseY)) {
                        // quit button clicked
                        if (mPath.isComplete()) {
                            mReturnToTileSelectorEditor = true;
                        }
                    }
                }
            }
        }
    }

    override void update() {

    }
    
    override void render() {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 80, 80, 80, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // Draw buttons
        drawButtons(mRenderer, mButtons);

        // Draw button text
        foreach (ref button ; mButtons) {
            SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE); // White text
            float textX = button.rect.x + 4;
            float textY = button.rect.y + button.rect.h / 2 - 6;
            TextRenderer.renderText(mRenderer, button.text, textX, textY, 1.0); 
        }
    }

    bool shouldReturnToTileSelectorEditor() {
        return mReturnToTileSelectorEditor;
    }

    void reset() {
        mReturnToTileSelectorEditor = false;
    }

    Path getPath() { return mPath; }

    void save(int mapIdx) {
        mPath.save(mapIdx);
    }
}
