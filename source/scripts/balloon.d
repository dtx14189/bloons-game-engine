module scripts.balloon;

import bindbc.sdl;

import std.stdio : writeln, File;
import std.algorithm;
import std.json;
import std.conv;
import std.file : write;

import scripts.script;
import utility.textrenderer;
import utility.vec2;
import component;
import gameobject;

// a path is a sequence (list) of points
class Path {
    Vec2f[] mPoints;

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

    void addPoint(float x, float y) {
        mPoints ~= Vec2f(x, y);
    }

    Vec2f getPoint(size_t mPathIndex) {
        return mPoints[mPathIndex];
    }

    Vec2f getStart() {
        if (mPoints.length == 0) {
            return Vec2f(-1, -1);
        }
        return getPoint(0);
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
                SDL_RenderLine(renderer, mPoints[i-1].x, mPoints[i-1].y, mPoints[i].x, mPoints[i].y);
            }
        }
    }

    void save(int mapIdx) {
        float[][] points;
        for(int i = 0; i < mPoints.length; ++i) {
            points ~= [mPoints[i].x, mPoints[i].y];
        }

        JSONValue j = JSONValue(points);
        
        string filepath = "./assets/jsons/map"~(mapIdx+1).to!string~"/path.json";
        write(filepath, j.toString);
    }

    private:
    void drawPoint(SDL_Renderer* renderer, Vec2f point) {
        float x = point.x - 4;
        float y = point.y - 4;
        TextRenderer.drawPixel(renderer, x, y, 8);
    }
}

class BalloonScript : IScript {
    // the route a balloon travels: a sequence of points
    Path mPath;
    size_t mPathIndex = 0;

    const float mSpeed = 0.2; // hard coded for now

    this(Path path) {
        mPath = path;
    }

    override void update() {
        if (mPath.reachedEnd(mPathIndex)) {
            return;
        }
        GameObject go = GameObject.getGameObject(mOwner); // Retrieve the GameObject owner
        auto transform = cast(TransformComponent)(go.getComponent!(ComponentType.TRANSFORM)());

        // find delta between current position and next point
        Vec2f delta = mPath.getPoint(mPathIndex) - transform.getPos();  
        float dist = delta.magnitude();
        delta.normalize(); 
        
        // move in the direction of delta
        Vec2f newPos = transform.getPos() + delta * mSpeed;
        transform.setPos(newPos);
        
        // if reach the point, then increment mPathIndex
        if (mSpeed >= dist) {
            writeln("Id: ", mOwner, ", point ", mPathIndex, " reacehd");
            mPathIndex++;
        }
    }
}
