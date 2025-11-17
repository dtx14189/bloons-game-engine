module utility.gui;

import bindbc.sdl;

import utility.textrenderer;

struct Button {
    SDL_FRect rect;
    string text;
    bool isHovered;
    int mapIndex; // -1 for non-map buttons
    int waveIndex; // -1 for non-wave buttons 

    this(float x, float y, float w, float h, string txt, int mapIdx, int waveIdx) {
        rect = SDL_FRect(x, y, w, h);
        text = txt;
        isHovered = false;
        mapIndex = mapIdx;
        waveIndex = waveIdx;
    }

    bool contains(float x, float y) {
        return x >= rect.x && x <= rect.x + rect.w &&
               y >= rect.y && y <= rect.y + rect.h;
    }
}

void drawButtons(SDL_Renderer* renderer, Button[] buttons) {
    foreach (ref button; buttons) {
        // Button fill
        if (button.isHovered) {
            SDL_SetRenderDrawColor(renderer, 100, 200, 100, SDL_ALPHA_OPAQUE); // Green when hovered
        } else {
            SDL_SetRenderDrawColor(renderer, 50, 100, 200, SDL_ALPHA_OPAQUE); // Blue
        }
        SDL_RenderFillRect(renderer, &button.rect);

        // Button border - thicker when hovered
        SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderRect(renderer, &button.rect);
        if (button.isHovered) {
            SDL_FRect innerRect = SDL_FRect(button.rect.x + 2, button.rect.y + 2, 
                                                button.rect.w - 4, button.rect.h - 4);
            SDL_RenderRect(renderer, &innerRect);
        }
    } 
}

void drawRect(SDL_Renderer* renderer, float x, float y, float w, float h, int thickness, ubyte r, ubyte g, ubyte b) {
    SDL_FRect left = SDL_FRect(x, y, thickness, h);
    SDL_FRect top = SDL_FRect(x + thickness, y, w - 2 * thickness, thickness);
    SDL_FRect right = SDL_FRect(x + w - thickness, y, thickness, h);
    SDL_FRect bottom = SDL_FRect(x + thickness, y + h - thickness, w - 2 * thickness, thickness);

    SDL_SetRenderDrawColor(renderer, r, g, b, SDL_ALPHA_OPAQUE);
    SDL_RenderFillRect(renderer, &left);
    SDL_RenderFillRect(renderer, &top);
    SDL_RenderFillRect(renderer, &right);
    SDL_RenderFillRect(renderer, &bottom);
}

void drawFilledRect(SDL_Renderer* renderer, float x, float y, float w, float h, ubyte r, ubyte g, ubyte b) {
    SDL_FRect rect = SDL_FRect(x, y, w, h);
    SDL_SetRenderDrawColor(renderer, r, g, b, SDL_ALPHA_OPAQUE);
    SDL_RenderFillRect(renderer, &rect);
}

void drawEsc(SDL_Renderer* renderer) {
    // Draw ESC hint background
    SDL_SetRenderDrawColor(renderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
    SDL_FRect hintRect = SDL_FRect(10, 10, 140, 25);
    SDL_RenderFillRect(renderer, &hintRect);
    
    // Draw hint border
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
    SDL_RenderRect(renderer, &hintRect);
    
    // Draw text "PRESS ESC"
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
    TextRenderer.renderText(renderer, "PRESS ESC", 18, 16, 0.8);
}
