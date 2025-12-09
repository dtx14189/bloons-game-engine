module utility.textrenderer;

import bindbc.sdl;

import std.string;

// Simple bitmap font renderer using SDL primitives
// Each character is drawn as a simple pattern of rectangles
struct TextRenderer
{

    static void renderText(SDL_Renderer* renderer, string text, float x, float y, float scale = 1.0)
    {
        float currentX = x;

        foreach (char c; text)
        {
            float charWidth = drawChar(renderer, c, currentX, y, scale);
            currentX += charWidth + 2 * scale; // spacing between characters
        }
    }

    static float drawChar(SDL_Renderer* renderer, char c, float x, float y, float scale)
    {
        float pixelSize = 2 * scale;
        switch (c)
        {
        case 'A':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'B':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'C':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'D':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'E':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'F':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            break;

        case 'G':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'H':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'I':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'J':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            break;

        case 'K':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'L':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'M':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 4, pixelSize);
            break;

        case 'N':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'O':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'P':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            break;

        case 'Q':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 4, pixelSize);
            break;

        case 'R':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'S':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'T':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            break;

        case 'U':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'V':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case 'W':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'X':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case 'Y':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            break;

        case 'Z':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case '0':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '1':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '2':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 4, pixelSize);
            break;

        case '3':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            break;

        case '4':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '5':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '6':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '7':
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            break;

        case '8':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '9':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '+':
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;

        case '-':
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            break;

        case '<':
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            break;

        case '>':
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            break;

        case '^':
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 2, pixelSize);
            break;

        case 'v':
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 4, y + pixelSize * 2, pixelSize);
            break;

        case '(':
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;
        
        case ')':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            break;

        case '!':
            drawPixel(renderer, x + pixelSize, y, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 1, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 4, pixelSize);
            break;

        case '=':
            drawPixel(renderer, x, y + pixelSize, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 3, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize, pixelSize);
            drawPixel(renderer, x + pixelSize * 3, y + pixelSize * 3, pixelSize);
            break;

        case ' ':
            break;

        default:
            // Unknown character - draw a box
            drawPixel(renderer, x, y, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 2, pixelSize);
            drawPixel(renderer, x, y + pixelSize * 4, pixelSize);
            drawPixel(renderer, x + pixelSize * 2, y + pixelSize * 4, pixelSize);
            break;
        }
        return getCharWidth(c, scale);
    }

    static float getCharWidth(char c, float scale)
    {
        float pixelSize = 2 * scale;
        switch (c)
        {
        case 'A':
            return pixelSize * 4;
        case 'B':
            return pixelSize * 4;
        case 'C':
            return pixelSize * 3;
        case 'D':
            return pixelSize * 4;
        case 'E':
            return pixelSize * 3;
        case 'F':
            return pixelSize * 3;
        case 'G':
            return pixelSize * 4;
        case 'H':
            return pixelSize * 4;
        case 'I':
            return pixelSize * 3;
        case 'J':
            return pixelSize * 3;
        case 'K':
            return pixelSize * 4;
        case 'L':
            return pixelSize * 3;
        case 'M':
            return pixelSize * 5;
        case 'N':
            return pixelSize * 4;
        case 'O':
            return pixelSize * 4;
        case 'P':
            return pixelSize * 4;
        case 'Q':
            return pixelSize * 5;
        case 'R':
            return pixelSize * 4;
        case 'S':
            return pixelSize * 4;
        case 'T':
            return pixelSize * 3;
        case 'U':
            return pixelSize * 4;
        case 'V':
            return pixelSize * 5;
        case 'W':
            return pixelSize * 5;
        case 'X':
            return pixelSize * 4;
        case 'Y':
            return pixelSize * 3;
        case 'Z':
            return pixelSize * 4;
        case '0':
            return pixelSize * 4;
        case '1':
            return pixelSize * 3;
        case '2':
            return pixelSize * 4;
        case '3':
            return pixelSize * 4;
        case '4':
            return pixelSize * 4;
        case '5':
            return pixelSize * 4;
        case '6':
            return pixelSize * 4;
        case '7':
            return pixelSize * 4;
        case '8':
            return pixelSize * 4;
        case '9':
            return pixelSize * 4;
        case '+':
            return pixelSize * 5;
        case '-':
            return pixelSize * 3;
        case '<':
            return pixelSize * 2;
        case '>':
            return pixelSize * 2;
        case '^':
            return pixelSize * 5;
        case 'v':
            return pixelSize * 5;
        case '(':
            return pixelSize * 4;
        case ')':
            return pixelSize * 4;
        case '!':
            return pixelSize * 3;
        case '=':
            return pixelSize * 4;
        case ' ':
            return pixelSize * 2;
        default:
            // Unknown character
            return pixelSize * 3;
        }
    }

    static float getCharHeight(char c, float scale)
    {
        return 10.0 * scale;
    }

    static void drawPixel(SDL_Renderer* renderer, float x, float y, float size)
    {
        SDL_FRect rect = SDL_FRect(x, y, size, size);
        SDL_RenderFillRect(renderer, &rect);
    }
}
