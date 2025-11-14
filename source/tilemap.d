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
    int mMapIndex;
    string mTilesetFilepath; // Store the filepath

    this(SDL_Renderer* renderer, TileSet tileSet, int mapIndex) {
        import std.stdio;
        writeln("Tilemap constructor - start");
        
        mRenderer = renderer;
        mRect = SDL_FRect(0, 0, 640, 480);
        mNumTilesWidth = 16;
        mNumTilesHeight = 12;
        mTileSize = 40;
        mMapIndex = mapIndex;
        mTilesetFilepath = tileSet.mFilepath;

        // Copy the tileset
        mTileSet = tileSet;
        writeln("TileSet copied, has ", mTileSet.mRectTiles.length, " tiles");
        
        // initialize all tiles to "empty" (grass)
        writeln("Initializing tiles array...");
        mTiles = new int[][](mNumTilesHeight);
        for (int i = 0; i < mNumTilesHeight; ++i) {
            mTiles[i] = new int[](mNumTilesWidth);
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = 0; // Initialize to tile 0 (grass)
            }
        }
        writeln("Tiles array initialized");
        
        // Setup map based on index
        writeln("Setting up map ", mapIndex);
        setupMap(mapIndex);
        writeln("Tilemap constructor - complete");
    }

    void setupMap(int mapIndex) {
        switch (mapIndex) {
            case 0:
                setupMap1(); // Easy - straight path
                break;
            case 1:
                setupMap2(); // Medium - L-shaped path
                break;
            case 2:
                setupMap3(); // Hard - S-shaped path
                break;
            default:
                setupMap1();
                break;
        }
    }

    // Map 1: Simple straight path (Easy)
    void setupMap1() {
        // Fill background
        for (int i = 0; i < mNumTilesHeight; ++i) {
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = 0;
            }
        }

        // Horizontal path in the middle
        for (int j = 0; j < mNumTilesWidth; ++j) {
            mTiles[5][j] = 1;
            mTiles[6][j] = 1;
        }
    }

    // Map 2: L-shaped path (Medium)
    void setupMap2() {
        // Fill background
        for (int i = 0; i < mNumTilesHeight; ++i) {
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = 0;
            }
        }

        // Horizontal section (left side)
        for (int j = 0; j < 8; ++j) {
            mTiles[5][j] = 1;
            mTiles[6][j] = 1;
        }

        // Vertical section going down
        for (int i = 5; i < 10; ++i) {
            mTiles[i][7] = 1;
            mTiles[i][8] = 1;
        }

        // Horizontal section (right side)
        for (int j = 8; j < mNumTilesWidth; ++j) {
            mTiles[9][j] = 1;
            mTiles[10][j] = 1;
        }
    }

    // Map 3: S-shaped path (Hard)
    void setupMap3() {
        // Fill background
        for (int i = 0; i < mNumTilesHeight; ++i) {
            for (int j = 0; j < mNumTilesWidth; ++j) {
                mTiles[i][j] = 0;
            }
        }

        // First horizontal section (top)
        for (int j = 0; j < 10; ++j) {
            mTiles[2][j] = 1;
            mTiles[3][j] = 1;
        }

        // First vertical section going down
        for (int i = 3; i < 7; ++i) {
            mTiles[i][9] = 1;
            mTiles[i][10] = 1;
        }

        // Second horizontal section (middle, going left)
        for (int j = 5; j < 10; ++j) {
            mTiles[6][j] = 1;
            mTiles[7][j] = 1;
        }

        // Second vertical section going down
        for (int i = 7; i < 10; ++i) {
            mTiles[i][5] = 1;
            mTiles[i][6] = 1;
        }

        // Final horizontal section (bottom, going right)
        for (int j = 6; j < mNumTilesWidth; ++j) {
            mTiles[9][j] = 1;
            mTiles[10][j] = 1;
        }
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
                    return SDL_FPoint(j * mTileSize + mTileSize / 2, 
                                     i * mTileSize + mTileSize / 2);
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
                    return SDL_FPoint(j * mTileSize + mTileSize / 2, 
                                     i * mTileSize + mTileSize / 2);
                }
            }
        }
        return SDL_FPoint(640, 240); // default to middle right
    }
}