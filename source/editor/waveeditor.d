module editor.waveeditor;

import bindbc.sdl;

import std.conv;
import std.file : write;
import std.json;
import std.stdio : writeln;
import std.math;

import editor.editor;
import scripts.balloons.balloon;
import utility.path;
import utility.gui;
import utility.resourcemanager;
import utility.textrenderer;
import utility.tilemap;
import utility.vec2;

// Multiple segments compose a wave
// Segments are a balloon color & number of balloons
struct Segment {
    int mCount = 0;
    string mColor = "blue";

    this(string color, int count) {
        mColor = color;
        mCount = count;
    }

    void render(SDL_Renderer* renderer, string[string] colorMap, float x, float y) {
        // render color
        float balloonWidth = 60;
        float balloonHeight = 60;
        SDL_FRect balloonRect = SDL_FRect(x - balloonWidth/2, y + 100, balloonWidth, balloonHeight); 
        SDL_Texture* balloonTexture = ResourceManager.getInstance().loadImageResource(renderer, colorMap[mColor]);
        SDL_RenderTexture(renderer, balloonTexture, null, &balloonRect);

        float scale = 4.0;

        // render tens digit of count
        int tensDigit = mCount / 10;
        float tensTextX = x - scale - getTextWidth("0", scale);
        float tensTextY = y;
        TextRenderer.renderText(renderer, tensDigit.to!string, tensTextX, tensTextY, scale);

        // render unit digit of count
        int unitDigit = mCount % 10;
        float unitTextX = x + scale;
        float unitTextY = y;
        TextRenderer.renderText(renderer, unitDigit.to!string, unitTextX, unitTextY, scale);
    }  

    string[] convertToArray() {
        return [mColor, mCount.to!string];
    }
}

class WaveEditor : Editor {
    Button[] mButtons;

    bool mReturnToTileSelectorEditor;

    Path mPath; // path the balloons take for the wave

    Tilemap* mTilemap; // reference to current tilemap on canvas

    string[string] mColorMap;
    string[] mColors; // list of colors (to provide some deterministic ordering)
    int mColorIdx;

    Segment[int] mSegments;
    int mSelectedSegment;

    this(SDL_Renderer* renderer) {
        super(renderer);
        mReturnToTileSelectorEditor = false;

        mPath = new Path();

        mSelectedSegment = -1;
        mColorMap["red"] = "./assets/images/red_balloon_20x20.bmp";
        mColorMap["blue"] = "./assets/images/blue_balloon_20x20.bmp";
        mColorMap["green"] = "./assets/images/green_balloon_20x20.bmp";
        mColors = ["blue", "green", "red"];
        mColorIdx = 0;

        createButtons();
    }

    void createButtons() {
        createExitButton();
        createAddSegmentButton();
        createModifyColorButtons();
        createModifyCountButtons();
    }

    // back arrow button (to go back to tile selector)
    void createExitButton() {
        mButtons ~= Button(ButtonType.EXIT, mRect.x + 10, mRect.y + 10, 20, 20, "<-");
    }

    void createAddSegmentButton() {
        float addSegmentX = mRect.x + mRect.w / 2 + getTextWidth("SEGMENTS", 1.0) / 2 + 5;
        mButtons ~= Button(ButtonType.ADD, addSegmentX, mRect.y + 26, 18, 18, "+");
    }

    void createModifyColorButtons() {
        float scale = 4.0;
        float size = 20;
        float margin = 10;
        float balloonWidth = 60;
        float balloonHeight = 60;

        float leftX = mRect.x + mRect.w/2 - balloonWidth/2 - margin - size;
        float rightX = mRect.x + mRect.w/2 + balloonWidth/2 + margin;
        float y = mRect.y + mRect.h/2 + 130 + balloonHeight/2 - size/2;
        mButtons ~= Button(ButtonType.DECREMENT, leftX, y, size, size, "<", -1);
        mButtons ~= Button(ButtonType.INCREMENT, rightX, y, size, size, ">", -1);
    }

