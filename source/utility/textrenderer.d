module utility.textrenderer;

import bindbc.sdl;

import std.string;

// Simple bitmap font renderer using SDL primitives
// Each character is drawn as a simple pattern of rectangles
struct TextRenderer {
    
    static void renderText(SDL_Renderer* renderer, string text, float x, float y, float scale = 1.0) {
        float currentX = x;
        
        foreach (char c; text) {
            float charWidth = drawChar(renderer, c, currentX, y, scale);
            currentX += charWidth + 2 * scale; // spacing between characters
        }
    }
    
    static float drawChar(SDL_Renderer* renderer, char c, float x, float y, float scale) {
        float pixelSize = 2 * scale;
        float width = 0;
        
        switch (c) {
            case 'A':
                // A shape
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'B':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'C':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case 'D':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'E':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case 'F':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case 'G':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'H':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'I':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case 'K':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'L':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case 'M':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize*4, pixelSize);
                width = pixelSize * 5;
                break;
                
            case 'N':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'O':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'P':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'Q':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize*4, pixelSize);
                width = pixelSize * 5;
                break;
                
            case 'R':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'S':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'T':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case 'U':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case 'V':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 5;
                break;
                
            case 'W':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*4, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 5;
                break;
                
            case 'Y':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case '1':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
                
            case '2':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;
                
            case '3':
                drawPixel(renderer, x + pixelSize, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;

            case '4':
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*3, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*3, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 4;
                break;

            case '-':
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                width = pixelSize * 3;
                break;

            case '<' :
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize, pixelSize);
                drawPixel(renderer, x + pixelSize, y + pixelSize*3, pixelSize);   
                width = pixelSize * 2;
                break; 
            
            case ' ':
                width = pixelSize * 2;
                break;
                
            default:
                // Unknown character - draw a box
                drawPixel(renderer, x, y, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y, pixelSize);
                drawPixel(renderer, x, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*2, pixelSize);
                drawPixel(renderer, x, y + pixelSize*4, pixelSize);
                drawPixel(renderer, x + pixelSize*2, y + pixelSize*4, pixelSize);
                width = pixelSize * 3;
                break;
        }
        
        return width;
    }
    
    static void drawPixel(SDL_Renderer* renderer, float x, float y, float size) {
        SDL_FRect rect = SDL_FRect(x, y, size, size);
        SDL_RenderFillRect(renderer, &rect);
    }
}
