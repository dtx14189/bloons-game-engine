module editor.waveeditor;

import bindbc.sdl;

import std.conv;
import std.file : write;
import std.json;
import std.stdio : writeln;
import std.math;

import editor.editor;
import scenes.scene;
import scenes.leveleditorscene;
import utility.path;
import utility.gui;
import utility.resourcemanager;
import utility.textrenderer;
import utility.tilemap;
import utility.vec2;

// Multiple segments compose a wave
// Segments are a balloon color & number of balloons
struct Segment
{
    int mColor = 0;
    int mCount = 0;

    this(int color, int count)
    {
        mColor = color;
        mCount = count;
    }

    void render(SDL_Renderer* renderer, TileSet balloonsTileSet, float x, float y)
    {
        // render color
        float balloonSize = 60;
        balloonsTileSet.renderTile(renderer, mColor, x - balloonSize / 2, y - 20, balloonSize);

        float scale = 4.0;

        // render tens digit of count
        int tensDigit = mCount / 10;
        float tensTextX = x - scale - getTextWidth("0", scale);
        float tensTextY = y + 100;
        TextRenderer.renderText(renderer, tensDigit.to!string, tensTextX, tensTextY, scale);

        // render unit digit of count
        int unitDigit = mCount % 10;
        float unitTextX = x + scale;
        float unitTextY = y + 100;
        TextRenderer.renderText(renderer, unitDigit.to!string, unitTextX, unitTextY, scale);
    }

    int[] convertToArray()
    {
        return [mColor, mCount];
    }
}

class WaveEditor : Editor
{
    const int mSegmentLimit = 20;

    bool mReturnToTileSelectorEditor;

    Path mPath; // path the balloons take for the wave

    Segment[int] mSegments;
    int mSelectedSegment;
    int mWaveNo;

    this(Scene scene, SDL_Renderer* renderer, int waveNo)
    {
        super(scene, renderer);
        mReturnToTileSelectorEditor = false;

        mPath = new Path();

        mSelectedSegment = -1;
        mWaveNo = waveNo;

        createButtons();
    }

    void createButtons()
    {
        createExitButton();
        createAddSegmentButton();
        createModifyColorButtons();
        createModifyCountButtons();
        createHelpButton();
    }

    // back arrow button (to go back to tile selector)
    void createExitButton()
    {
        mButtons ~= Button(ButtonType.EXIT, mRect.x + 10, mRect.y + 10, 18, 18, "<-");
    }

    void createAddSegmentButton()
    {
        float addSegmentX = mRect.x + mRect.w / 2 + getTextWidth("SEGMENTS", 1.0) / 2 + 5;
        mButtons ~= Button(ButtonType.ADD, addSegmentX, mRect.y + 26, 18, 18, "+");
    }

    void createModifyColorButtons()
    {
        float size = 20;
        float margin = 10;
        float balloonWidth = 60;
        float balloonHeight = 60;

        float leftX = mRect.x + mRect.w / 2 - balloonWidth / 2 - margin - size;
        float rightX = mRect.x + mRect.w / 2 + balloonWidth / 2 + margin;
        float y = mRect.y + mRect.h / 2 + 10 + balloonHeight / 2 - size / 2;
        mButtons ~= Button(ButtonType.DECREMENT, leftX, y, size, size, "<", -1);
        mButtons ~= Button(ButtonType.INCREMENT, rightX, y, size, size, ">", -1);
    }

    void createModifyCountButtons()
    {
        float scale = 4.0;
        float size = 20;
        float margin = 10;

        float leftX = mRect.x + mRect.w / 2 - (scale + getTextWidth("0", scale) / 2) - size / 2;
        float rightX = mRect.x + mRect.w / 2 + (scale + getTextWidth("0", scale) / 2) - size / 2;
        float upperY = mRect.y + mRect.h / 2 + 100;
        float lowerY = mRect.y + mRect.h / 2 + size + getTextHeight("0", scale) + 2 * margin + 100;
        mButtons ~= Button(ButtonType.INCREMENT, leftX, upperY, size, size, "^", 1);
        mButtons ~= Button(ButtonType.INCREMENT, rightX, upperY, size, size, "^", 0);
        mButtons ~= Button(ButtonType.DECREMENT, leftX, lowerY, size, size, "v", 1);
        mButtons ~= Button(ButtonType.DECREMENT, rightX, lowerY, size, size, "v", 0);
    }

