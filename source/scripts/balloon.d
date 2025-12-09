module scripts.balloon;

import bindbc.sdl;

import std.stdio : writeln;
import std.algorithm : min;

import scripts.script;
import utility.vec2;
import utility.path;
import utility.tilemap;
import utility.info;
import component;
import gameobject;

class BalloonScript : IScript
{
    const float tolerance = 0.001;

    // the route a balloon travels: a sequence of points
    Path mPath;
    size_t mPathIndex;
    float mDistAlongPath; // distance travelled

    // mDists[i] is the distance to get to point i of mPath
    // Ex: mDists[0] = 0
    float[] mDists;

    BalloonInfo mInfo;

    this(Path path, float distAlongPath, BalloonInfo info)
    {
        mPath = path;
        mDistAlongPath = distAlongPath;
        mInfo = info;
        if (!mPath.isEmpty())
        {
            float dist = 0;
            mDists ~= dist;
            for (size_t i = 0; i < mPath.numPoints() - 1; ++i)
            {
                dist += mPath.distanceBetween(i, i + 1);
                mDists ~= dist;
            }
        }

        mPathIndex = 0;
        for (size_t i = 0; i < mDists.length; ++i)
        {
            if (mDistAlongPath >= mDists[i])
            {
                mPathIndex = i + 1;
            }
        }
        if (mPathIndex == mDists.length)
        {
            mPathIndex -= 1;
        }
    }

    override void update()
    {
        GameObject go = GameObject.getGameObject(mOwner); // Retrieve the GameObject owner
        if (!go.isAlive)
        {
            go.getScene().modifyMoney(1);
            popped(22.0);
            return;
        }

        if (mPath.reachedEnd(mPathIndex))
        {
            go.getScene().modifyHealth(-1);
            popped(0.0);
            return;
        }

        auto transform = cast(TransformComponent)(go.getComponent!(ComponentType.TRANSFORM)());

        float remainingDist = mInfo.mSpeed;
        while (remainingDist > tolerance)
        {
            // find delta between current position and next point
            Vec2f deltaVec = mPath.getPointLoc(mPathIndex) - transform.getPos();
            float distToNextPoint = deltaVec.magnitude();
            deltaVec.normalize();

            // move in the direction of delta
            float distToTravel = min(distToNextPoint, remainingDist);
            Vec2f newPos = transform.getPos() + deltaVec * distToTravel;
            transform.setPos(newPos);
            mDistAlongPath += distToTravel;
            remainingDist -= distToTravel;

            // if reach the point, then increment mPathIndex
            if (distToTravel >= distToNextPoint - tolerance)
            {
                // writeln("Id: ", mOwner, ", point ", mPathIndex, " reached");
                mPathIndex++;
            }
        }
    }

private:
    // logic for when the balloon is popped
void popped(float gap)
    {
        import utility.resourcemanager; 
        
        GameObject go = GameObject.getGameObject(mOwner);

        // Check if the balloon was killed by a tower (isAlive is false)
        // vs just reaching the end of the path (isAlive is true)
        bool wasHit = !go.isAlive(); 

        if (mInfo.mSplitColor !is null)
        { 
            // If it has a split color (e.g. Blue -> Red), it splits.
            // We do NOT play the sound here, satisfying the "only when disappear" requirement.
            split(gap);
        }
        else
        {
            // If mSplitColor is null, this is the final layer (e.g. Red balloon).
            // It will disappear completely.
            
            // We only play the pop sound if it was actually hit by a tower.
            if (wasHit)
            {
                ResourceManager.getInstance().playSound("./assets/sounds/pop.wav");
            }
        }

        go.getScene().destroyBalloon(go);
    }

    // split balloon
    void split(float gap)
    {
        GameObject go = GameObject.getGameObject(mOwner);
        ref scene = go.mGameplayScene;

        for (size_t i = 0; i < mInfo.mSplitCount; ++i)
        {
            float dist = mDistAlongPath - i * gap;

            float x;
            float y;
            int pathIdx;
            if (dist < tolerance)
            {
                Vec2f start = mPath.getStartLoc();
                x = start.x + dist;
                y = start.y;
                pathIdx = 0;
            }
            else
            {
                // search for what indices dist is between
                int left = 0;
                int right = cast(int)(mDists.length) - 1;
                while (left <= right)
                {
                    int mid = (left + right) / 2;
                    if (dist < mDists[mid])
                    {
                        right = mid - 1;
                    }
                    else
                    {
                        left = mid + 1;
                    }
                }

                size_t idx1 = left - 1;
                size_t idx2 = left;

                Vec2f point1 = mPath.getPointLoc(idx1);
                Vec2f point2 = mPath.getPointLoc(idx2);

                Vec2f deltaVec = point2 - point1;
                deltaVec.normalize();
                Vec2f pt = point1 + deltaVec * (dist - mDists[idx1]);
                x = pt.x;
                y = pt.y;
                pathIdx = cast(int) idx2;
            }

            int splitColorIdx = scene.mApp.getIdx("balloons", mInfo.mSplitColor);
            go.mGameplayScene.makeBalloon(splitColorIdx, x, y, mPath, dist);
        }
    }
}
