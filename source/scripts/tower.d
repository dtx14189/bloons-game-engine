module scripts.tower;

import bindbc.sdl;

import scripts.script;
import scenes.gameplayscene;
import utility.vec2;
import component;
import gameobject;

abstract class TowerScript : IScript
{
    abstract override void update()
    {
    }
}
