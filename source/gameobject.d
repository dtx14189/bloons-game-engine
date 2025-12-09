module gameobject;

import bindbc.sdl;

import std.conv;

import scenes.gameplayscene;
import scripts.script;
import component;

enum GameObjectType
{
    BALLOON,
    BULLET,
    TOWER
}

class GameObject
{
    // Map of all game objects
    static GameObject[size_t] sGameObjects;

    // Retrieve a GameObject by Id
    static GameObject getGameObject(size_t id)
    {
        if (id in sGameObjects)
        {
            return sGameObjects[id];
        }
        assert(0, "GameObject " ~ id.to!string ~ " does not exist");
    }

    GameplayScene mGameplayScene;
    IComponent[ComponentType] mComponents;
    IScript mScript;
    bool mIsAlive;
    string mName;
    GameObjectType mType;

    this(GameplayScene s, string name, GameObjectType type)
    {
        mGameplayScene = s;

        // increment id and create mapping from id to GameObject
        sGameObjectCount += 1;
        mId = sGameObjectCount;
        sGameObjects[mId] = this;

        mIsAlive = true;
        mName = name;
        mType = type;
    }

    void handleInput(SDL_Event event)
    {

    }

    void update()
    {
        mScript.update();
        foreach (_, component; mComponents)
        {
            component.update();
        }
    }

    void render()
    {
        foreach (_, component; mComponents)
        {
            component.render();
        }
    }

    void assignScript(IScript script)
    {
        script.mOwner = mId;
        mScript = script;
    }

    void addComponent(ComponentType T)(IComponent component)
    {
        component.mOwner = mId;
        mComponents[T] = component;
    }

    IComponent getComponent(ComponentType T)()
    {
        if (T in mComponents)
        {
            return mComponents[T];
        }
        else
        {
            return null;
        }
    }

    size_t getId()
    {
        return mId;
    }

    GameplayScene getScene()
    {
        return mGameplayScene;
    }

    void setAliveState(bool isAlive)
    {
        mIsAlive = isAlive;
    }

    bool isAlive()
    {
        return mIsAlive;
    }

    string getName()
    {
        return mName;
    }

private:
    static size_t sGameObjectCount = 0;
    size_t mId;
}
