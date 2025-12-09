module utility.resourcemanager;

import bindbc.sdl;
import std.string;
import std.stdio;

alias Uint8 = ubyte;
alias Uint32 = uint;

struct Sound
{
    Uint8* buffer;
    Uint32 length;
    SDL_AudioSpec spec;
}

struct ResourceManager
{
    static ResourceManager* getInstance()
    {
        if (mInstance is null)
        {
            mInstance = new ResourceManager();
        }
        return mInstance;
    }

    static SDL_Texture* loadImageResource(SDL_Renderer* renderer, string filename)
    {
        if (!(filename in mImageResourceMap))
        {
            SDL_Surface* surface = SDL_LoadBMP(filename.toStringz);
            if (surface is null)
            {
                writeln("Failed to load image: ", filename);
                return null;
            }
            SDL_Texture* texture = createTexture(renderer, surface);
            mImageResourceMap[filename] = texture;
        }
        return mImageResourceMap[filename];
    }

private:
    static ResourceManager* mInstance;
    static SDL_Texture*[string] mImageResourceMap;

    static SDL_Texture* createTexture(SDL_Renderer* renderer, SDL_Surface* surface)
    {
        auto colorKey = SDL_MapSurfaceRGB(surface, 255, 0, 255);
        SDL_SetSurfaceColorKey(surface, true, colorKey);
        SDL_Texture* texture = SDL_CreateTextureFromSurface(renderer, surface);
        SDL_DestroySurface(surface);
        SDL_SetTextureScaleMode(texture, SDL_SCALEMODE_NEAREST);
        return texture;
    }
}
