module utility.info;

abstract class Info
{
}

class BalloonInfo : Info
{
    float mSpeed;
    string mSplitColor;
    int mSplitCount;

    this(float speed, string splitColor = null, int splitCount = 0)
    {
        mSpeed = speed;
        mSplitColor = splitColor;
        mSplitCount = splitCount;
    }
}

class TowerInfo : Info
{
    string mBullet;
    string mScript;
    int mCost;

    this(string bullet, string script, int cost)
    {
        mBullet = bullet;
        mScript = script;
        mCost = cost;
    }
}

class BulletInfo : Info
{
    float mSpeed;

    this(float speed)
    {
        mSpeed = speed;
    }
}
