import SwiftUI

struct ReleaseNotesView: View {
    let version: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Version \(version)", systemImage: "sparkles")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppTheme.accentRed)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(AppTheme.accentRed.opacity(0.12), in: Capsule())

                        Text("Welcome to BitChord")
                            .font(.largeTitle)
                            .bold()

                        Text("Your music, your way.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 12)

                    ReleaseNotesSection(
                        title: "What’s new in 1.0.3",
                        symbol: "sparkles",
                        items: [
                            "More precise seek and volume controls, with easier-to-grab sliders.",
                            "A clearer Now Playing actions menu that stays tied to the displayed song and adapts to iPhone and iPad.",
                            "Refreshed collections, downloads, lyrics, settings, account and social screens.",
                            "Smoother playback-quality swaps and a more consistent glass interface.",
                            "A more reliable sideloading build with the ONNX Runtime packaging fixed."
                        ]
                    )

                    ReleaseNotesSection(
                        title: "Find and play",
                        symbol: "magnifyingglass",
                        items: [
                            "Search and explore YouTube Music, including Home, moods, genres, artists, albums and playlists.",
                            "Sign in to your library, likes and history, with multiple Google accounts and profile switching.",
                            "Choose separate Wi-Fi and mobile streaming quality, with optional Atmos and add-on audio sources."
                        ]
                    )

                    ReleaseNotesSection(
                        title: "Make every mix yours",
                        symbol: "waveform",
                        items: [
                            "Build queues with shuffle and autoplay, then set a sleep timer or crossfade tracks for up to 12 seconds.",
                            "Automix plans transitions using each track’s beat grid and vocal activity.",
                            "Shape playback with an equalizer, loudness normalization, skip silence and stereo widening; inspect codec and bitrate in Stats for nerds.",
                            "Keep a configurable on-device song cache for faster playback."
                        ]
                    )

                    ReleaseNotesSection(
                        title: "Lyrics and artwork",
                        symbol: "quote.bubble",
                        items: [
                            "Follow synced line- and word-level lyrics from a choice of providers, adjust timing and translate lyrics.",
                            "Keep lyrics per track and share selected lines as an image card.",
                            "Enjoy animated cover art and artwork-matched player colours and backgrounds."
                        ]
                    )

                    ReleaseNotesSection(
                        title: "Your library, online and off",
                        symbol: "externaldrive",
                        items: [
                            "Download music for offline listening, import audio from Files, or play from SMB and WebDAV shares.",
                            "Export and restore your settings and listening history."
                        ]
                    )

                    ReleaseNotesSection(
                        title: "Listen together, your way",
                        symbol: "person.2.wave.2",
                        items: [
                            "Host listening parties and invite friends with a code, link or QR code.",
                            "Explore Replay listening statistics and shareable posters; optionally scrobble to Last.fm or ListenBrainz.",
                            "Connect Discord Rich Presence to share the track, artist, progress and audio quality."
                        ]
                    )

                    ReleaseNotesSection(
                        title: "Made for iPhone and iPad",
                        symbol: "iphone.gen3",
                        items: [
                            "Use lock-screen and Control Center playback, three Home Screen widgets, a link-sharing extension and playback App Intents.",
                            "Choose from five app icons, enjoy 16 languages, and use landscape layouts on iPhone and iPad.",
                            "A CarPlay interface is included, but Apple’s CarPlay audio entitlement is not included with this build."
                        ]
                    )

                    Button("Start listening", systemImage: "play.fill", action: dismissNotes)
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.accentRed)
                        .controlSize(.large)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(20)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Welcome")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close release notes", systemImage: "xmark", action: dismissNotes)
                        .labelStyle(.iconOnly)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private func dismissNotes() {
        dismiss()
    }
}
