module scripts.balloon;

import bindbc.sdl;

import std.stdio : writeln;

import scripts.script;
import utility.vec2;
import utility.path;
import component;
import gameobject;

class BalloonScript : IScript {
    // the route a balloon travels: a sequence of points
    Path mPath;
    size_t mPathIndex = 0;

    const float mSpeed = 0.1; // hard coded for now

    this(Path path) {
        mPath = path;
    }

    override void update() {
        GameObject go = GameObject.getGameObject(mOwner); // Retrieve the GameObject owner
        if (mPath.reachedEnd(mPathIndex)) {
            go.getScene().destroyBalloon(go);
            return;
        }
        auto transform = cast(TransformComponent)(go.getComponent!(ComponentType.TRANSFORM)());

        // find delta between current position and next point
        Vec2f delta = mPath.getPointLoc(mPathIndex) - transform.getPos();  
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
