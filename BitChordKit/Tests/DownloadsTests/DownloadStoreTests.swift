import XCTest
import BitChordCore
import BitChordTestSupport
@testable import Downloads

/// Ports DownloadStoreTest: the decisions a download makes before a byte is fetched — what the file
/// is called, whether this device will keep one of it at all, and what goes into the record.
final class DownloadNamingTests: XCTestCase {
    func testOldDownloadMetadataRemainsReadableWithoutAnAddedDate() throws {
        let old = try JSONDecoder().decode(SavedTrackRecord.self, from: Data(#"{"videoId":"abc","title":"Song","artist":"Artist","path":"Tracks/song.m4a"}"#.utf8))
        XCTAssertNil(old.dateAddedSeconds)
        XCTAssertNil(old.albumName)
        XCTAssertEqual(old.origin, .download)
    }

    func testExistingDownloadsUseFileTimeWhenNoCreationTimeWasRecorded() {
        let dates = resolvedDownloadDates(persistedAddedSeconds: nil, fileModifiedMillis: 1_725_000_123_999)
        XCTAssertEqual(dates.added, 1_725_000_123)
        XCTAssertEqual(dates.modified, 1_725_000_123)
    }

    func testPersistedCreationTimeSurvivesLaterFileModifications() {
        let dates = resolvedDownloadDates(persistedAddedSeconds: 1_700_000_000, fileModifiedMillis: 1_725_000_123_999)
        XCTAssertEqual(dates.added, 1_700_000_000)
        XCTAssertEqual(dates.modified, 1_725_000_123)
    }

    func testFlacAndWavMapToTheTypesTheyAre() {
        XCTAssertEqual(DownloadStore.storable("flac")?.fileExtension, "flac")
        XCTAssertEqual(DownloadStore.storable("flac")?.mimeType, "audio/flac")
        // The x- prefix is on the MIME type and not on the extension.
        XCTAssertEqual(DownloadStore.storable("wav")?.fileExtension, "wav")
        XCTAssertEqual(DownloadStore.storable("wav")?.mimeType, "audio/x-wav")
    }

    func testAlacIsFiledAsTheMp4ItActuallyIs() {
        XCTAssertEqual(DownloadStore.storable("alac")?.fileExtension, "m4a")
        XCTAssertEqual(DownloadStore.storable("alac")?.mimeType, "audio/mp4")
        XCTAssertEqual(DownloadStore.storable("eac3-joc")?.fileExtension, "m4a")
    }

    func testCodecsAreMatchedHoweverASourceSpellsThem() {
        XCTAssertEqual(DownloadStore.storable("FLAC")?.fileExtension, "flac")
        XCTAssertEqual(DownloadStore.storable(" x-flac ")?.fileExtension, "flac")
    }

    /// Opus and WebM are nothing to file on iOS for a stronger reason than on Android: AVPlayer
    /// can't play them at all.
    func testAnUnknownOrAbsentCodecIsNothingToFile() {
        XCTAssertNil(DownloadStore.storable(nil))
        XCTAssertNil(DownloadStore.storable(""))
        XCTAssertNil(DownloadStore.storable("opus"))
        XCTAssertNil(DownloadStore.storable("webm"))
        XCTAssertNil(DownloadStore.storable("dsf"))
    }

    func testYoutubeDownloadsRetainTheirCodecAndResolvedBitrate() {
        XCTAssertEqual(youtubeDownloadBadge(extension: "webm", kbps: 160), "OPUS · 160 kbps")
        XCTAssertEqual(youtubeDownloadBadge(extension: "m4a", kbps: 128), "AAC · 128 kbps")
        XCTAssertNil(youtubeDownloadBadge(extension: "webm", kbps: 0))
    }

    func testPremiumSourceBadges() {
        XCTAssertEqual(StreamFormat(codec: "flac").downloadBadge, "FLAC")
        XCTAssertEqual(StreamFormat(codec: "eac3-joc").downloadBadge, "DOLBY")
        XCTAssertNil(StreamFormat(codec: "aac").downloadBadge)
    }

    func testTheNameIsArtistThenTitleAndCarriesTheExtensionAskedFor() {
        XCTAssertEqual(DownloadStore.fileName(for: song("abc123", title: "Kesariya", artist: "Arijit Singh"), extension: "flac"),
                       "Arijit Singh - Kesariya.flac")
    }

    func testCharactersAVolumeOrAShellWouldObjectToAreReplaced() {
        XCTAssertEqual(DownloadStore.fileName(for: song("abc123", title: "A/B: C?", artist: "D|E"), extension: "m4a"), "D E - A B C.m4a")
    }

    func testARowWithNothingToNameItFallsBackToTheVideoId() {
        XCTAssertEqual(DownloadStore.fileName(for: song("xyz789", title: "", artist: ""), extension: "m4a"), "xyz789.m4a")
        XCTAssertEqual(DownloadStore.fileName(for: song("xyz789", title: "Only", artist: ""), extension: "m4a"), "Only.m4a")
    }

    func testVeryLongNamesAreCutShortOfTheFilenameCeiling() {
        let name = DownloadStore.fileName(for: song("x", title: String(repeating: "a", count: 300), artist: "B"), extension: "m4a")
        XCTAssertEqual(name.utf8.count, DownloadStore.maxStemBytes + ".m4a".utf8.count)
    }

    func testMultibyteTrackNamesStayWithinTheFilesystemByteLimit() {
        let title = String(repeating: "গ", count: 300)
        let name = DownloadStore.fileName(for: song("x", title: title, artist: ""), extension: "flac")
        XCTAssertLessThanOrEqual(name.utf8.count, 255)
        XCTAssertTrue(name.hasSuffix(".flac"))
        XCTAssertFalse(name.contains("\u{FFFD}"))

        let store = DownloadStore(root: try makeTemporaryDirectory())
        let imported = try store.importDestination(for: "\(title).flac")
        XCTAssertLessThanOrEqual(imported.lastPathComponent.utf8.count, 255)
    }

    func testFilenameTruncationPreservesWholeUnicodeCharactersAndExtensions() {
        let title = String(repeating: "界", count: 200)
        let name = DownloadStore.fileName(for: song("unicode", title: title, artist: ""), extension: "flac")
        let stem = String(name.dropLast(".flac".count))
        XCTAssertLessThanOrEqual(stem.utf8.count, DownloadStore.maxStemBytes)
        XCTAssertTrue(name.hasSuffix(".flac"))
        XCTAssertEqual(stem, String(title.prefix(stem.count)))
        XCTAssertFalse(stem.hasSuffix("\u{FFFD}"))
    }

    func testCollisionSuffixAndLongExtensionStayWithinFilenameByteLimit() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        let originalName = String(repeating: "界", count: 200) + ".abcdefghijklmnop"
        let first = try store.importDestination(for: originalName)
        XCTAssertLessThanOrEqual(first.lastPathComponent.utf8.count, 255)
        try Data().write(to: first)

        let second = try store.importDestination(for: originalName)
        XCTAssertLessThanOrEqual(second.lastPathComponent.utf8.count, 255)
        XCTAssertTrue(second.lastPathComponent.contains(" (2).abcdefghijklmnop"))
    }

    func testImportedNamesCannotUseTheirExtensionToEscapeTheImportsFolder() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        let destination = try store.importDestination(for: "song.m4a/../../escape.bad/ext")
        XCTAssertEqual(destination.deletingLastPathComponent().standardizedFileURL,
                       store.importedDirectory.standardizedFileURL)
        XCTAssertFalse(destination.lastPathComponent.contains("/"))
        XCTAssertFalse(destination.lastPathComponent.contains("\\"))
    }

