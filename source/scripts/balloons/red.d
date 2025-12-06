module scripts.balloons.red;

import scripts.balloons.balloon;
import utility.path;
import gameobject;

class RedBalloonScript : BalloonScript {
    const float redSpeed = 0.1; // hard coded

    this(Path path) {
        super(path);
        mSpeed = redSpeed;
    }

    override void update() {
        super.update();
    }

    override void popped() {
        GameObject go = GameObject.getGameObject(mOwner);
        go.getScene().destroyBalloon(go);
    }
}
