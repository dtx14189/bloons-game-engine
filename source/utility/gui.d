module utility.gui;

import bindbc.sdl;

import utility.textrenderer;

enum ButtonType
{
    HELP,
    MAP,
    WAVE,
    SEGMENT,
    LEVEL_EDITOR,
    ADD,
    INCREMENT,
    DECREMENT,
    EXIT
}

struct Button
{
    ButtonType mType;
    SDL_FRect mRect;
    string mText;
    bool mIsHovered;
    int mNum; // meaning depends on buttonType

    this(ButtonType type, float x, float y, float w, float h, string text, int num = -1)
    {
        mType = type;
        mRect = SDL_FRect(x, y, w, h);
        mText = text;
        mIsHovered = false;
        mNum = num;
    }

    bool contains(float x, float y)
    {
        return x >= mRect.x && x <= mRect.x + mRect.w && y >= mRect.y && y <= mRect.y + mRect.h;
    }

    void render(SDL_Renderer* renderer, float textScale)
    {
        // Button Rect
        if (mIsHovered)
        {
            SDL_SetRenderDrawColor(renderer, 100, 200, 100, SDL_ALPHA_OPAQUE); // Green when hovered
            SDL_RenderFillRect(renderer, &mRect);
            drawRect(renderer, mRect.x, mRect.y, mRect.w, mRect.h, 4, 255, 255, 255); // thick border
        }
        else
        {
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

class Popup
{
    SDL_FRect mRect;
    string[] mLines;
    Button mCloseButton;
    bool mClose;

    this(string[] lines, float x, float y, float w, float h)
    {
        mRect = SDL_FRect(x, y, w, h);
        mLines = lines;

        float buttonX = x + w - 60;
        float buttonY = y + 10;
        float buttonW = 50;
        float buttonH = 15;
        mCloseButton = Button(ButtonType.EXIT, buttonX, buttonY, buttonW, buttonH, "CLOSE");
    }

    void handleInput(SDL_Event event)
    {
        switch (event.type)
        {
        case SDL_EVENT_MOUSE_MOTION:
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;
            mCloseButton.mIsHovered = mCloseButton.contains(mouseX, mouseY);
            break;
        case SDL_EVENT_MOUSE_BUTTON_DOWN:
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                float mouseX = event.button.x;
                float mouseY = event.button.y;
                if (mCloseButton.contains(mouseX, mouseY))
                {
                    mClose = true;
                }
            }
            break;
        default:
            break;
        }
    }

    void render(SDL_Renderer* renderer)
    {
        SDL_SetRenderDrawColor(renderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(renderer, &mRect);

        float textScale = 1.0;
        float textHeight = getTextHeight("A", textScale);
        float spacing = 8.0 * textScale;

        int numLines = cast(int) mLines.length;
        float startTextOffset = textHeight * (numLines / 2.0) + spacing * ((numLines - 1) / 2.0);
        float startTextY = mRect.y + mRect.h / 2 - startTextOffset;

        SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        for (size_t i = 0; i < numLines; ++i)
        {
            float textX = mRect.x + mRect.w / 2 - getTextWidth(mLines[i], textScale) / 2;
            float textY = startTextY + i * (textHeight + spacing);
            TextRenderer.renderText(renderer, mLines[i], textX, textY, textScale);
        }

        mCloseButton.render(renderer, textScale);
    }

    bool shouldClose()
    {
        return mClose;
    }
}

void drawRect(SDL_Renderer* renderer, float x, float y, float w, float h,
        int thickness, ubyte r, ubyte g, ubyte b)
{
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

void drawFilledRect(SDL_Renderer* renderer, float x, float y, float w, float h,
        ubyte r, ubyte g, ubyte b)
{
    SDL_FRect rect = SDL_FRect(x, y, w, h);
    SDL_SetRenderDrawColor(renderer, r, g, b, SDL_ALPHA_OPAQUE);
    SDL_RenderFillRect(renderer, &rect);
}

void drawEsc(SDL_Renderer* renderer)
{
    // Draw ESC hint in the right sidebar (sidebar: x=480, width=160)
    // Position above the START WAVE button
    float sidebarX = 480;
    float sidebarW = 160;
    float hintW = 140;
    float hintH = 25;
    float hintX = sidebarX + (sidebarW - hintW) / 2; // centered in sidebar
    float hintY = 415; // above START WAVE button at y=445

    // Draw ESC hint background
    SDL_SetRenderDrawColor(renderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
    SDL_FRect hintRect = SDL_FRect(hintX, hintY, hintW, hintH);
    SDL_RenderFillRect(renderer, &hintRect);

    // Draw hint border
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
    SDL_RenderRect(renderer, &hintRect);

    // Draw text "PRESS ESC" centered in the hint box
    float scale = 0.8;
    float textW = getTextWidth("PRESS ESC", scale);
    float textX = hintX + (hintW - textW) / 2;
    float textY = hintY + 6;
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
    TextRenderer.renderText(renderer, "PRESS ESC", textX, textY, scale);
}

float getTextWidth(string text, float scale)
{
    float width = 0;
    foreach (char c; text)
    {
        width += TextRenderer.getCharWidth(c, scale);
        width += 2 * scale; // spacing between characters
    }
    return width - 2 * scale;
}

float getTextHeight(string text, float scale)
{
    return TextRenderer.getCharHeight('A', scale);
}