    void createHelpButton()
    {
        float w = 50;
        float h = 20;
        float x = mRect.x + mRect.w / 2 - w / 2;
        float y = mRect.y + mRect.h - h - 5;
        mButtons ~= Button(ButtonType.HELP, x, y, w, h, "HELP");
    }

    override void handleInput(SDL_Event event)
    {
        switch (event.type)
        {
        case SDL_EVENT_KEY_DOWN:
            if (event.key.key == SDLK_ESCAPE)
            {
                (cast(LevelEditorScene) mScene).mReturnToMenu = true;
                clearPath();
            }
            else if (event.key.key == SDLK_BACKSPACE)
            { // backspace to delete the last point
                mPath.removeWaypoint();
            }
            break;
        case SDL_EVENT_MOUSE_MOTION:
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;

            foreach (ref button; mButtons)
            {
                button.mIsHovered = button.contains(mouseX, mouseY);
                if (button.mType == ButtonType.SEGMENT)
                {
                    button.mIsHovered |= (button.mNum == mSelectedSegment);
                }
            }
            break;
        case SDL_EVENT_MOUSE_BUTTON_DOWN:
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                float mouseX = event.button.x;
                float mouseY = event.button.y;
                handleMouseClick(mouseX, mouseY);
            }
            break;
        default:
            break;
        }
    }

    override void update()
    {

    }

    override void render()
    {
        // Create a grey background
        SDL_SetRenderDrawColor(mRenderer, 80, 80, 80, SDL_ALPHA_OPAQUE);
        SDL_RenderFillRect(mRenderer, &mRect);

        // Render path
        mPath.render(mRenderer);

        // Draw buttons
        outer: foreach (ref button; mButtons)
        {
            if (mSelectedSegment == -1)
            {
                switch (button.mType)
                {
                case ButtonType.INCREMENT:
                case ButtonType.DECREMENT:
                    continue outer;
                default:
                }
            }
            button.render(mRenderer, 1.0);
        }

        // Draw text "Wave" centered
        string waveText = "WAVE "~(mWaveNo.to!string);
        float waveTextX = mRect.x + mRect.w / 2 - getTextWidth(waveText, 1.0) / 2;
        float waveTextY = mRect.y + 10;
        TextRenderer.renderText(mRenderer, waveText, waveTextX, waveTextY);

        // Draw text "Segments centered"
        float textX = mRect.x + mRect.w / 2 - getTextWidth("SEGMENTS", 1.0) / 2;
        float textY = mRect.y + 30;
        TextRenderer.renderText(mRenderer, "SEGMENTS", textX, textY);

        // Draw current segment editor
        if (mSelectedSegment != -1)
        {
            float centerX = mRect.x + mRect.w / 2;
            float centerY = mRect.y + mRect.h / 2;
            mSegments[mSelectedSegment].render(mRenderer,
                    mScene.mApp.getTileSet("balloons"), centerX, centerY + 30);
        }
    }

    void addSegment()
    {
        int numSegments = cast(int) mSegments.length;
        if (numSegments >= mSegmentLimit)
        {
            return;
        }
        numSegments += 1;
        mSegments[numSegments] = Segment();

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

        mButtons ~= Button(ButtonType.SEGMENT, x, y, size, size,
                numSegments.to!string, numSegments);
        writeln("Succesfull added button for segment ", numSegments);
    }

    bool shouldReturnToTileSelectorEditor()
    {
        return mReturnToTileSelectorEditor;
    }

    void reset()
    {
        mReturnToTileSelectorEditor = false;
    }

    void clearPath()
    {
        mPath = new Path();
    }

    Path getPath()
    {
        return mPath;
    }

    string save(string filepath)
    { // filepath is ./assets/jsons/map/wave
        // Add start and end to path if nonempty
        Path pathCopy = new Path();
        if (!mPath.isEmpty())
        {
            Vec2f start = mPath.getStartLoc();
            Vec2f end = mPath.getEndLoc();
            pathCopy.addPoint(start.x - 40, start.y);
            for (size_t i = 0; i < mPath.numPoints(); ++i)
            {
                Vec2f pt = mPath.getPointLoc(i);
                pathCopy.addPoint(pt.x, pt.y);
            }
            pathCopy.addPoint(end.x + 40, end.y);
        }

        string pathFilepath = filepath ~ "/path.json";
        pathCopy.save(pathFilepath);

        string waveFilepath = filepath ~ "/wave.json";
        JSONValue j;
        j["path"] = JSONValue(pathFilepath);

        int[][] segments;
        for (int segmentNo = 1; segmentNo <= mSegments.length; ++segmentNo)
        {
            segments ~= mSegments[segmentNo].convertToArray();
        }
        j["segments"] = JSONValue(segments);

        write(waveFilepath, j.toString);
        return waveFilepath;
    }

