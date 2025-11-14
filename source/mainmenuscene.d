module mainmenuscene;

import bindbc.sdl;
import scene;
import textrenderer;
import resourcemanager;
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
    string mBackgroundImagePath;  // Path to background image

    this(SDL_Renderer* renderer) {
        super(renderer);
        mStartGame = false;
        mQuit = false;
        mSelectedMap = -1;
        mBackgroundImagePath = "./assets/images/menu_background.bmp";  // Set your background image path here

        // Create menu buttons
        float centerX = 320;
        float startY = 160;
        float buttonWidth = 200;
        float buttonHeight = 50;
        float spacing = 60;

        // Title area is at top, buttons start at 160
        mButtons ~= Button(centerX - buttonWidth/2, startY, buttonWidth, buttonHeight, "MAP 1 - EASY", 0);
        mButtons ~= Button(centerX - buttonWidth/2, startY + spacing, buttonWidth, buttonHeight, "MAP 2 - MEDIUM", 1);
        mButtons ~= Button(centerX - buttonWidth/2, startY + spacing * 2, buttonWidth, buttonHeight, "MAP 3 - HARD", 2);
        mButtons ~= Button(centerX - buttonWidth/2, startY + spacing * 3 + 20, buttonWidth, buttonHeight, "QUIT", -2);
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
        // Draw background image if available
        SDL_Texture* bgTexture = ResourceManager.getInstance().loadImageResource(mRenderer, mBackgroundImagePath);
        if (bgTexture !is null) {
            // Render background to fill entire screen (640x480)
            SDL_FRect bgRect = SDL_FRect(0, 0, 640, 480);
            SDL_RenderTexture(mRenderer, bgTexture, null, &bgRect);
        } else {
            // Fallback: draw a solid background color if image fails to load
            SDL_SetRenderDrawColor(mRenderer, 20, 20, 40, SDL_ALPHA_OPAQUE); // Dark blue
            SDL_RenderClear(mRenderer);
        }
        
        // Draw title background
        SDL_SetRenderDrawColor(mRenderer, 255, 215, 0, SDL_ALPHA_OPAQUE); // Gold
        SDL_FRect titleRect = SDL_FRect(220, 60, 200, 60);
        SDL_RenderFillRect(mRenderer, &titleRect);

        // Draw title border
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderRect(mRenderer, &titleRect);
        
        // Draw title text - "BLOONS" centered
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE); // Black text
        TextRenderer.renderText(mRenderer, "BLOONS", 275, 80, 1.5);

        // Draw buttons
        foreach (button; mButtons) {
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

            // Draw button text
            SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE); // White text
            float textX = button.rect.x + 15;
            float textY = button.rect.y + 18;
            if (button.mapIndex == -2) { // QUIT button
                textX = button.rect.x + 76;  
                textY = button.rect.y + 18;  
            }
            TextRenderer.renderText(mRenderer, button.text, textX, textY, 1.0);
        }

        // Draw instruction at bottom
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        TextRenderer.renderText(mRenderer, "CLICK TO SELECT", 260, 455, 1.0);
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