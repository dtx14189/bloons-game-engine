module scripts.towers.sniper;

import bindbc.sdl;

import scripts.tower;
import scenes.gameplayscene;
import utility.vec2;
import component;
import gameobject;

/// A long-range, slow-firing tower (sniper-style).
class SniperTowerScript : TowerScript
{
    // Much longer range, but slower cooldown.
    const float mAttackRange = 220.0f;
    const long mCooldownMs = 1000;
    long mLastShotTick = 0;

    override void update()
    {
        GameObject owner = GameObject.getGameObject(mOwner);
        GameplayScene scene = owner.getScene();
        auto transform = cast(TransformComponent)(owner.getComponent!(ComponentType.TRANSFORM)());
        if (transform is null)
        {
            return;
        }

        long now = SDL_GetTicks();
        if (mLastShotTick != 0 && now - mLastShotTick < mCooldownMs)
        {
            return;
        }

        Vec2f towerPos = transform.getPos();
        GameObject target = scene.getNearestBalloon(towerPos, mAttackRange);
        if (target !is null)
        {
            scene.spawnBullet(owner, target);
            mLastShotTick = now;
        }
    }
}
