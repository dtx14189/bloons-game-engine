module editor.waveeditor;

import bindbc.sdl;

import std.conv;
import std.file : write;
import std.json;

import editor.editor;
import scripts.balloon;
import utility.path;
import utility.gui;
import utility.textrenderer;
import utility.tilemap;
import utility.vec2;

class WaveEditor : Editor {
    Button[] mButtons;

    bool mReturnToTileSelectorEditor;

    Path mPath; // path the balloons take for the wave

    Tilemap* mTilemap; // reference to current tilemap on canvas

    this(SDL_Renderer* renderer) {
        super(renderer);
        mReturnToTileSelectorEditor = false;

        // back arrow button (to go back to tile selector)
        mButtons ~= Button(ButtonType.EXIT, mRect.x + 10, mRect.y + 10, 20, 20, "<-");

        mPath = new Path();
    }

    override void handleInput(SDL_Event event) {
        if (event.type == SDL_EVENT_KEY_DOWN) { 
            if (event.key.key == SDLK_BACKSPACE) { // backspace to delete the last point
                mPath.removeWaypoint();
            }
        } else if (event.type == SDL_EVENT_MOUSE_MOTION) {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;

            foreach (ref button ; mButtons) {
                button.mIsHovered = button.contains(mouseX, mouseY);
            }
        } else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            if (event.button.button == SDL_BUTTON_LEFT) {
                float mouseX = event.button.x;
                float mouseY = event.button.y;

                foreach (ref button ; mButtons) {
                    if (button.contains(mouseX, mouseY)) { // button clicked
                        switch (button.mType) {
                            case ButtonType.EXIT:
                                if (isComplete()) {
                                    mReturnToTileSelectorEditor = true;
                                }
                                break;
                            default:
                        }
                    }
                }
            }
        }
    }

    override void update() {

    }
    
    override void render() {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 80, 80, 80, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // Render path
        mPath.render(mRenderer);

        // Draw buttons
        foreach (ref button; mButtons) {
            button.render(mRenderer, 1.0);
        }
    }

    bool shouldReturnToTileSelectorEditor() {
        return mReturnToTileSelectorEditor;
    }

    void reset() {
        mReturnToTileSelectorEditor = false;
    }

    Path getPath() { return mPath; }

    void setTilemap(Tilemap* tilemap) { mTilemap = tilemap; } 

    string save(string filepath) { // filepath is ./assets/jsons/map/wave
        string pathFilepath = filepath~"/path.json";
        mPath.save(pathFilepath);

        string waveFilepath = filepath~"/wave.json";
        JSONValue j;
        j["path"] = JSONValue(pathFilepath);
        write(waveFilepath, j.toString);
        return waveFilepath;
    }

    private:
    // checks if path is complete
    bool isComplete() {
        if (mPath.isEmpty()) {
            return true;
        }

        Vec2f endLoc = mPath.getEndLoc();
        SDL_Point endRowCol = mTilemap.coordsToIndices(endLoc.x, endLoc.y);
        return mTilemap.isValidEndPos(endRowCol.x, endRowCol.y);
    }
}
