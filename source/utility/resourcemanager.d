module utility.resourcemanager;

import bindbc.sdl;

import std.string;

// usage looks like: ResourceManager.getInstance().someMethod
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

    // magenta color (RGB: 255, 0, 255) is treated as transparent
    static SDL_Texture* loadImageResource(SDL_Renderer* renderer, string filename)
    {
        if (!(filename in mImageResourceMap))
        {
            SDL_Surface* surface = SDL_LoadBMP(filename.toStringz);
            SDL_Texture* texture = createTexture(renderer, surface);
            mImageResourceMap[filename] = texture;
        }
        return mImageResourceMap[filename];
    }

private:
    static ResourceManager* mInstance;
    static SDL_Texture*[string] mImageResourceMap;

    // wrapper around SDL_CreateTextureFromSurface to create transparent background
    static SDL_Texture* createTexture(SDL_Renderer* renderer, SDL_Surface* surface)
    {
        auto colorKey = SDL_MapSurfaceRGB(surface, 255, 0, 255);
        SDL_SetSurfaceColorKey(surface, true, colorKey);
        SDL_Texture* texture = SDL_CreateTextureFromSurface(renderer, surface);
        SDL_DestroySurface(surface);
        // Use nearest-neighbor scaling to avoid seams between tiles
        SDL_SetTextureScaleMode(texture, SDL_SCALEMODE_NEAREST);
        return texture;
    }
}
