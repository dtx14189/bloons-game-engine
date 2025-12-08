module scenes.mainmenuscene;

import bindbc.sdl;

import std.conv;
import std.stdio;
import std.algorithm;
import std.json;

import scenes.scene;
import utility.gui;
import utility.resourcemanager;
import utility.textrenderer;
import gameapplication;

class MainMenuScene : Scene
{
    Button[] mButtons;
    bool mStartGame;
    bool mQuit;
    bool mGoToLevelEditor;
    int mSelectedMap;
    string mBackgroundImagePath; // Path to background image

    this(GameApplication* app, SDL_Renderer* renderer, string filepath)
    { // filepath is "./assets/jsons/mainMenuScene.json"
        super(app, renderer);
        mStartGame = false;
        mQuit = false;
        mGoToLevelEditor = false;
        mSelectedMap = -1;

        auto myFile = File(filepath, "r");
        auto jsonFileContents = myFile.byLine.joiner("\n");
        auto j = parseJSON(jsonFileContents);
        mBackgroundImagePath = j["background"].str; // Set your background image path here

        // Create menu buttons
        float centerX = 320;
        float startY = 120;
        float buttonWidth = 200;
        float buttonHeight = 40;
        float spacing = 50;

        // Title area is at top, buttons start at 120
        for (int i = 1; i <= 4; ++i)
        {
            mButtons ~= Button(ButtonType.MAP, centerX - buttonWidth / 2,
                    startY + spacing * (i - 1), buttonWidth, buttonHeight,
                    "MAP " ~ i.to!string, i);
        }
        mButtons ~= Button(ButtonType.LEVEL_EDITOR, centerX - buttonWidth / 2,
                startY + spacing * 4 + 20, buttonWidth, buttonHeight, "MAP EDITOR");
        mButtons ~= Button(ButtonType.EXIT, centerX - buttonWidth / 2,
                startY + spacing * 5 + 20, buttonWidth, buttonHeight, "QUIT");
    }

    override void handleInput(SDL_Event event)
    {
        if (event.type == SDL_EVENT_MOUSE_MOTION)
        {
            float mouseX = event.motion.x;
            float mouseY = event.motion.y;

            foreach (ref button; mButtons)
            {
                button.mIsHovered = button.contains(mouseX, mouseY);
            }
        }
        else if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN)
        {
            if (event.button.button == SDL_BUTTON_LEFT)
            {
                float mouseX = event.button.x;
                float mouseY = event.button.y;

                foreach (button; mButtons)
                {
                    if (button.contains(mouseX, mouseY))
                    {
                        switch (button.mType)
                        {
                        case ButtonType.MAP:
                            writeln("Map ", button.mNum, " selected!");
                            mSelectedMap = button.mNum;
                            mStartGame = true;
                            break;
                        case ButtonType.LEVEL_EDITOR:
                            writeln("Level Editor seleceted!");
                            mGoToLevelEditor = true;
                            break;
                        case ButtonType.EXIT:
                            writeln("Quit selected!");
                            mQuit = true;
                            break;
                        default:
                        }
                    }
                }
            }
        }
    }

    override void update()
    {
        // Nothing to update in main menu for now
    }

    override void render()
    {
        // Draw background image if available
        SDL_Texture* bgTexture = ResourceManager.getInstance()
            .loadImageResource(mRenderer, mBackgroundImagePath);
        if (bgTexture !is null)
        {
            // Render background to fill entire screen (640x480)
            SDL_FRect bgRect = SDL_FRect(0, 0, 640, 480);
            SDL_RenderTexture(mRenderer, bgTexture, null, &bgRect);
        }
        else
        {
            // Fallback: draw a solid background color if image fails to load
            SDL_SetRenderDrawColor(mRenderer, 20, 20, 40, SDL_ALPHA_OPAQUE); // Dark blue
            SDL_RenderClear(mRenderer);
        }

        // Draw title background
        SDL_SetRenderDrawColor(mRenderer, 255, 215, 0, SDL_ALPHA_OPAQUE); // Gold
        SDL_FRect titleRect = SDL_FRect(220, 40, 200, 60);
        SDL_RenderFillRect(mRenderer, &titleRect);

        // Draw title border
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        SDL_RenderRect(mRenderer, &titleRect);

        // Draw title text - "BLOONS" centered
        SDL_SetRenderDrawColor(mRenderer, 0, 0, 0, SDL_ALPHA_OPAQUE); // Black text
        TextRenderer.renderText(mRenderer, "BLOONS", 275, 60, 1.5);

        // Draw buttons
        foreach (ref button; mButtons)
        {
            button.render(mRenderer, 1.0);
        }

        // Draw instruction at bottom
        SDL_SetRenderDrawColor(mRenderer, 255, 255, 255, SDL_ALPHA_OPAQUE);
        TextRenderer.renderText(mRenderer, "CLICK TO SELECT", 260, 455, 1.0);
    }

    bool shouldStartGame()
    {
        return mStartGame;
    }

    bool shouldQuit()
    {
        return mQuit;
    }

    bool shouldGoToLevelEditor()
    {
        return mGoToLevelEditor;
    }

    int getSelectedMap()
    {
        return mSelectedMap;
    }

    void reset()
    {
        mStartGame = false;
        mGoToLevelEditor = false;
    }
}
