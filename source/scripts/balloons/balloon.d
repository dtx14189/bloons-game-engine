module scripts.balloons.balloon;

import bindbc.sdl;

import std.stdio : writeln;

import scripts.script;
import utility.vec2;
import utility.path;
import component;
import gameobject;

abstract class BalloonScript : IScript {
    // the route a balloon travels: a sequence of points
    Path mPath;
    size_t mPathIndex;

    float mSpeed; 

    this(Path path) {
        mPath = path;
        mPathIndex = 0;

        mSpeed = 0.0;
    }

    override abstract void update() {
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

        if (!go.isAlive) {
            popped();
        }        
    }

    // logic for when the balloon is hit by a bullet
    abstract void popped() {}

    void switchColor(string newColor) {
        GameObject go = GameObject.getGameObject(mOwner);
        SDL_Renderer* renderer = go.getScene().mRenderer;
        string texturePath = go.getScene().mColorMap[newColor];
        go.addComponent!(ComponentType.TEXTURE)(new TextureComponent(renderer, texturePath));

        BalloonScript newScript = go.getScene().mBalloonScriptMap[newColor](mPath);
        newScript.mPathIndex = mPathIndex;
        go.assignScript(newScript);
    }
}
