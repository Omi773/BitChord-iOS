import Foundation

/// Returns at the deadline even when an AVFoundation open ignores cancellation. The losing work is
/// cancelled and its result discarded; unlike a task group, the caller does not wait for it to wind down.
func withSwapDeadline<T: Sendable>(_ timeout: Duration, operation: @escaping @Sendable () async -> T?) async -> T? {
    let gate = SwapDeadlineGate<T>()
    return await withTaskCancellationHandler {
        await withCheckedContinuation { continuation in
            gate.arm(continuation)
            let work = Task.detached { gate.finish(await operation()) }
            let timer = Task.detached {
                try? await Task.sleep(for: timeout)
                gate.expire()
            }
            gate.install(cancelWork: { work.cancel() }, cancelTimer: { timer.cancel() })
        }
    } onCancel: {
        gate.expire()
    }
}

private final class SwapDeadlineGate<Value: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<Value?, Never>?
    private var done = false
    private var cancelWork: (() -> Void)?
    private var cancelTimer: (() -> Void)?

    func arm(_ continuation: CheckedContinuation<Value?, Never>) {
        let expired = lock.withLock {
            if done { return true }
            self.continuation = continuation
            return false
        }
        if expired { continuation.resume(returning: nil) }
    }

    func install(cancelWork: @escaping () -> Void, cancelTimer: @escaping () -> Void) {
        let cancelNow = lock.withLock {
            guard !done else { return true }
            self.cancelWork = cancelWork
            self.cancelTimer = cancelTimer
            return false
        }
        if cancelNow {
            cancelWork()
            cancelTimer()
        }
    }

    func finish(_ value: Value?) {
        let (waiting, stopTimer): (CheckedContinuation<Value?, Never>?, (() -> Void)?) = lock.withLock {
            guard !done else { return (nil, nil) }
            done = true
            defer {
                continuation = nil
                cancelWork = nil
                cancelTimer = nil
            }
            return (continuation, cancelTimer)
        }
        stopTimer?()
        waiting?.resume(returning: value)
    }

    func expire() {
        let (waiting, stopWork, stopTimer): (CheckedContinuation<Value?, Never>?, (() -> Void)?, (() -> Void)?) = lock.withLock {
            guard !done else { return (nil, nil, nil) }
            done = true
            defer {
                continuation = nil
                cancelWork = nil
                cancelTimer = nil
            }
            return (continuation, cancelWork, cancelTimer)
        }
        stopWork?()
        stopTimer?()
        waiting?.resume(returning: nil)
    }
}
