/// Reusable, audio-thread-owned memory block holding interleaved Float32 PCM samples.
///
/// All samples are stored in [samples] as normalized IEEE 754 32-bit floats. The
/// nominal amplitude range is `[-1.0, +1.0]`, though intermediate DSP operations
/// may use values outside it (headroom) before final clamping.
///
/// Allocated once per processor or sink lifecycle and reused across callbacks,
/// so the steady-state processing path allocates nothing.
public final class AudioBlock {
    public static let defaultChannels = 2
    public static let defaultCapacityFrames = 4096

    /// Number of audio channels (1 for mono, 2 for stereo).
    public let channelCount: Int

    /// Maximum number of frames [samples] can hold.
    public let capacityFrames: Int

    /// Pre-allocated contiguous storage for `capacityFrames * channelCount` samples,
    /// zero-filled at creation.
    public let samples: UnsafeMutablePointer<Float>

    /// Number of valid frames currently in the block.
    public private(set) var frameCount: Int = 0

    public init(channelCount: Int = AudioBlock.defaultChannels,
                capacityFrames: Int = AudioBlock.defaultCapacityFrames) {
        precondition(channelCount > 0 && channelCount <= DSPLimits.maximumChannelCount,
                     "channelCount must be between 1 and \(DSPLimits.maximumChannelCount)")
        precondition(capacityFrames > 0, "capacityFrames must be positive: \(capacityFrames)")
        precondition(capacityFrames <= Int.max / channelCount,
                     "AudioBlock sample capacity overflows Int")
        self.channelCount = channelCount
        self.capacityFrames = capacityFrames
        samples = .allocate(capacity: capacityFrames * channelCount)
        samples.initialize(repeating: 0, count: capacityFrames * channelCount)
    }

    deinit {
        samples.deallocate()
    }

    /// Total number of valid samples (`frameCount * channelCount`).
    public var sampleCount: Int {
        frameCount * channelCount
    }

    /// The valid region as an interleaved buffer view.
    public var channels: DSPChannels {
        DSPChannels(interleaved: samples, channelCount: channelCount, frameCount: frameCount)
    }

    /// Marks [frames] frames as valid for a new processing cycle, without touching memory.
    public func reset(_ frames: Int = 0) {
        precondition((0...capacityFrames).contains(frames),
                     "frames (\(frames)) out of range 0...\(capacityFrames)")
        frameCount = frames
    }

    /// Updates [frameCount] after samples were written into [samples] directly.
    public func setFrameCount(_ frames: Int) {
        reset(frames)
    }

    /// Zeroes the valid region and marks the block empty.
    public func clear() {
        if sampleCount > 0 {
            samples.update(repeating: 0, count: sampleCount)
        }
        frameCount = 0
    }

    /// Copies [frames] frames of [source], starting at [sourceStartFrame], into
    /// this block at [destStartFrame]. [frameCount] grows to cover what was written.
    public func copy(from source: AudioBlock,
                     sourceStartFrame: Int = 0,
                     destStartFrame: Int = 0,
                     frames: Int? = nil) {
        precondition(source.channelCount == channelCount,
                     "Channel count mismatch: source has \(source.channelCount), dest has \(channelCount)")
        precondition(sourceStartFrame >= 0 && sourceStartFrame <= source.frameCount,
                     "Source start frame is out of bounds")
        let frames = frames ?? (source.frameCount - sourceStartFrame)
        precondition(frames >= 0 && frames <= source.frameCount - sourceStartFrame,
                     "Source frame count is out of bounds")
        precondition(destStartFrame >= 0 && destStartFrame <= capacityFrames,
                     "Destination start frame is out of bounds")
        precondition(frames <= capacityFrames - destStartFrame,
                     "Destination frame count is out of bounds")
        guard frames > 0 else { return }
        let sourceOffset = sourceStartFrame * channelCount
        let destinationOffset = destStartFrame * channelCount
        let sampleCount = frames * channelCount
        if source === self {
            if destinationOffset > sourceOffset,
               destinationOffset < sourceOffset + sampleCount {
                // Copy backwards when the destination overlaps later source samples.
                var index = sampleCount
                while index > 0 {
                    index -= 1
                    samples[destinationOffset + index] = samples[sourceOffset + index]
                }
            } else if destinationOffset < sourceOffset,
                      sourceOffset < destinationOffset + sampleCount {
                // Copy forwards when the destination overlaps earlier source samples.
                var index = 0
                while index < sampleCount {
                    samples[destinationOffset + index] = samples[sourceOffset + index]
                    index += 1
                }
            } else if destinationOffset != sourceOffset {
                (samples + destinationOffset)
                    .update(from: source.samples + sourceOffset, count: sampleCount)
            }
        } else {
            (samples + destinationOffset)
                .update(from: source.samples + sourceOffset, count: sampleCount)
        }
        frameCount = max(frameCount, destStartFrame + frames)
    }
}
