module scene;

import bindbc.sdl;

import tilemap;
import gameobject;

struct Scene {
    Tilemap mTilemap;
    GameObject[] mGameObjects;

    this(SDL_Renderer* renderer, string filepath) {
        TileSet tileSet = TileSet("temp");
        mTilemap = Tilemap(renderer, tileSet, "temp");
    }

    void render() {
        mTilemap.render();
    }
}
