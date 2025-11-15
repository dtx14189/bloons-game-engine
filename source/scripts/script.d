module scripts.script;

abstract class IScript {
    size_t mOwner;

    void update();
}
