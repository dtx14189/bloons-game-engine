module tilemap;

import bindbc.sdl;
import resourcemanager;

struct TileSet {
    SDL_FRect[] mRectTiles; // rectangle storing a specific tile at an index
    string mFilepath;

    this(string filepath) {
        mFilepath = filepath;
        // hard coded for ./assets/images/ground.bmp
        // Assuming a 4x4 tile in the tileset
        mRectTiles ~= SDL_FRect(0, 0, 4, 4);  // Tile 0: grass/empty
        mRectTiles ~= SDL_FRect(4, 0, 4, 4);  // Tile 1: path
        mRectTiles ~= SDL_FRect(0, 4, 4, 4);  // Tile 2: special tile (for future use)
    }

    // renders the tile corresponding to tileIdx at position (x, y)
    void renderTile(SDL_Renderer* renderer, int tileIdx, float x, float y, float tileSize) {
        import std.stdio;
        
        if (renderer is null) {
            writeln("ERROR: renderer is null in renderTile!");
            return;
        }
        
        if (tileIdx < 0 || tileIdx >= mRectTiles.length) {
            return;
        }
        
        SDL_FRect selection = mRectTiles[tileIdx];
        SDL_FRect location = SDL_FRect(x, y, tileSize, tileSize);
        
        SDL_Texture* tex = ResourceManager.getInstance().loadImageResource(renderer, mFilepath);
        if (tex is null) {
            static bool warned = false;
            if (!warned) {
                writeln("ERROR: Failed to load texture from ", mFilepath);
                warned = true;
            }
            return;
        }
        
        // Use SDL_RenderTexture for SDL3 (note the pointer arguments)
        int result = SDL_RenderTexture(renderer, tex, &selection, &location);
        if (result != 0) {
            static bool warnedRender = false;
            if (!warnedRender) {
                import std.string;
                writeln("ERROR: SDL_RenderTexture failed: ", fromStringz(SDL_GetError()));
                warnedRender = true;
            }
        }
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
    string mTilesetFilepath; // Store the filepath

    this(SDL_Renderer* renderer, TileSet tileSet, int[][] grid) {
        import std.stdio;
        writeln("Tilemap constructor - start");
        
        mRenderer = renderer;
        mRect = SDL_FRect(0, 0, 640, 480);
        mNumTilesWidth = 16;
        mNumTilesHeight = 12;
        mTileSize = 40;
        mTilesetFilepath = tileSet.mFilepath;

        // Copy the tileset
        mTileSet = tileSet;
        writeln("TileSet copied, has ", mTileSet.mRectTiles.length, " tiles");
        
        // fill in all tiles with grid
        writeln("Initializing tiles array...");
        mTiles = new int[][](mNumTilesHeight);
        for (int i = 0; i < mNumTilesHeight; ++i) {
            mTiles[i] = new int[](mNumTilesWidth);
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = grid[i][j]; 
            }
        }
        writeln("Tiles array initialized");
    }

    void render() {
        import std.stdio;
        static bool firstRender = true;
        if (firstRender) {
            writeln("Tilemap.render() called");
            writeln("  Renderer: ", mRenderer !is null ? "valid" : "NULL");
            writeln("  Tiles dimensions: ", mNumTilesHeight, "x", mNumTilesWidth);
            writeln("  TileSet tiles: ", mTileSet.mRectTiles.length);
            firstRender = false;
        }
        
        // render all tiles
        for (int i = 0; i < mNumTilesHeight; ++i) {
            for (int j = 0; j < mNumTilesWidth; ++j) {
                float x = j * mTileSize;
                float y = i * mTileSize;
                int tileIdx = mTiles[i][j];
                
                if (tileIdx >= 0 && tileIdx < mTileSet.mRectTiles.length) {
                    mTileSet.renderTile(mRenderer, tileIdx, x, y, mTileSize);
                }
            }
        }
    }

    // Helper method to get path tiles (useful for spawning/movement later)
    bool isPathTile(int row, int col) {
        if (row < 0 || row >= mNumTilesHeight || col < 0 || col >= mNumTilesWidth) {
            return false;
        }
        return mTiles[row][col] == 1;
    }

    // Get starting position for enemies (left side of path)
    SDL_FPoint getStartPosition() {
        // Find the first path tile from the left
        for (int j = 0; j < mNumTilesWidth; ++j) {
            for (int i = 0; i < mNumTilesHeight; ++i) {
                if (mTiles[i][j] == 1) {
                    return tilemapIndicesToCoords(i, j);
                }
            }
        }
        return SDL_FPoint(0, 240); // default to middle left
    }

    // Get end position for path (right side)
    SDL_FPoint getEndPosition() {
        // Find the last path tile from the right
        for (int j = mNumTilesWidth - 1; j >= 0; --j) {
            for (int i = 0; i < mNumTilesHeight; ++i) {
                if (mTiles[i][j] == 1) {
                    return tilemapIndicesToCoords(i, j);
                }
            }
        }
        return SDL_FPoint(640, 240); // default to middle right
    }

    // converts a pair of tilemap indices into (x,y) coords
    SDL_FPoint tilemapIndicesToCoords(int i, int j) {
        return SDL_FPoint(j * mTileSize + mTileSize / 2, i * mTileSize + mTileSize / 2);
    }
}
