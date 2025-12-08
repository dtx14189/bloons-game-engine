module app;

import gameapplication;

// global just to grab the GameApplication window
// struct Globals {
//     GameApplication* mApp;
// }
// Globals g;

void main(string[] args)
{
    GameApplication app = GameApplication("Bloons", args);
    app.run();
    // g.mApp = &app;
    // g.mApp.run();
}
