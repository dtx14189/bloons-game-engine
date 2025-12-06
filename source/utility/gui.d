module utility.gui;

import bindbc.sdl;

import utility.textrenderer;

enum ButtonType { MAP, WAVE, LEVEL_EDITOR, ADD_WAVE, EXIT }

struct Button {
    ButtonType mType;
    SDL_FRect mRect;
    string mText;
    bool mIsHovered;
    int mNum; // used for map number or wave number depending on buttonType

    this(ButtonType type, float x, float y, float w, float h, string text, int num = -1) {
        mType = type;
        mRect = SDL_FRect(x, y, w, h);
        mText = text;
        mIsHovered = false;
        mNum = num;
    }

    bool contains(float x, float y) {
        return x >= mRect.x && x <= mRect.x + mRect.w &&
               y >= mRect.y && y <= mRect.y + mRect.h;
    }

    void render(SDL_Renderer* renderer, float textScale) {
        // Button Rect
        if (mIsHovered) {
            SDL_SetRenderDrawColor(renderer, 100, 200, 100, SDL_ALPHA_OPAQUE); // Green when hovered
            SDL_RenderFillRect(renderer, &mRect);
            drawRect(renderer, mRect.x, mRect.y, mRect.w, mRect.h, 4, 255, 255, 255); // thick border
        } else {
            SDL_SetRenderDrawColor(renderer, 50, 100, 200, SDL_ALPHA_OPAQUE); // Blue
            SDL_RenderFillRect(renderer, &mRect);
            SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
            SDL_RenderRect(renderer, &mRect);
        }

        // Text
        float textX = mRect.x + mRect.w / 2 - getTextWidth(mText, textScale) / 2;
        float textY = mRect.y + mRect.h / 2 - getTextHeight(mText, textScale) / 2;
        SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        TextRenderer.renderText(renderer, mText, textX, textY, textScale);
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

float getTextWidth(string text, float scale) {
    float width = 0;
    foreach (char c; text) {
        width += TextRenderer.getCharWidth(c, scale);
        width += 2 * scale; // spacing between characters
    }
    return width - 2 * scale;
}

float getTextHeight(string text, float scale) {
    return TextRenderer.getCharHeight('A', scale);
}

