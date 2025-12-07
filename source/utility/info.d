module utility.info;

abstract class Info {}

class BalloonInfo : Info {
    float mSpeed;
    string mSplitColor;
    int mSplitCount;

    this(float speed, string splitColor = null, int splitCount = 0) {
        mSpeed = speed;
        mSplitColor = splitColor;
        mSplitCount = splitCount;
    }
}

class TowerInfo : Info {
    string mBullet;
    string mScript;

    this(string bullet, string script) { 
        mBullet = bullet;
        mScript = script;
    }
}

class BulletInfo : Info {
    float mSpeed;

    this(float speed) {
        mSpeed = speed;
    }
}
 