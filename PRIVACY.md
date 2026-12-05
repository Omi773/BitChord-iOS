# Privacy Notice

This notice describes privacy-relevant behavior of BitChord for iOS as implemented in this project. The data involved depends on which features, accounts, providers, add-ons and servers you choose to use. It does not describe the separate privacy practices of third-party services or websites.

## Data stored on your device

The App stores settings, search history, downloaded or cached media, and cached lyrics on your device. Replay stores listening statistics locally, including monthly aggregates for up to 36 months. The App can create a user-requested export of settings and Replay data; saved service credentials are excluded from that backup. You choose where an export is saved or shared.

Credentials for connected services and configured network shares are stored in the iOS Keychain. This can include YouTube Music session cookies, Last.fm credentials, a ListenBrainz token, a Spotify cookie used for artwork, a PaxSenix key, a Discord token, and SMB or WebDAV passwords. These credentials are stored locally and are not synced through iCloud Keychain by the App. Use the App's sign-out or credential controls to remove them; do not assume uninstalling the App removes every Keychain item.

Diagnostic logs are stored locally when diagnostics are enabled. They can contain app messages and track identifiers, along with a device/build/time-zone header. The App applies basic scrubbing to secrets and query strings, but logs may still contain information you consider sensitive. You can review a log and choose whether to share it.

## Data sent to other services

Network requests occur when you use a feature that needs them. Depending on your configuration and actions, the App may send the following information directly to the relevant service:

- **YouTube Music and Google:** Requests needed to sign in, search, browse, retrieve content and use your library. When signed in, playback tracking may send the played track and watch-time/progress updates.
- **Lyrics providers:** A lyrics lookup can send identifiers and track details such as video ID, title, artist, duration, album or ISRC to the provider you have enabled. If you request lyric translation, the lyric text is sent to Google Translate.
- **Last.fm and ListenBrainz:** If you configure and enable scrobbling, track metadata and listening times are sent to the selected service. Replay's optional Last.fm artist-genre lookup sends the artist name.
- **Discord:** When Discord presence is connected and enabled, the App sends presence information such as the current track and artist, progress timestamps, artwork reference and, if enabled, audio quality.
- **Listen Together:** The configured party server receives membership and synchronization data. This can include an account/device identity, display name, avatar URL and party settings, along with playback and queue data. The default server is `https://bitchord-listen-together.onrender.com`; you can instead configure another server. The server operator's retention practices are not established by the client code and may differ by server.
- **SMB and WebDAV:** When you connect to a share, the App sends the necessary connection requests and credentials to the host you configured.
- **Add-ons and modules:** Depending on the extension and its configuration, search or track metadata may be provided to it, and it may make HTTP(S) requests to other hosts. Review the extension and trust its provider before use.

Online audio, lyrics and artwork features also contact their configured providers to resolve or retrieve the requested content. The specific requests and recipients depend on the provider and feature you use.

At the time this notice was prepared, the reviewed first-party app code did not identify a BitChord-operated advertising or analytics service. This is not a statement about the independent practices of third-party services, libraries, add-ons or server operators.

## Sharing and retention

The App's settings, search history, cached lyrics, diagnostic logs and Replay data are kept locally unless you choose to export or share them, or use a feature that sends information to a remote service. The project does not control the data a third-party service receives, how long it keeps it, or how it handles deletion. Refer to that service's privacy information or contact its operator for those questions. In particular, the client code does not establish the server-side retention or deletion practices of Listen Together servers.

You can use the App's controls to clear applicable local history, caches and credentials. You can also stop using optional integrations and revoke connected credentials with the relevant provider. Removing information from a third-party service must be handled with that service.

## Contact and changes

For questions about this notice or the App's data flows, contact the maintainer at [omishkdr@gmail.com](mailto:omishkdr@gmail.com), or use the [GitHub repository](https://github.com/Omi773/BitChord-iOS). This notice may be updated when app behavior changes; the current version is published in this repository.
