module scripts.tower;

import bindbc.sdl;

import scripts.script;
import scenes.gameplayscene;
import utility.vec2;
import component;
import gameobject;

class TowerScript : IScript {
    GameplayScene mScene;

    const float mAttackRange = 140.0f;
    const long mCooldownMs = 600;
    long mLastShotTick = 0;

    this(GameplayScene scene) {
        mScene = scene;
    }

    override void update() {
        if (mScene is null) {
            return;
        }

        GameObject owner = GameObject.getGameObject(mOwner);
        auto transform = cast(TransformComponent)(owner.getComponent!(ComponentType.TRANSFORM)());
        if (transform is null) {
            return;
        }

        long now = SDL_GetTicks();
        if (mLastShotTick != 0 && now - mLastShotTick < mCooldownMs) {
            return;
        }

        Vec2f towerPos = transform.getPos();
        GameObject target = mScene.getNearestBalloon(towerPos, mAttackRange);
        if (target !is null) {
            mScene.spawnBullet(towerPos, target);
            mLastShotTick = now;
        }
    }
}

