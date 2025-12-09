module scripts.bullet;

import scripts.script;
import scenes.gameplayscene;
import utility.vec2;
import utility.info;
import component;
import gameobject;

class BulletScript : IScript
{
    BulletInfo mInfo;
    size_t mTargetId;

    this(BulletInfo info, size_t targetId)
    {
        mInfo = info;
        mTargetId = targetId;
    }

    override void update()
    {
        GameObject owner = GameObject.getGameObject(mOwner);
        GameplayScene scene = owner.getScene();
        if (!owner.isAlive())
        {
            scene.destroyBullet(owner);
            return;
        }

        auto bulletTransform = cast(TransformComponent)(
                owner.getComponent!(ComponentType.TRANSFORM)());
        if (bulletTransform is null)
        {
            return;
        }

        GameObject target = GameObject.getGameObject(mTargetId);
        if (target is null)
        {
            owner.setAliveState(false);
            return;
        }

        auto targetTransform = cast(TransformComponent)(
                target.getComponent!(ComponentType.TRANSFORM)());
        if (targetTransform is null)
        {
            owner.setAliveState(false);
            return;
        }

        Vec2f dir = targetTransform.getPos() - bulletTransform.getPos();
        float distance = cast(float) dir.magnitude();
        if (distance <= mInfo.mSpeed)
        {
            target.setAliveState(false);
            owner.setAliveState(false);
            return;
        }

        dir.normalize();
        Vec2f newPos = bulletTransform.getPos() + dir * mInfo.mSpeed;
        bulletTransform.setPos(newPos);
    }
}
