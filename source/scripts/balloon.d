module scripts.balloon;

import bindbc.sdl;

import std.stdio : writeln;

import scripts.script;
import utility.vec2;
import utility.path;
import utility.tilemap;
import utility.info;
import component;
import gameobject;

class BalloonScript : IScript {
    // the route a balloon travels: a sequence of points
    Path mPath;
    size_t mPathIndex;

    BalloonInfo mInfo;

    this(Path path, BalloonInfo info) {
        mPath = path;
        mPathIndex = 0;

        mInfo = info;
    }

    override void update() {
        GameObject go = GameObject.getGameObject(mOwner); // Retrieve the GameObject owner
        if (mPath.reachedEnd(mPathIndex)) {
            go.getScene().modifyHealth(-1);
            popped();
            return;
        }
        auto transform = cast(TransformComponent)(go.getComponent!(ComponentType.TRANSFORM)());

        // find delta between current position and next point
        Vec2f delta = mPath.getPointLoc(mPathIndex) - transform.getPos();  
        float dist = delta.magnitude();
        delta.normalize(); 
        
        // move in the direction of delta
        Vec2f newPos = transform.getPos() + delta * mInfo.mSpeed;
        transform.setPos(newPos);
        
        // if reach the point, then increment mPathIndex
        if (mInfo.mSpeed >= dist) {
            writeln("Id: ", mOwner, ", point ", mPathIndex, " reacehd");
            mPathIndex++;
        }

        if (!go.isAlive) {
            go.getScene().modifyMoney(1);
            popped();
        }        
    }

    // logic for when the balloon is popped
    void popped() {
        GameObject go = GameObject.getGameObject(mOwner);
        if (mInfo.mSplitColor !is null) { // destroy balloon
            switchColor(mInfo.mSplitColor);
            go.setAliveState(true);
        } else { // split balloon (note: could split into only one)
            go.getScene().destroyBalloon(go);
        }
    }

    void switchColor(string newColor) {
        GameObject go = GameObject.getGameObject(mOwner);
        SDL_Renderer* renderer = go.getScene().mRenderer;

        string bmpFilepath = go.getScene().getBmpFilepath("balloons");
        SDL_FRect* selection = go.getScene().getSelection("balloons", newColor);
        go.addComponent!(ComponentType.TEXTURE)(new TextureComponent(renderer, bmpFilepath, selection));

        BalloonScript newScript = go.getScene().generateBalloonScript(newColor, mPath);
        newScript.mPathIndex = mPathIndex;
        go.assignScript(newScript);
    }
}
