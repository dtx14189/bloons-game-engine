module scripts.tower;

import bindbc.sdl;

import scripts.script;
import scenes.gameplayscene;
import utility.vec2;
import component;
import gameobject;

abstract class TowerScript : IScript
{
    long mAttackRange;
    long mCooldownMs;
    long mLastShotTick;

    this(long attackRange, long cooldownMS) 
    {
        mAttackRange = attackRange;
        mCooldownMs = cooldownMS;
        mLastShotTick = 0;
    }

    abstract override void update()
    {
    }
}
