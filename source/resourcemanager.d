module resourcemanager;

import bindbc.sdl;

import std.string;

// usage looks like: ResourceManager.getInstance().someMethod
struct ResourceManager {
    static ResourceManager* getInstance() {
        if (mInstance is null) {
            mInstance = new ResourceManager();
        }
        return mInstance;
    }    

    static SDL_Texture* loadImageResource(SDL_Renderer* renderer, string filename) {
        if (!(filename in mImageResourceMap)) {
            SDL_Surface* surface = SDL_LoadBMP(filename.toStringz);
            SDL_Texture* texture  = SDL_CreateTextureFromSurface(renderer, surface);
            SDL_DestroySurface(surface);
            mImageResourceMap[filename] = texture;
        }
        return mImageResourceMap[filename];
    }

    private:
        static ResourceManager* mInstance;
        static SDL_Texture*[string] mImageResourceMap;
}