    func testACharacterLargerThanTheFilenameBudgetUsesTheFallbackName() {
        let oversizedGrapheme = "a" + String(repeating: "\u{0301}", count: 300)
        let name = DownloadStore.fileName(for: song("fallback", title: oversizedGrapheme, artist: ""), extension: "flac")
        XCTAssertEqual(name, "Track.flac")
    }

    func testPathsAreRecordedRelativeToTheStoreRoot() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        let file = store.tracksDirectory.appending(path: "A - B.m4a")
        XCTAssertEqual(store.relativePath(of: file), "Tracks/A - B.m4a")
        XCTAssertEqual(store.url(forRelativePath: "Tracks/A - B.m4a").standardizedFileURL, file.standardizedFileURL)
        XCTAssertNil(store.relativePath(of: URL(fileURLWithPath: "/tmp/elsewhere.m4a")))
    }

    func testImportDestinationSkipsSymlinksAndRejectsAnEscapedImportsFolder() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        try store.prepare()
        let outsideDirectory = store.root.deletingLastPathComponent().appending(path: "outside-imports")
        try FileManager.default.createDirectory(at: outsideDirectory, withIntermediateDirectories: true)
        let outsideFile = outsideDirectory.appending(path: "linked.flac")
        try Data("private".utf8).write(to: outsideFile)
        defer { try? FileManager.default.removeItem(at: outsideDirectory) }

        let link = store.importedDirectory.appending(path: "linked.flac")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: outsideFile)
        let destination = try store.importDestination(for: "linked.flac")
        XCTAssertEqual(destination.lastPathComponent, "linked (2).flac")
        XCTAssertTrue(destination.path(percentEncoded: false).hasPrefix(store.importedDirectory.path(percentEncoded: false) + "/"))
        XCTAssertEqual(try Data(contentsOf: outsideFile), Data("private".utf8))

        let escapedStore = DownloadStore(root: try makeTemporaryDirectory())
        try escapedStore.prepare()
        try FileManager.default.removeItem(at: escapedStore.importedDirectory)
        try FileManager.default.createSymbolicLink(at: escapedStore.importedDirectory, withDestinationURL: outsideDirectory)
        XCTAssertThrowsError(try escapedStore.importDestination(for: "escape.flac"))
        XCTAssertEqual(try Data(contentsOf: outsideFile), Data("private".utf8))
    }

    func testBeginRejectsSymlinkAndDirectoryWriteTargets() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        try store.prepare()
        let outside = store.root.deletingLastPathComponent().appending(path: "download-target-outside.txt")
        try Data("keep".utf8).write(to: outside)
        defer { try? FileManager.default.removeItem(at: outside) }

        let targetLink = store.tracksDirectory.appending(path: "linked.flac")
        try FileManager.default.createSymbolicLink(at: targetLink, withDestinationURL: outside)
        XCTAssertThrowsError(try store.begin(name: "linked.flac"))

        let partLink = store.tracksDirectory.appending(path: DownloadStore.partName(for: "part.flac", token: "test"))
        try FileManager.default.createSymbolicLink(at: partLink, withDestinationURL: outside)
        XCTAssertThrowsError(try store.begin(name: "part.flac", token: "test"))

        let directoryTarget = store.tracksDirectory.appending(path: "folder.flac")
        try FileManager.default.createDirectory(at: directoryTarget, withIntermediateDirectories: false)
        XCTAssertThrowsError(try store.begin(name: "folder.flac"))
        XCTAssertTrue(FileManager.default.fileExists(atPath: directoryTarget.path(percentEncoded: false)))
        XCTAssertEqual(try Data(contentsOf: outside), Data("keep".utf8))
    }

    func testPersistedDirectoryPathsCannotDeleteTheTracksFolder() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        try store.prepare()
        let track = store.tracksDirectory.appending(path: "keep.flac")
        try Data("audio".utf8).write(to: track)

        XCTAssertFalse(store.exists(relativePath: "Tracks"))
        XCTAssertEqual(store.size(relativePath: "Tracks"), 0)
        XCTAssertEqual(store.delete(relativePath: "Tracks"), 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: track.path(percentEncoded: false)))
    }

    func testPersistedPathsCannotEscapeTheDownloadStore() throws {
        let root = try makeTemporaryDirectory()
        let store = DownloadStore(root: root)
        let outside = root.deletingLastPathComponent().appending(path: root.lastPathComponent + "-outside.txt")
        try Data("private".utf8).write(to: outside)
        defer { try? FileManager.default.removeItem(at: outside) }

        let escapedPath = "../\(outside.lastPathComponent)"
        XCTAssertFalse(store.exists(relativePath: escapedPath))
        XCTAssertNil(store.validatedURL(forRelativePath: escapedPath))
        XCTAssertEqual(store.size(relativePath: escapedPath), 0)
        XCTAssertEqual(store.delete(relativePath: escapedPath), 0)
        XCTAssertNil(store.existing(name: "../\(outside.lastPathComponent)"))
        XCTAssertEqual(try Data(contentsOf: outside), Data("private".utf8))

        try store.prepare()
        let escape = store.tracksDirectory.appending(path: "escape")
        try FileManager.default.createSymbolicLink(at: escape, withDestinationURL: outside)
        XCTAssertFalse(store.exists(relativePath: "Tracks/escape"))
        XCTAssertNil(store.existing(name: "escape"))
        XCTAssertEqual(store.size(relativePath: "Tracks/escape"), 0)

        let actual = store.tracksDirectory.appending(path: "actual.flac")
        try Data("audio".utf8).write(to: actual)
        let internalAlias = store.tracksDirectory.appending(path: "alias.flac")
        try FileManager.default.createSymbolicLink(at: internalAlias, withDestinationURL: actual)
        XCTAssertFalse(store.exists(relativePath: "Tracks/alias.flac"))
        XCTAssertEqual(store.delete(relativePath: "Tracks/alias.flac"), 0)
        XCTAssertEqual(try Data(contentsOf: actual), Data("audio".utf8))
    }

    /// Re-fetchable folders are kept out of backups; imports, which can't be fetched again, are not.
    func testPrepareCreatesMissingStoreRootAndFolders() throws {
        let parent = try makeTemporaryDirectory()
        let root = parent.appending(path: "nested/Downloads", directoryHint: .isDirectory)
        let store = DownloadStore(root: root)
        try store.prepare()
        for folder in [DownloadStore.tracksFolder, DownloadStore.importedFolder,
                       DownloadStore.artworkFolder, DownloadStore.stagingFolder] {
            var isDirectory: ObjCBool = false
            XCTAssertTrue(FileManager.default.fileExists(
                atPath: root.appending(path: folder).path(percentEncoded: false),
                isDirectory: &isDirectory
            ))
            XCTAssertTrue(isDirectory.boolValue)
        }
    }

    func testPrepareRejectsSymlinkedStoreRoot() throws {
        let outside = try makeTemporaryDirectory()
        let parent = try makeTemporaryDirectory()
        let linkedRoot = parent.appending(path: "Downloads", directoryHint: .isDirectory)
        try FileManager.default.createSymbolicLink(at: linkedRoot, withDestinationURL: outside)

        let store = DownloadStore(root: linkedRoot)
        XCTAssertThrowsError(try store.prepare())
        XCTAssertTrue(FileManager.default.fileExists(atPath: outside.path(percentEncoded: false)))
        XCTAssertFalse(FileManager.default.fileExists(atPath: outside.appending(path: DownloadStore.tracksFolder).path(percentEncoded: false)))
    }

    func testPrepareRejectsSymlinkedStoreFolders() throws {
        let outside = try makeTemporaryDirectory()
        let folders = [DownloadStore.tracksFolder, DownloadStore.importedFolder,
                       DownloadStore.artworkFolder, DownloadStore.stagingFolder]
        for folder in folders {
            let store = DownloadStore(root: try makeTemporaryDirectory())
            let link = store.root.appending(path: folder, directoryHint: .isDirectory)
            try FileManager.default.createSymbolicLink(at: link, withDestinationURL: outside)
            XCTAssertThrowsError(try store.prepare(), "prepare accepted symlinked \(folder) folder")
            XCTAssertTrue(FileManager.default.fileExists(atPath: outside.path(percentEncoded: false)))
        }
    }

    func testBackupExclusionFollowsWhetherAFileCanBeFetchedAgain() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        try store.prepare()
        func excluded(_ url: URL) -> Bool? { try? url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup }
        XCTAssertEqual(excluded(store.tracksDirectory), true)
        XCTAssertEqual(excluded(store.artworkDirectory), true)
        XCTAssertEqual(excluded(store.importedDirectory), false)
    }

    func testAPendingFileIsInvisibleUntilCommittedAndGoneWhenAborted() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        let pending = try store.begin(name: "A - B.m4a", token: "t1")
        try Data("abc".utf8).write(to: pending.partURL)
        XCTAssertNil(store.existing(name: "A - B.m4a"))
        let url = try pending.commit()
        XCTAssertEqual(store.existing(name: "A - B.m4a")?.standardizedFileURL, url.standardizedFileURL)

        let second = try store.begin(name: "C - D.m4a", token: "t2")
        second.abort()
        XCTAssertFalse(FileManager.default.fileExists(atPath: second.partURL.path(percentEncoded: false)))
    }

    func testPendingDownloadsRejectPathTraversalNamesAndTokens() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        for name in ["../outside.m4a", "../../outside.m4a", "/tmp/outside.m4a", "folder\\track.m4a", ""] {
            XCTAssertThrowsError(try store.begin(name: name), "Accepted unsafe name: \(name)")
        }
        XCTAssertThrowsError(try store.begin(name: "safe.m4a", token: "../escape"))
        XCTAssertThrowsError(try store.begin(name: "safe.m4a", token: "folder/escape"))
        let pending = try store.begin(name: "safe.m4a", token: "job-123")
        pending.abort()
    }

    func testResumingKeepsExactlyTheCheckpointedBytes() throws {
        let store = DownloadStore(root: try makeTemporaryDirectory())
        let first = try store.begin(name: "X.m4a", token: "j")
        try Data(repeating: 1, count: 1_000).write(to: first.partURL)
        let resumed = try store.begin(name: "X.m4a", token: "j", resumeAt: 600)
        XCTAssertEqual(resumed.partSize, 600, "bytes past the checkpoint may be half a range")
        let fresh = try store.begin(name: "X.m4a", token: "j")
        XCTAssertEqual(fresh.partSize, 0)
    }
}

