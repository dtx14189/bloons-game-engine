module scripts.balloon;

import scripts.script;

import std.stdio;

import gameobject;
import component;
import vec2;

// a path is a sequence (list) of points
class Path {
    Vec2f[] mPoints;

    this() {} 

    void addPoint(float x, float y) {
        mPoints ~= Vec2f(x, y);
    }

    Vec2f getPoint(size_t mPathIndex) {
        return mPoints[mPathIndex];
    }

    bool reachedEnd(size_t mPathIndex) {
        return (mPathIndex >= mPoints.length);
    }
}

class BalloonScript : IScript {
    // the route a balloon travels: a sequence of points
    Path mPath;
    size_t mPathIndex = 0;

    const float mSpeed = 0.1; // hard coded for now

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
