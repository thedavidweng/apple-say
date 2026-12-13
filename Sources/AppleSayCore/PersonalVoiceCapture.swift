import AudioToolbox
import CoreAudio
import Foundation
import os

private let log = Logger(subsystem: "com.thedavidweng.apple-say", category: "PersonalVoiceCapture")

/// Captures only the launched `say` process through public Core Audio APIs.
/// A speech-service process that macOS does not attribute to `say` is intentionally
/// not captured: widening the tap could record unrelated speech or application audio.
@MainActor public final class PersonalVoiceCapture {
    private var session: ProcessAudioTap?
    private var generation = 0

    public init() {}

    /// Invoke after launching `say`, before releasing its text through standard input.
    public func start(processID: pid_t, destination: URL) async throws {
        guard #available(macOS 14.2, *) else {
            throw SpeechError.captureUnavailable("It needs macOS 14.2 or later.")
        }
        guard session == nil else {
            throw SpeechError.captureFailed("The previous export is still recording. Restart Apple Say, then export again.")
        }
        generation += 1
        let attempt = generation
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyTranslatePIDToProcessObject,
            mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
        guard AudioObjectHasProperty(AudioObjectID(kAudioObjectSystemObject), &address) else {
            throw SpeechError.captureUnavailable("This Mac doesn't let Apple Say record speech audio.")
        }
        // `say` must have registered its audio client before we release any text.
        // Starting playback first and attaching later would silently lose initial speech.
        let deadline = ContinuousClock.now + .seconds(2)
        var processObject = AudioObjectID(kAudioObjectUnknown)
        while processObject == kAudioObjectUnknown && ContinuousClock.now < deadline {
            try Task.checkCancellation()
            guard generation == attempt else { throw CancellationError() }
            var pid = processID
            var size = UInt32(MemoryLayout<AudioObjectID>.size)
            let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address,
                                                   UInt32(MemoryLayout<pid_t>.size), &pid, &size, &processObject)
            guard status == noErr else {
                log.error("Could not translate the say PID to a process object (\(status))")
                throw SpeechError.captureUnavailable("macOS couldn't find the speech audio to record. Try exporting again.")
            }
            if processObject == kAudioObjectUnknown { try await Task.sleep(for: .milliseconds(20)) }
        }
        try Task.checkCancellation()
        guard generation == attempt else { throw CancellationError() }
        guard processObject != kAudioObjectUnknown else {
            let message = "macOS didn't make the speech available to record in time, so Apple Say stopped " +
                "instead of saving a file with missing words. Try exporting again."
            throw SpeechError.captureUnavailable(message)
        }
        let tap = ProcessAudioTap()
        do {
            try tap.start(processObject: processObject, destination: destination)
            session = tap
        } catch {
            guard tap.cancel() else {
                session = tap
                let message = "Recording couldn't start and wasn't fully stopped. Restart Apple Say, then export again."
                throw SpeechError.captureFailed(message)
            }
            throw error
        }
    }

    public func finish() throws {
        guard let session else { throw SpeechError.captureFailed("Recording had already stopped.") }
        try session.finish()
        self.session = nil
    }

    public func cancel() {
        generation += 1
        if session?.cancel() == true { session = nil }
    }
}

private final class ProcessAudioTap: @unchecked Sendable {
    private let queue = DispatchQueue(label: "AppleSay.PersonalVoiceCapture")
    private var tapID = AudioObjectID(kAudioObjectUnknown)
    private var deviceID = AudioObjectID(kAudioObjectUnknown)
    private var ioProc: AudioDeviceIOProcID?
    private var isRunning = false
    private var file: ExtAudioFileRef?
    private var destination: URL?
    private var bytesPerFrame: UInt32 = 0
    private var writeStatus: OSStatus = noErr
    private var hasSignal = false
    private var framesWritten: UInt64 = 0

