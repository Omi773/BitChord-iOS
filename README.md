<img src=".github/assets/icon.png" width="120" alt="BitChord app icon">

# BitChord for iOS

BitChord is an iOS music player for iPhone and iPad. It lets you browse and play music, manage your library, download tracks for offline listening, view lyrics, and customize playback.

## Requirements

- iPhone or iPad running iOS 17 or later.
- AltStore, SideStore, or another compatible sideloading tool.

## Install

1. Install a compatible sideloading tool.
2. Add this source:

   ```
   https://bitchord.hero154.com/source.json
   ```

3. Install BitChord.

## Features

- Browse and play music.
- Search for artists, albums, and playlists.
- Download tracks for offline playback.
- Import audio files from the Files app.
- View synced lyrics.
- Customize playback quality and audio settings.
- Use an equalizer, crossfade, and sleep timer.
- Sync listening activity with supported services.
- Use Home Screen widgets and system playback controls.

Some features depend on third-party services and may change or stop working.

## Build from source

You need a Mac with Xcode 27.

```sh
git clone https://github.com/Omi773/BitChord-iOS.git
cd BitChord-iOS
open BitChord.xcworkspace
```

Open the `BitChord` scheme in Xcode. Select your development team and configure your own bundle identifiers and app group before running the app on a device.

To run the tests:

```sh
scripts/kit-test.sh
scripts/app-build.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for development and testing guidance.

## Project maintainer

[@Omi773](https://github.com/Omi773)

## Legal

BitChord is an independent third-party app. It is not affiliated with or endorsed by YouTube, Google, or Apple. You are responsible for how you use the app and for complying with applicable laws and third-party service terms.

The project is distributed under the GNU General Public License v3.0. See [LICENSE](LICENSE) and the repository's third-party license notices for the applicable license terms.