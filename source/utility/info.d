module utility.info;

abstract class Info
{
    float mWidth;
    float mHeight;

    this(float width, float height)
    {
        mWidth = width;
        mHeight = height;
    }
}

class BalloonInfo : Info
{
    float mSpeed;
    string mSplitColor;
    int mSplitCount;

    this(float width, float height, float speed, string splitColor = null, int splitCount = 0)
    {
        super(width, height);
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
    long mAttackRange;
    long mCooldownMS;

    this(float width, float height, string bullet, string script, int cost,
            long attackRange, long cooldownMS)
    {
        super(width, height);
        mBullet = bullet;
        mScript = script;
        mCost = cost;
        mAttackRange = attackRange;
        mCooldownMS = cooldownMS;
    }
}

class BulletInfo : Info
{
    float mSpeed;

    this(float width, float height, float speed)
    {
        super(width, height);
        mSpeed = speed;
    }
}
