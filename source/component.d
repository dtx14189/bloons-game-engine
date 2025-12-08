module component;

import bindbc.sdl;

import utility.resourcemanager;
import utility.vec2;

import gameobject;

enum ComponentType
{
    TRANSFORM,
    TEXTURE
}

abstract class IComponent
{
    size_t mOwner;

    abstract void update();
    abstract void render();
}

// Tracks GameObject's (x,y) position, width, and height
// Note: this (x,y) position refers to the center of the sprite
class TransformComponent : IComponent
{
    SDL_FRect mRect;
    Vec2f mPos;

    this(float x, float y, float w, float h)
    {
        mRect.w = w;
        mRect.h = h;
        setX(x);
        setY(y);
    }

    override void update()
    {
        return;
    }

    override void render()
    {
        return;
    }

    Vec2f getPos()
    {
        return mPos;
    }

    float getX()
    {
        return mPos.x;
    }

    float getY()
    {
        return mPos.y;
    }

    void setPos(Vec2f newPos)
    {
        setX(newPos.x);
        setY(newPos.y);
    }

    void setX(float x)
    {
        mPos.x = x;
        mRect.x = mPos.x - (mRect.w / 2);
    }

    void setY(float y)
    {
        mPos.y = y;
        mRect.y = mPos.y - (mRect.h / 2);
    }

    SDL_FRect* getRect()
    {
        return &mRect;
    }
}

// Manages rendering GameObject sprite
class TextureComponent : IComponent
{
    SDL_Renderer* mRenderer;
    string mBitmapFilepath;
    SDL_FRect* mSelection;

    this(SDL_Renderer* renderer, string bitmapFilepath, SDL_FRect* selection = null)
    {
        mRenderer = renderer;
        mBitmapFilepath = bitmapFilepath;
        mSelection = selection;
    }

    override void update()
    {
        return;
    }

    override void render()
    {
        GameObject go = GameObject.getGameObject(mOwner); // Retrieve the GameObject owner
        auto transform = cast(TransformComponent)(go.getComponent!(ComponentType.TRANSFORM)());
        SDL_Texture* texture = ResourceManager.getInstance()
            .loadImageResource(mRenderer, mBitmapFilepath);
        SDL_RenderTexture(mRenderer, texture, mSelection, transform.getRect());
    }
}
