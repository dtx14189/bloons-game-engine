module scripts.balloons.green;

import scripts.balloons.balloon;
import utility.path;
import gameobject;

class GreenBalloonScript : BalloonScript {
    const float greenSpeed = 0.2; // hard coded

    this(Path path) {
        super(path);
        mSpeed = greenSpeed;
    }

    override void update() {
        super.update();
    }

    // when green balloons are popped, they become blue
    override void popped() {
        switchColor("blue");
        GameObject go = GameObject.getGameObject(mOwner);
        go.setAliveState(true);
    }
}
