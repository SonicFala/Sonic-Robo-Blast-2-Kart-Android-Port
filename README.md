# SRB2 Kart for Android

Android port of **SRB2Kart v1.6** (STJr/Kart-Public) built on the game's existing SDL2 backend:
software renderer, SDL_mixer audio, on-screen touch controls, targeting **Android 14** (API 34,
min API 24, arm64-v8a + x86_64). GPLv2, same as the game (`LICENSE-GPLv2.txt`).

> Status: written and statically checked, **not yet built or run on a device.** The first
> real build may need small fixes (see "Things to expect"). Please report build errors.

## Build

1. Install Android Studio (Koala or newer) with **NDK 27.0.12077973** and CMake 3.22.1
   (SDK Manager > SDK Tools). It will offer to install them on first sync.
2. `./setup.sh` — downloads SDL2 2.30.0 + SDL2_mixer 2.8.0 and SDL's Java glue.
   (Windows: run it from Git Bash.)
3. Open this folder in Android Studio and press Run, or `./gradlew assembleDebug`.
   APK: `app/build/outputs/apk/debug/app-debug.apk`.

## Game data

The APK contains no game data. Get the official SRB2Kart v1.6 release, then in the app tap
**Import game folder** (extracted folder) or **Import game .zip**. Needed: `srb2.srb`,
`gfx.kart`, `textures.kart`, `chars.kart`, `maps.kart` (+ `sounds.kart`, `music.kart`, etc.).
Files land in `Android/data/org.srb2kart.android/files/data` (addons go in its `addons/` folder);
config and saves in `.../files/home/.srb2kart`. No storage permission is used.

## Controls

Buttons send the game's default keyboard binds, so nothing needs rebinding.

* Racing: GAS, BRAKE, DRIFT, ITEM, LOOK (look back), II (pause menu).
  Steering: buttons, floating analog stick (touch the left side), or tilt. Settings in the
  menu screen (SET): size, opacity, auto-accelerate, vibration, tilt sensitivity/invert.
* Menus / voting / results: d-pad, OK, BACK. KEYS opens the system keyboard (names, chat, console, IP).
* Android Back = Escape. Bluetooth/USB gamepads work through SDL's joystick support.

## What changed in the game source (`patches/0001-kart-android-port.patch`)

* `d_main.c`: removed a hardcoded `/data/data/org.srb2/` home path that the NDK's `ANDROID` define would trigger.
* `sdl/i_video.c`: GLES2 render driver on Android.
* `sdl/i_system.c`: no Mumble/`shm_open` (not in bionic); **no `fork()` crash-reporter** (a forked child of an Android app has no ART/JNI and dies with SIGABRT); log output goes to logcat (tag `SRB2Kart`) and `files/home/srb2kart-log.txt`.
* `g_game.c`: analog steering input for the stick/tilt (`android_touch_turn`).
* `d_clisrv.c`, `mserv.c`: fixes so it compiles without libcurl.
* Added `touch_android.c` (JNI) and the Java app.

## Limits / things to expect

* Software renderer only (no OpenGL mode). Settings (SET in the menu screen) has render resolution (default 640x400), frame rate (default 60; 35 is steadiest on weak phones) and "Fill the screen" to remove the black borders (it stretches the picture). The native build is always compiled optimised, even for debug APKs.
* No libcurl: the in-game server browser and HTTP add-on downloads are off. Join by IP
  (`connect <ip>` in the console, or the menu's IP entry). Direct-IP netplay uses plain UDP.
* No tracker/MIDI/GME music; Ogg Vorbis, WAV, MP3 work. Some addons may be silent.
* Tilt steering signs were derived on paper: if it steers backwards, enable "Invert tilt".
* 32-bit ARM is not built.
* After backgrounding for long, the GLES context can be recreated; if the picture goes black, restart the app.

## Debugging

The game's log is written to `Android/data/org.srb2kart.android/files/home/srb2kart-log.txt` (copy it over USB), and to logcat under the tag `SRB2Kart`.