/// What quality a download asks the resolver for, and that the streaming ceilings have no say.
@MainActor
final class DownloadQualityRequestTests: XCTestCase {
    /// Only the top rung is worth a source's own file; Standard is YouTube's capped AAC rung.
    func testEachRungAsksTheResolverForTheMatchingRequest() async throws {
        let cases: [(DownloadQuality, StreamRequest.Tier)] = [(.lossless, .lossless), (.high, .best), (.standard, .capped(kbps: 128))]
        for (quality, tier) in cases {
            let harness = DownloadHarness(root: try makeTemporaryDirectory())
            harness.settings.downloadQuality = quality
            harness.manager.enqueue(song("q"))
            await harness.manager.waitUntilIdle()
            XCTAssertEqual(harness.resolver.requests.first?.tier, tier, "\(quality)")
            XCTAssertEqual(harness.resolver.requests.first?.purpose, .download)
        }
    }

    /// High means "the best rung there is": no cap, rather than a very high one.
    func testHighIsUncappedRatherThanCappedVeryHigh() {
        XCTAssertNil(DownloadQuality.high.maxKbps)
        XCTAssertNil(StreamRequest.download(.high).maxKbps)
    }

    func testEveryDownloadRungIsDescribable() {
        for quality in DownloadQuality.allCases {
            XCTAssertFalse(quality.label.isEmpty)
            XCTAssertFalse(quality.detail.isEmpty)
            XCTAssertFalse(quality.perTrack.isEmpty)
        }
    }

