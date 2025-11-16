module component;

import bindbc.sdl;

import utility.resourcemanager;
import utility.vec2;

import gameobject;

enum ComponentType {TRANSFORM, TEXTURE}

abstract class IComponent {
    size_t mOwner;    

    abstract void update();
    abstract void render();
}

// Tracks GameObject's (x,y) position, width, and height
// Note: this (x,y) position refers to the center of the sprite
class TransformComponent : IComponent {
    SDL_FRect mRect;
    Vec2f mPos;

    this(float x, float y, float w, float h) {
        setX(x); 
        setY(y);
        mRect.w = w;
        mRect.h = h;
        mRect = SDL_FRect(x, y, w, h);
    }

    override void update() { return; }
    override void render() { return; }

    Vec2f getPos() { return mPos; }
    float getX() { return mPos.x; }
    float getY() { return mPos.y; }

    void setPos(Vec2f newPos) {
        setX(newPos.x);
        setY(newPos.y);
    }

    void setX(float x) {
        mPos.x = x;
        mRect.x = mPos.x - (mRect.w / 2);
    }

    void setY(float y) {
        mPos.y = y;
        mRect.y = mPos.y - (mRect.h / 2);
    }

    SDL_FRect* getRect() {
        return &mRect;
    }
}

// Manages rendering GameObject sprite
class TextureComponent : IComponent {
    SDL_Renderer* mRenderer;
    string mBitmapFilepath;

    this(SDL_Renderer* renderer, string bitmapFilepath) {
        mRenderer = renderer;
        mBitmapFilepath = bitmapFilepath;
    }

    override void update() { return; }
    override void render() {
        GameObject go = GameObject.getGameObject(mOwner); // Retrieve the GameObject owner
        auto transform = cast(TransformComponent)(go.getComponent!(ComponentType.TRANSFORM)());
        SDL_Texture* texture = ResourceManager.getInstance().loadImageResource(mRenderer, mBitmapFilepath);
        SDL_RenderTexture(mRenderer, texture, null, transform.getRect());
    }
}