    @available(macOS 14.2, *)
    func start(processObject: AudioObjectID, destination: URL) throws {
        self.destination = destination
        let description = CATapDescription(stereoMixdownOfProcesses: [processObject])
        description.name = "Apple Say Personal Voice Export"
        description.isPrivate = true
        description.muteBehavior = .mutedWhenTapped
        try require(AudioHardwareCreateProcessTap(description, &tapID), "create a process audio tap")

        var address = AudioObjectPropertyAddress(mSelector: kAudioTapPropertyFormat,
            mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
        var format = AudioStreamBasicDescription()
        var size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        try require(AudioObjectGetPropertyData(tapID, &address, 0, nil, &size, &format), "read the captured PCM format")
        guard format.mFormatID == kAudioFormatLinearPCM,
              format.mFormatFlags & kAudioFormatFlagIsFloat != 0,
              format.mBitsPerChannel == 32, format.mBytesPerFrame > 0,
              format.mSampleRate > 0 else {
            throw SpeechError.captureUnavailable("macOS provided the speech audio in a format Apple Say can't record.")
        }
        bytesPerFrame = format.mBytesPerFrame
        // A tap may expose planar PCM; the CAF stores interleaved PCM while the
        // extended audio file writer accepts the tap's original client layout.
        var fileFormat = format
        fileFormat.mFormatFlags &= ~kAudioFormatFlagIsNonInterleaved
        fileFormat.mBytesPerFrame = 4 * format.mChannelsPerFrame
        fileFormat.mBytesPerPacket = fileFormat.mBytesPerFrame
        try require(ExtAudioFileCreateWithURL(destination as CFURL, kAudioFileCAFType, &fileFormat,
                                              nil, AudioFileFlags.eraseFile.rawValue, &file), "create the captured audio file")
        guard let file else { throw SpeechError.captureFailed("macOS did not create an audio file.") }
        try require(ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, size, &format), "configure captured PCM")
        // Prime the asynchronous writer off the real-time audio callback.
        try require(ExtAudioFileWriteAsync(file, 0, nil), "prepare the audio writer")

        let aggregate: [String: Any] = [
            kAudioAggregateDeviceNameKey: "Apple Say Personal Voice Capture",
            kAudioAggregateDeviceUIDKey: UUID().uuidString,
            kAudioAggregateDeviceIsPrivateKey: true,
            kAudioAggregateDeviceTapAutoStartKey: true,
            kAudioAggregateDeviceTapListKey: [[
                kAudioSubTapUIDKey: description.uuid.uuidString,
                kAudioSubTapDriftCompensationKey: true
            ]]
        ]
        try require(AudioHardwareCreateAggregateDevice(aggregate as CFDictionary, &deviceID), "create a private capture device")
        try require(AudioDeviceCreateIOProcIDWithBlock(&ioProc, deviceID, queue) { [self] _, input, _, _, _ in
            record(input)
        }, "attach the PCM recorder")
        try require(AudioDeviceStart(deviceID, ioProc), "start audio capture",
                    message: "Allow Apple Say in System Settings → Privacy & Security → Screen & System Audio Recording, then export again.")
        isRunning = true
    }

    private func record(_ input: UnsafePointer<AudioBufferList>) {
        guard writeStatus == noErr, let file else { return }
        let buffers = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input))
        guard let first = buffers.first else { return }
        let frames = first.mDataByteSize / bytesPerFrame
        guard frames > 0 else { return }
        for buffer in buffers {
            guard let data = buffer.mData else { continue }
            let samples = UnsafeBufferPointer(start: data.assumingMemoryBound(to: Float.self),
                                              count: Int(buffer.mDataByteSize) / MemoryLayout<Float>.size)
            if samples.contains(where: { !$0.isFinite }) {
                writeStatus = kAudio_ParamError
                return
            }
            if samples.contains(where: { $0 != 0 }) { hasSignal = true }
        }
        writeStatus = ExtAudioFileWriteAsync(file, frames, input)
        framesWritten += UInt64(frames)
    }

    func finish() throws {
        let closeStatus = close()
        guard writeStatus == noErr, closeStatus == noErr else {
            removePartialFile()
            log.error("Could not finish writing captured PCM (write \(self.writeStatus), close \(closeStatus))")
            throw SpeechError.captureFailed("macOS couldn't finish saving the recorded speech. Try exporting again.")
        }
        guard framesWritten > 0, hasSignal else {
            removePartialFile()
            let message = "No speech was recorded. Check that Apple Say is allowed in System Settings → Privacy & Security → " +
                "Screen & System Audio Recording. macOS may also keep Personal Voice audio from being recorded."
            throw SpeechError.captureUnavailable(message)
        }
    }

    func cancel() -> Bool {
        let status = close()
        removePartialFile()
        return status == noErr
    }

    private func close() -> OSStatus {
        var status = noErr
        func record(_ result: OSStatus) {
            if status == noErr, result != noErr { status = result }
        }
        if let ioProc {
            if isRunning {
                let stopStatus = AudioDeviceStop(deviceID, ioProc)
                record(stopStatus)
                if stopStatus == noErr { isRunning = false }
            }
            let destroyStatus = AudioDeviceDestroyIOProcID(deviceID, ioProc)
            record(destroyStatus)
            if destroyStatus == noErr { self.ioProc = nil }
        }
        guard ioProc == nil else { return status }
        queue.sync {}
        if let file {
            let disposeStatus = ExtAudioFileDispose(file)
            record(disposeStatus)
            if disposeStatus == noErr { self.file = nil }
        }
        if deviceID != kAudioObjectUnknown {
            let destroyStatus = AudioHardwareDestroyAggregateDevice(deviceID)
            record(destroyStatus)
            if destroyStatus == noErr { deviceID = AudioObjectID(kAudioObjectUnknown) }
        }
        if tapID != kAudioObjectUnknown {
            if #available(macOS 14.2, *) {
                let destroyStatus = AudioHardwareDestroyProcessTap(tapID)
                record(destroyStatus)
                if destroyStatus == noErr { tapID = AudioObjectID(kAudioObjectUnknown) }
            }
        }
        return status
    }

    private func removePartialFile() {
        if let destination { try? FileManager.default.removeItem(at: destination) }
    }

    private func require(_ status: OSStatus, _ operation: String,
                         message: String = "Apple Say couldn't set up recording. Restart Apple Say, then export again.") throws {
        guard status == noErr else {
            log.error("Could not \(operation, privacy: .public) (\(status))")
            throw SpeechError.captureUnavailable(message)
        }
    }
}