    /// A capped mobile-data *stream* must not quietly downgrade a *file*: someone with their own
    /// FLAC server once streamed the FLAC and downloaded a transcode of the same recording.
    func testACappedStreamingCeilingDoesNotDecideWhatADownloadKeeps() async throws {
        let harness = DownloadHarness(root: try makeTemporaryDirectory(), network: .cellular)
        harness.settings.audioQualityCellular = .low
        harness.settings.wifiOnlyDownloads = false
        harness.settings.downloadQuality = .lossless
        XCTAssertEqual(harness.settings.effectiveAudioQuality(for: .cellular), .low)
        harness.manager.enqueue(song("q"))
        await harness.manager.waitUntilIdle()
        XCTAssertEqual(harness.resolver.requests.first?.tier, .lossless)
    }

    /// Read once per track: a setting changed while a track is in flight applies to the next one,
    /// and a re-resolve asks for the rung the track started on.
    func testTheQualityIsPinnedForTheWholeOfATrack() async throws {
        let body = Data((0..<3_000).map { UInt8(truncatingIfNeeded: $0) })
        let refusedOnce = LockedFlag()
        let harness = DownloadHarness(root: try makeTemporaryDirectory(), chunkBytes: 1_000)
        harness.settings.downloadQuality = .high
        harness.resolver.answer { song, _ in
            ResolvedStream(url: googleVideoURL(song.videoId, length: body.count), origin: .youtube, mimeType: "audio/mp4", format: StreamFormat(codec: "aac", kbps: 128))
        }
        harness.stub.register(host: "rr1---sn-test.googlevideo.com") { request in
            if request.value(forHTTPHeaderField: "Range") == "bytes=1000-1999", refusedOnce.set() {
                // Change the setting between the first request and the re-resolve.
                DispatchQueue.main.sync { MainActor.assumeIsolated { harness.settings.downloadQuality = .standard } }
                return .status(403)
            }
            return try rangeResponder(body)(request)
        }
        harness.manager.enqueue(song("pin"))
        await harness.manager.waitUntilIdle()
        XCTAssertEqual(harness.resolver.requests.map(\.tier), [.best, .best])
    }
}

final class LockedFlag: @unchecked Sendable {
    private let lock = NSLock()
    private var value = false

    /// Sets the flag; true only the first time.
    func set() -> Bool {
        lock.withLock {
            defer { value = true }
            return !value
        }
    }

    var isSet: Bool { lock.withLock { value } }
}