    void createModifyCountButtons() {
        float scale = 4.0;
        float size = 20;
        float margin = 10;

        float leftX = mRect.x + mRect.w/2 - (scale + getTextWidth("0", scale)/2) - size/2;
        float rightX = mRect.x + mRect.w/2 + (scale + getTextWidth("0", scale)/2) - size/2;
        float upperY = mRect.y + mRect.h/2;
        float lowerY = mRect.y + mRect.h/2 + size + getTextHeight("0", scale) + 2 * margin;
        mButtons ~= Button(ButtonType.INCREMENT, leftX, upperY, size, size, "^", 1);
        mButtons ~= Button(ButtonType.INCREMENT, rightX, upperY, size, size, "^", 0);
        mButtons ~= Button(ButtonType.DECREMENT, leftX, lowerY, size, size, "v", 1);
        mButtons ~= Button(ButtonType.DECREMENT, rightX, lowerY, size, size, "v", 0);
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
                        if (isComplete()) { // path for wave is finished and valid
                            switch (button.mType) {
                                case ButtonType.EXIT:
                                    mReturnToTileSelectorEditor = true;
                                    break;
                                default:
                            }
                        }
                        if (mSelectedSegment != -1) { // a segment is selected
                            switch (button.mType) {
                                case ButtonType.INCREMENT:
                                    if (button.mNum == -1) { // balloon cycling
                                        mColorIdx = cast(int) ((mColorIdx + 1) % (mColors.length));
                                        mSegments[mSelectedSegment].mColor = mColors[mColorIdx];
                                    } else {
                                        int delta = pow(10, button.mNum);
                                        if (mSegments[mSelectedSegment].mCount + delta < 100) { 
                                            mSegments[mSelectedSegment].mCount += delta;
                                        }
                                    }
                                    break;
                                case ButtonType.DECREMENT:
                                    if (button.mNum == -1) { // balloon cycling
                                        mColorIdx = cast(int) ((mColorIdx - 1 + mColors.length) % (mColors.length));
                                        mSegments[mSelectedSegment].mColor = mColors[mColorIdx];
                                    } else {
                                        int delta = -pow(10, button.mNum);
                                        if (mSegments[mSelectedSegment].mCount + delta >= 0) { 
                                            mSegments[mSelectedSegment].mCount += delta;
                                        }
                                    }
                                    break;
                                default:
                                    break;
                            }
                        }
                        switch (button.mType) {
                            case ButtonType.SEGMENT:
                                mSelectedSegment = button.mNum;
                                break;
                            case ButtonType.ADD:
                                mSegments[cast(int)mSegments.length + 1] = Segment();
                                addSegmentButton();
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
        outer: foreach (ref button; mButtons) {
            if (mSelectedSegment == -1) {
                switch (button.mType) {
                    case ButtonType.INCREMENT:
                    case ButtonType.DECREMENT:
                        continue outer;
                    default:
                }
            }
            button.render(mRenderer, 1.0);
        }

        // Draw text "Segments centered"
        float textX = mRect.x + mRect.w / 2 - getTextWidth("SEGMENTS", 1.0) / 2;
        float textY = mRect.y + 30;
        TextRenderer.renderText(mRenderer, "SEGMENTS", textX, textY);
       
        // Draw current segment editor
        if (mSelectedSegment != -1) {
            float centerX = mRect.x + mRect.w / 2;
            float centerY = mRect.y + mRect.h / 2;
            mSegments[mSelectedSegment].render(mRenderer, mColorMap, centerX, centerY+30);
        }
    }

    void addSegmentButton() {
        int numSegments = cast(int) mSegments.length;
        writeln("Adding button for segment ", numSegments);
        float margin = 20;
        float startX = mRect.x + margin;
        float startY = mRect.y + 48;
        float size = 25;
        int numCols = 4; // number of buttons in one row
        float spacing = (mRect.w - 2 * margin - numCols * size) / (numCols - 1);

        int row = (numSegments - 1) / numCols;
        int col = (numSegments - 1) % numCols;
        float x = startX + col * (size + spacing);
        float y = startY + row * (size + spacing);

        mButtons ~= Button(ButtonType.SEGMENT, x, y, size, size, numSegments.to!string, numSegments);
        writeln("Succesfull added button for segment ", numSegments);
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

        string[][] segments;
        for (int segmentNo = 1; segmentNo <= mSegments.length; ++segmentNo) {
            segments ~= mSegments[segmentNo].convertToArray();
        }
        j["segments"] = JSONValue(segments);
        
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
