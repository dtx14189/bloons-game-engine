module scripts.bullet;

import scripts.script;
import scenes.gameplayscene;
import utility.vec2;
import component;
import gameobject;

class BulletScript : IScript {
    GameplayScene mScene;
    size_t mTargetId;

    const float mSpeed = 1.0f;

    this(GameplayScene scene, size_t targetId) {
        mScene = scene;
        mTargetId = targetId;
    }

    override void update() {
        GameObject owner = GameObject.getGameObject(mOwner);
        auto bulletTransform = cast(TransformComponent)(owner.getComponent!(ComponentType.TRANSFORM)());
        if (bulletTransform is null) {
            return;
        }

        GameObject target = mScene.getBalloonById(mTargetId);
        if (target is null) {
            mScene.destroyBullet(owner);
            return;
        }

        auto targetTransform = cast(TransformComponent)(target.getComponent!(ComponentType.TRANSFORM)());
        if (targetTransform is null) {
            mScene.destroyBullet(owner);
            return;
        }

        Vec2f dir = targetTransform.getPos() - bulletTransform.getPos();
        float distance = cast(float)dir.magnitude();
        if (distance <= mSpeed) {
            mScene.destroyBalloon(target);
            mScene.destroyBullet(owner);
            return;
        }

        dir.normalize();
        Vec2f newPos = bulletTransform.getPos() + dir * mSpeed;
        bulletTransform.setPos(newPos);
    }
}

