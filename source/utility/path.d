module utility.path;

import bindbc.sdl;

import std.stdio : File;
import std.json;
import std.file : write;
import std.conv;
import std.algorithm;
import std.algorithm.mutation : reverse;

import utility.gui;
import utility.vec2;
import utility.textrenderer;

struct Point
{
    Vec2f mLoc;
    bool mDraw;

    Vec2f getLoc()
    {
        return mLoc;
    }

    float getX()
    {
        return mLoc.x;
    }

    float getY()
    {
        return mLoc.y;
    }

    bool isDraw()
    {
        return mDraw;
    }

    static float distanceBetweenPoints(Point p1, Point p2)
    {
        return distance!(Vec2f)(p1.mLoc, p2.mLoc);
    }
}

// a path is a sequence (list) of points
class Path
{
    Point[] mPoints;

    this(string filepath = null)
    {
        if (filepath !is null)
        {
            auto myFile = File(filepath, "r");
            auto jsonFileContents = myFile.byLine.joiner("\n");
            auto j = parseJSON(jsonFileContents);

            foreach (coords; j.array)
            {
                addPoint(coords.array[0].floating, coords.array[1].floating);
            }
        }
    }

    size_t numPoints()
    {
        return mPoints.length;
    }

    void addWaypoint(float x, float y)
    {
        if (Vec2f(x, y) == getEndLoc())
        { // prohibit adding duplicate points
            return;
        }
        mPoints ~= Point(Vec2f(x, y), true);
    }

    void addPoint(float x, float y)
    {
        insertPoint(mPoints.length, x, y);
    }

    void insertPoint(size_t idx, float x, float y)
    {
        if (idx >= mPoints.length + 1)
        {
            return;
        }
        mPoints.length += 1;
        for (size_t i = mPoints.length - 1; i >= idx + 1; --i)
        {
            mPoints[i] = mPoints[i - 1];
        }
        mPoints[idx] = Point(Vec2f(x, y), false);
    }

    float distanceBetween(size_t idx1, size_t idx2)
    {
        if (idx1 >= mPoints.length + 1 || idx2 >= mPoints.length + 1)
        {
            return 0.0;
        }
        float dist = 0;
        for (size_t i = idx1; i < idx2; ++i)
        {
            dist += Point.distanceBetweenPoints(mPoints[i], mPoints[i + 1]);
        }
        return dist;
    }

    Vec2f getPointLoc(size_t pathIndex)
    {
        if (pathIndex < 0 || pathIndex >= mPoints.length)
        {
            return Vec2f(-1, -1);
        }
        return mPoints[pathIndex].getLoc();
    }

    Vec2f getStartLoc()
    {
        return getPointLoc(0);
    }

    Vec2f getEndLoc()
    {
        if (isEmpty())
        {
            return Vec2f(-1, -1);
        }
        return mPoints[$ - 1].getLoc();
    }

    void removeWaypoint()
    {
        removeBack();
        while (!isEmpty() && !mPoints[$ - 1].isDraw())
        { // clear out all non waypoints
            removeBack();
        }
    }

    void removeBack()
    {
        if (!isEmpty())
        {
            int len = cast(int) mPoints.length;
            mPoints.remove(len - 1);
            mPoints.length = len - 1;
        }
    }

    bool reachedEnd(size_t pathIndex)
    {
        return (pathIndex >= mPoints.length);
    }

    void render(SDL_Renderer* renderer)
    {
        if (!isEmpty())
        {
            drawPoint(renderer, mPoints[0], 0, 255, 0); // green
            for (int i = 1; i < mPoints.length; ++i)
            {
                if (i + 1 == mPoints.length)
                { // last point in path
                    drawPoint(renderer, mPoints[i], 255, 0, 0); // red
                }
                else
                {
                    drawPoint(renderer, mPoints[i], 0, 0, 0);
                }
                SDL_SetRenderDrawColor(renderer, 0, 0, 0, SDL_ALPHA_OPAQUE);
                SDL_RenderLine(renderer, mPoints[i - 1].getX(),
                        mPoints[i - 1].getY(), mPoints[i].getX(), mPoints[i].getY());
            }
        }
    }

    void save(string filepath)
    { // filepath is ./assets/jsons/map/wave/path.json
        float[][] points;
        for (int i = 0; i < mPoints.length; ++i)
        {
            points ~= [mPoints[i].getX(), mPoints[i].getY()];
        }

        JSONValue j = JSONValue(points);

        write(filepath, j.toString);
    }

    bool isEmpty()
    {
        return mPoints.length == 0;
    }

private:
    void drawPoint(SDL_Renderer* renderer, Point point, ubyte r, ubyte g, ubyte b)
    {
        if (point.isDraw())
        {
            float x = point.getX() - 4;
            float y = point.getY() - 4;
            drawFilledRect(renderer, x, y, 8, 8, r, g, b);
        }
    }
}
