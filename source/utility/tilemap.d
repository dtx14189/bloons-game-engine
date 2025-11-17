module utility.tilemap;

import bindbc.sdl;

import std.json;
import std.conv;
import std.stdio : writeln, File;
import std.file : write;
import std.algorithm;
import std.algorithm.mutation : reverse;
import std.container : DList;

import utility.resourcemanager;

struct TileSet {
    SDL_FRect[] mRectTiles; // rectangle storing a specific tile at an index
    string mFilepath;

    this(string filepath) {
        mFilepath = filepath;
        // hard coded for ./assets/images/ground.bmp
        // Assuming a 4x4 tile in the tileset
        mRectTiles ~= SDL_FRect(0, 0, 4, 4);  // Tile 0: grass/empty
        mRectTiles ~= SDL_FRect(4, 0, 4, 4);  // Tile 1: path
        // mRectTiles ~= SDL_FRect(0, 4, 4, 4);  // Tile 2: special tile (for future use)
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

    int getNumTiles() { return cast(int)mRectTiles.length; }

    bool isValidTile(int tileIdx) { 
        return (0 <= tileIdx && tileIdx < mRectTiles.length);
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

    this(SDL_Renderer* renderer, TileSet tileSet, string filepath = null) {
        writeln("Tilemap constructor - start");
        
        mRenderer = renderer;
        mRect = SDL_FRect(0, 0, 640, 480);
        mNumTilesWidth = 12;
        mNumTilesHeight = 12;
        mTileSize = 40;
        mTilesetFilepath = tileSet.mFilepath;

        // Copy the tileset
        mTileSet = tileSet;
        writeln("TileSet copied, has ", mTileSet.mRectTiles.length, " tiles");
        
        // fill in all tiles with data
        writeln("Initializing tiles array...");
        mTiles = new int[][](mNumTilesHeight);
        for (int i = 0; i < mNumTilesHeight; ++i) {
            mTiles[i] = new int[](mNumTilesWidth);
        }

        if (filepath !is null) {
            auto myFile = File(filepath, "r");
            auto jsonFileContents = myFile.byLine.joiner("\n");
            auto jj = parseJSON(jsonFileContents);
        
            foreach (i, rowJson ; jj.array) {
                foreach (j, cell ; rowJson.array) {
                    mTiles[i][j] = cast(int)(cell.integer);
                }
            } 
        } else {
            for (int i = 0; i < mNumTilesHeight; ++i) {
                for (int j = 0; j < mNumTilesWidth; ++j) {
                    mTiles[i][j] = 0;
                }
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
                    return indicesToCoords(i, j);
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
                    return indicesToCoords(i, j);
                }
            }
        }
        return SDL_FPoint(640, 240); // default to middle right
    }

    bool isValidStartPos(int row, int col) {
        return col == 0;
    }
    
    bool isValidEndPos(int row, int col) {
        return col == mNumTilesWidth - 1;
    }    

    // converts a pair of tilemap indices into (x,y) coords
    SDL_FPoint indicesToCoords(int i, int j) {
        return SDL_FPoint(j * mTileSize + mTileSize / 2, i * mTileSize + mTileSize / 2);
    }

    // converts a pair of tilemap coords into (i,j) indices
    // returns (-1, -1) if coords are out of bounds
    SDL_Point coordsToIndices(float x, float y) {
        if (x < mRect.x || x > mRect.x + mRect.w || y < mRect.y || y > mRect.y + mRect.h) {
            return SDL_Point(-1, -1);
        }
        int i = cast(int)(y / mTileSize);
        int j = cast(int)(x / mTileSize);
        return SDL_Point(i, j);
    }

    void setTile(int tile, int row, int col) {
        if (0 <= row && row < mNumTilesHeight && 0 <= col && col < mNumTilesWidth) {
            mTiles[row][col] = tile;
        }
    }

    int getTileSize() { return mTileSize; }

    void save(int mapIdx) {
        int[][] tilesCopy;
        for (int i = 0; i < mTiles.length; ++i) {
            tilesCopy ~= mTiles[i].dup;
        }

        // Default all untouched cells to 0 (grass)
        for (int i = 0; i < tilesCopy.length; ++i) {
            for (int j = 0; j < tilesCopy[0].length; ++j) {
                if (tilesCopy[i][j] == -1) {
                    tilesCopy[i][j] = 0;
                }
            }
        }
        
        JSONValue j = JSONValue(tilesCopy);

        string filepath = "./assets/jsons/map"~(mapIdx+1).to!string~"/tilemap.json";
        write(filepath, j.toString);
    }

    // uses BFS to find the shortest path of indices from (sourceR, sourceC) to (targetR, targetC)
    // shortest path does not include source or target
    SDL_Point[] findShortestPath(int sourceR, int sourceC, int targetR, int targetC) {
        int[2][] dirs = [[-1, 0], [1, 0], [0, -1], [0, 1]];
        
        // -2 means unvisited, -1 means no parent
        int[] parent = new int[](mNumTilesHeight * mNumTilesWidth);
        for (int i = 0; i < parent.length; ++i) {
            parent[i] = -2;
        }

        int source = index(sourceR, sourceC);
        int target = index(targetR, targetC);

        DList!int q;
        q.insertBack(source);
        parent[source] = -1;
        bool reachedTarget = false;
        while (!q.empty) {
            int cur = q.front();
            q.removeFront();
            // break if target is reached
            if (cur == target) {
                reachedTarget = true;
                break;
            }
            int curRow = getRow(cur);
            int curCol = getCol(cur);
            for (int i = 0; i < 4; ++i) {
                int newRow = curRow + dirs[i][0]; 
                int newCol = curCol + dirs[i][1];
                int nei = index(newRow, newCol);
                // check if tile is path
                // Note: isPathTile already checks for out of bounds
                if (!isPathTile(newRow, newCol)) {
                    continue;
                }
                // check if visited
                if (parent[nei] != -2) { 
                    continue;
                }
                parent[nei] = cur;
                q.insertBack(nei);
            }
        }
        
        if (reachedTarget) {
            SDL_Point[] shortestPath;
            int cur = parent[target]; // start one before target
            while (parent[cur] != -1) {
                int curRow = getRow(cur);
                int curCol = getCol(cur);
                shortestPath ~= SDL_Point(curRow, curCol);
                cur = parent[cur];
            }
            return shortestPath.reverse();
        } else {
            return [];
        }
    }
 
    private:
    int index(int r, int c) {
        return r * mNumTilesWidth + c;
    } 

    int getRow(int idx) {
        return idx / mNumTilesWidth;
    }

    int getCol(int idx) {
        return idx % mNumTilesWidth;    
    }
}
