module utility.resourcemanager;

import bindbc.sdl;
import std.string;
import std.stdio;

// Map Uint8/Uint32 to standard D types
alias Uint8 = ubyte;
alias Uint32 = uint;

struct Sound {
    Uint8* buffer;
    Uint32 length;
    SDL_AudioSpec spec;
}

// usage looks like: ResourceManager.getInstance().someMethod
struct ResourceManager
{
    static ResourceManager* getInstance()
    {
        if (mInstance is null)
        {
            mInstance = new ResourceManager();
        }
        return mInstance;
    }

    // --- AUDIO SYSTEM START ---
    SDL_AudioStream* mStream; // SDL3 uses Audio Streams
    bool mAudioInitialized = false;

    void initAudio()
    {
        if (mAudioInitialized) return;

        // Open default playback device as a stream
        // SDL3: SDL_OpenAudioDeviceStream(devID, spec, callback, userdata)
        // We pass NULL for spec to accept device default.
        // We pass NULL for callback to use push model.
        mStream = SDL_OpenAudioDeviceStream(SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK, null, null, null);

        if (mStream is null)
        {
            writeln("Failed to open audio stream: ", fromStringz(SDL_GetError()));
        }
        else
        {
            writeln("Audio initialized successfully.");
            // SDL3 devices start paused. We must resume the device associated with this stream.
            SDL_ResumeAudioDevice(SDL_GetAudioStreamDevice(mStream));
            mAudioInitialized = true;
        }
    }

    void playSound(string filename)
    {
        if (!mAudioInitialized || mStream is null) return;

        // Load the sound if not already loaded
        if (!(filename in mSoundResourceMap))
        {
            loadSoundResource(filename);
        }

        if (filename in mSoundResourceMap)
        {
            Sound* snd = mSoundResourceMap[filename];
            
            // Set the stream's input format to match the WAV file's format.
            // SDL3 will automatically convert this to the device's output format.
            // Argument 3 (output_spec) is null because we don't want to change the output format.
            SDL_SetAudioStreamFormat(mStream, &snd.spec, null);

            // Push the audio data into the stream
            SDL_PutAudioStreamData(mStream, snd.buffer, snd.length);
        }
    }

    void loadSoundResource(string filename)
    {
        if (filename in mSoundResourceMap) return;

        Sound* newSound = new Sound();
        
        // SDL3: SDL_LoadWAV returns bool (true on success, false on failure)
        // It takes: (path, spec, buffer_ptr, length_ptr)
        if (!SDL_LoadWAV(filename.toStringz, &newSound.spec, &newSound.buffer, &newSound.length))
        {
            writeln("Failed to load WAV: ", filename, " Error: ", fromStringz(SDL_GetError()));
            return;
        }

        mSoundResourceMap[filename] = newSound;
    }
    // --- AUDIO SYSTEM END ---

    static SDL_Texture* loadImageResource(SDL_Renderer* renderer, string filename)
    {
        if (!(filename in mImageResourceMap))
        {
            SDL_Surface* surface = SDL_LoadBMP(filename.toStringz);
            if (surface is null) {
                 writeln("Failed to load image: ", filename);
                 return null;
            }
            SDL_Texture* texture = createTexture(renderer, surface);
            mImageResourceMap[filename] = texture;
        }
        return mImageResourceMap[filename];
    }

private:
    static ResourceManager* mInstance;
    static SDL_Texture*[string] mImageResourceMap;
    static Sound*[string] mSoundResourceMap; 

    static SDL_Texture* createTexture(SDL_Renderer* renderer, SDL_Surface* surface)
    {
        auto colorKey = SDL_MapSurfaceRGB(surface, 255, 0, 255);
        SDL_SetSurfaceColorKey(surface, true, colorKey);
        SDL_Texture* texture = SDL_CreateTextureFromSurface(renderer, surface);
        SDL_DestroySurface(surface);
        SDL_SetTextureScaleMode(texture, SDL_SCALEMODE_NEAREST);
        return texture;
    }
}