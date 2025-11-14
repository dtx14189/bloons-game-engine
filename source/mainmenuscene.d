module mainmenuscene;

import bindbc.sdl;
import scene;
import std.conv;
import std.stdio;

struct Button {
    SDL_FRect rect;
    string text;
    bool isHovered;
    int mapIndex; // -1 for non-map buttons

    this(float x, float y, float w, float h, string txt, int mapIdx = -1) {
        rect = SDL_FRect(x, y, w, h);
        text = txt;
        isHovered = false;
        mapIndex = mapIdx;
    }

    bool contains(float x, float y) {
        return x >= rect.x && x <= rect.x + rect.w &&
               y >= rect.y && y <= rect.y + rect.h;
    }
}

class MainMenuScene : Scene {
    Button[] mButtons;
    bool mStartGame;
    bool mQuit;
    int mSelectedMap;

    this(SDL_Renderer* renderer) {
        super(renderer);
        mStartGame = false;
        mQuit = false;
        mSelectedMap = -1;

        // Create menu buttons
        float centerX = 320;
        float startY = 150;
        float buttonWidth = 200;
        float buttonHeight = 50;
        float spacing = 70;

        // Title area is at top, buttons start at 150
        mButtons ~= Button(centerX - buttonWidth/2, startY, buttonWidth, buttonHeight, "Map 1 - Easy", 0);
        mButtons ~= Button(centerX - buttonWidth/2, startY + spacing, buttonWidth, buttonHeight, "Map 2 - Medium", 1);
        mButtons ~= Button(centerX - buttonWidth/2, startY + spacing * 2, buttonWidth, buttonHeight, "Map 3 - Hard", 2);
        mButtons ~= Button(centerX - buttonWidth/2, startY + spacing * 3 + 20, buttonWidth, buttonHeight, "Quit", -2);
    }

    override void handleInput(SDL_Event event) {
        if (event.type == SDL_EVENT_MOUSE_MOTION) {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;

            foreach (ref button; mButtons) {
                button.isHovered = button.contains(mouseX, mouseY);
            }
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
                float mouseX = event.button.x;
                float mouseY = event.button.y;

                foreach (button; mButtons) {
                    if (button.contains(mouseX, mouseY)) {
                        if (button.mapIndex >= 0) {
                            // Map button clicked
                            writeln("Map ", button.mapIndex, " selected!");
                            mSelectedMap = button.mapIndex;
                            mStartGame = true;
                        } else if (button.mapIndex == -2) {
                            // Quit button clicked
                            writeln("Quit selected!");
                            mQuit = true;
                        }
                        break;
                    }
                }
            }
        }
    }

    override void update() {
        // Nothing to update in main menu for now
    }

    override void render() {
        // Draw title - "TOWER DEFENSE"
        SDL_SetRenderDrawColor(mRenderer, 255, 215, 0, SDL_ALPHA_OPAQUE); // Gold
        SDL_FRect titleRect = SDL_FRect(170, 50, 300, 60);
        SDL_RenderFillRect(mRenderer, &titleRect);

        // Draw title border
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderRect(mRenderer, &titleRect);

        // Draw buttons with numbers to identify them
        for (size_t idx = 0; idx < mButtons.length; ++idx) {
            Button button = mButtons[idx];
            
            // Button fill
            if (button.isHovered) {
                SDL_SetRenderDrawColor(mRenderer, 100, 200, 100, SDL_ALPHA_OPAQUE); // Green when hovered
            } else {
                SDL_SetRenderDrawColor(mRenderer, 50, 100, 200, SDL_ALPHA_OPAQUE); // Blue
            }
            SDL_RenderFillRect(mRenderer, &button.rect);

            // Button border - thicker when hovered
            SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
            SDL_RenderRect(mRenderer, &button.rect);
            if (button.isHovered) {
                SDL_FRect innerRect = SDL_FRect(button.rect.x + 2, button.rect.y + 2, 
                                                 button.rect.w - 4, button.rect.h - 4);
                SDL_RenderRect(mRenderer, &innerRect);
            }

            // Draw button number/identifier
            drawButtonIdentifier(button.rect.x + 20, button.rect.y + 15, cast(int)idx);
        }

        // Draw instruction at bottom
        SDL_SetRenderDrawColor(mRenderer, 200, 200, 200, SDL_ALPHA_OPAQUE);
        SDL_FRect instructRect = SDL_FRect(200, 420, 240, 30);
        SDL_RenderRect(mRenderer, &instructRect);
        
        // "Click to select"
        for (int i = 0; i < 12; i++) {
            SDL_FRect dot = SDL_FRect(210 + i * 18, 432, 6, 6);
            SDL_RenderFillRect(mRenderer, &dot);
        }
    }

    // Draw button identifier (0, 1, 2 = maps, 3 = quit)
    void drawButtonIdentifier(float x, float y, int idx) {
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        
        if (idx < 3) {
            // Draw "MAP X" pattern
            // Draw several squares to represent the map number
            float squareSize = 12;
            float spacing = 16;
            for (int i = 0; i <= idx; i++) {
                SDL_FRect square = SDL_FRect(x + i * spacing, y, squareSize, squareSize);
                SDL_RenderFillRect(mRenderer, &square);
            }
        } else {
            // Draw X for quit button
            for (int i = 0; i < 20; i++) {
                SDL_FRect dot1 = SDL_FRect(x + i, y + i * 0.8f, 3, 3);
                SDL_FRect dot2 = SDL_FRect(x + i, y + 16 - i * 0.8f, 3, 3);
                SDL_RenderFillRect(mRenderer, &dot1);
                SDL_RenderFillRect(mRenderer, &dot2);
            }
        }
    }

    bool shouldStartGame() {
        return mStartGame;
    }

    bool shouldQuit() {
        return mQuit;
    }

    int getSelectedMap() {
        return mSelectedMap;
    }
}