protected:
    override void clickButton(ref Button button)
    {
        switch (button.mType)
        {
        case ButtonType.HELP:
            createHelpPopup();
            break;
        case ButtonType.EXIT:
            if (isComplete())
            { // path for wave is finished and valid
                mReturnToTileSelectorEditor = true;
            }
            else
            {
                createInvalidPathPopup();
            }
            break;
        case ButtonType.DECREMENT:
            if (mSelectedSegment != -1)
            {
                incrementDecrement(button, -1);
            }
            break;
        case ButtonType.INCREMENT:
            if (mSelectedSegment != -1)
            {
                incrementDecrement(button, 1);
            }
            break;
        case ButtonType.SEGMENT:
            mSelectedSegment = button.mNum;
            break;
        case ButtonType.ADD:
            addSegment();
            break;
        default:
            break;
        }
    }

private:
    // checks if path is complete
    bool isComplete()
    {
        if (mPath.isEmpty())
        {
            return true;
        }

        Vec2f endLoc = mPath.getEndLoc();
        Tilemap tilemap = (cast(LevelEditorScene) mScene).mCurrentCanvas.getTilemap();
        SDL_Point endRowCol = tilemap.coordsToIndices(endLoc.x, endLoc.y);
        return tilemap.isValidEndPos(endRowCol.x, endRowCol.y);
    }

    void incrementDecrement(ref Button button, int factor)
    {
        if (button.mNum == -1)
        { // balloon cycling
            TileSet balloonsTileSet = mScene.mApp.getTileSet("balloons");
            int numColors = balloonsTileSet.getNumTiles();
            int color = mSegments[mSelectedSegment].mColor;
            color = cast(int)((color + factor + numColors) % numColors);
            mSegments[mSelectedSegment].mColor = color;
        }
        else
        {
            int delta = factor * pow(10, button.mNum);
            int count = mSegments[mSelectedSegment].mCount;
            if (count + delta >= 0 && count + delta < 100)
            {
                mSegments[mSelectedSegment].mCount += delta;
            }
        }
    }

    void createHelpPopup()
    {
        string[] lines;
        lines ~= "A WAVE IS COMPOSED OF MULTIPLE";
        lines ~= "CONSECUTIVE SEGMENTS";
        lines ~= "";
        lines ~= "EACH WAVE HAS A PATH";
        lines ~= "CLICK ON TILEMAP TO BUILD PATH";
        lines ~= "BACKSPACE TO REMOVE LAST POINT";
        lines ~= "GREEN = START";
        lines ~= "RED = END";
        mScene.mApp.createPopup(lines);
    }

    void createInvalidPathPopup()
    {
        string[] lines;
        lines ~= "--ERROR--";
        lines ~= "INVALID PATH";
        lines ~= "";
        lines ~= "PATH MUST START ON LEFT AND END ON RIGHT";
        mScene.mApp.createPopup(lines);
    }
}
