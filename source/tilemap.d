module tilemap;

import bindbc.sdl;

import resourcemanager;

struct TileSet {
    SDL_FRect[] mRectTiles; // rectangle storing a specific tile at an index

    this(string filepath) {
        // hard coded for ./assets/images/ground.bmp
        mRectTiles ~= SDL_FRect(0, 0, 4, 4);
        mRectTiles ~= SDL_FRect(4, 0, 4, 4);
    }

    // renders the tile corresponding to tileIdx at position (x, y)
    void renderTile(SDL_Renderer* renderer, int tileIdx, float x, float y, float tileSize) {
        if (tileIdx < 0 || tileIdx >= mRectTiles.length) {
            return;
        }
        
        SDL_FRect selection = mRectTiles[tileIdx];
        SDL_FRect location = SDL_FRect(x, y, tileSize, tileSize);
        SDL_Texture* tex = ResourceManager.getInstance().loadImageResource(renderer, "./assets/images/ground.bmp");
        SDL_RenderTexture(renderer, tex, &selection, &location);
    }
}

struct Tilemap {
    SDL_Renderer* mRenderer;

    SDL_FRect mRect; // rectangle that the tilemap fill
    int mNumTilesWidth; // number of tiles across the width
    int mNumTilesHeight; // number of tiles across the height
    int mTileSize; // length of a side of a tile

    TileSet mTileSet; // set of available tiles
    int[][] mTiles;

    this(SDL_Renderer* renderer, TileSet tileSet, string filepath) {
        mRenderer = renderer;
        mRect = SDL_FRect(0, 0, 640, 480);
        mNumTilesWidth = 16;
        mNumTilesHeight = 12;
        mTileSize = 40;

        mTileSet = tileSet;
        
        // initialize all tiles to "empty"
        mTiles = new int[][](mNumTilesHeight);
        for (int i = 0; i < mNumTilesHeight; ++i) {
            mTiles[i] = new int[](mNumTilesWidth);
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = -1;
            }
        }
        
        setupSimplePath();
    }

    // hard coded just for testing purposes
    void setupSimplePath() {
        for (int i = 0; i < mNumTilesHeight; ++i) {
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = 0;
            }
        }

        for (int j = 0; j < mNumTilesWidth; ++j) {
            mTiles[5][j] = 1;
            mTiles[6][j] = 1;
        }
    }

    void render() {
        // render all tiles
        for (int i = 0; i < mNumTilesHeight; ++i) {
            for (int j = 0; j < mNumTilesWidth; ++j) {
                float x = j * mTileSize;
                float y = i * mTileSize;
                mTileSet.renderTile(mRenderer, mTiles[i][j], x, y, mTileSize);
            }
        }
    }
}
