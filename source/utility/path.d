module utility.path;

import bindbc.sdl;

import std.stdio : File;
import std.json;
import std.file : write;
import std.conv;
import std.algorithm;

import utility.vec2;
import utility.textrenderer;

struct Point {
    Vec2f mLoc;
    bool mDraw;

    Vec2f getLoc() { return mLoc; }
    float getX() { return mLoc.x; }
    float getY() { return mLoc.y; }
    bool isDraw() { return mDraw; }
}

// a path is a sequence (list) of points
class Path {
    Point[] mPoints;

    this(string filepath = null) {
        if (filepath !is null) {
            auto myFile = File(filepath, "r");
            auto jsonFileContents = myFile.byLine.joiner("\n");
            auto j = parseJSON(jsonFileContents);

            foreach (coords ; j.array) {
                addPoint(coords.array[0].floating, coords.array[1].floating);
            }
        }
    } 

    void addWaypoint(float x, float y) {
        mPoints ~= Point(Vec2f(x, y), true);
    }

    void addPoint(float x, float y) {
        mPoints ~= Point(Vec2f(x, y), false);
    }

    Vec2f getPointLoc(size_t mPathIndex) {
        if (mPathIndex < 0 || mPathIndex >= mPoints.length) {
            return Vec2f(-1, -1);
        }
        return mPoints[mPathIndex].getLoc();
    }

    Vec2f getStartLoc() {
        return getPointLoc(0);
    }

    Vec2f getEndLoc() {
        if (mPoints.length == 0) {
            return Vec2f(-1, -1);
        }
        return mPoints[$ - 1].getLoc();
    }

    bool reachedEnd(size_t mPathIndex) {
        return (mPathIndex >= mPoints.length);
    }

    void render(SDL_Renderer* renderer) {
        if (mPoints.length >= 1) {
            SDL_SetRenderDrawColor(renderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
            drawPoint(renderer, mPoints[0]);
            for (int i = 1; i < mPoints.length; ++i) {
                drawPoint(renderer, mPoints[i]);
                SDL_RenderLine(renderer, mPoints[i-1].getX(), mPoints[i-1].getY(), mPoints[i].getX(), mPoints[i].getY());
            }
        }
    }

    void save(int mapIdx) {
        float[][] points;
        for(int i = 0; i < mPoints.length; ++i) {
            points ~= [mPoints[i].getX(), mPoints[i].getY()];
        }

        JSONValue j = JSONValue(points);
        
        string filepath = "./assets/jsons/map"~(mapIdx+1).to!string~"/path.json";
        write(filepath, j.toString);
    }

    private:
    void drawPoint(SDL_Renderer* renderer, Point point) {
        if (point.isDraw()) {
            float x = point.getX() - 4;
            float y = point.getY() - 4;
            TextRenderer.drawPixel(renderer, x, y, 8);
        }
    }
}
