module scripts.balloons.blue;

import scripts.balloons.balloon;
import utility.path;
import gameobject;

class BlueBalloonScript : BalloonScript {
    const float blueSpeed = 0.15; // hard coded

    this(Path path) {
        super(path);
        mSpeed = blueSpeed;
    }

    override void update() {
        super.update();
    }

    override void popped() {
        switchColor("red");
        GameObject go = GameObject.getGameObject(mOwner);
        go.setAliveState(true);
    }
}
