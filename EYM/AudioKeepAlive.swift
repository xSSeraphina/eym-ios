import AVFoundation
import Foundation

/// iOS'ta WKWebView WebRTC'sinin arka planda çalışması için ses oturumunu açık tutar.
/// Kanıt: WebKit bug 233419 / Apple forum 689182 — iOS 17.5.1+ 'UIBackgroundModes: audio'
/// ile WKWebView mikrofonu arka planda ve ekran kapalıyken çalışıyor.
final class AudioKeepAlive {
    static let shared = AudioKeepAlive()

    private let engine = AVAudioEngine()
    private var wired = false
    private var running = false

    func configure() {
        let session = AVAudioSession.sharedInstance()
        // mixWithOthers: PUBG sesi kesilmesin. playAndRecord: mikrofon + uzak ses.
        // voiceChat bazı iOS sürümlerinde mixWithOthers'ı reddeder → önce dene,
        // olmazsa default moda düş (yine arka plan sesi + mikrofon korunur).
        let attempts: [(AVAudioSession.Mode, AVAudioSession.CategoryOptions)] = [
            (.voiceChat, [.mixWithOthers, .allowBluetooth]),
            (.default, [.mixWithOthers, .allowBluetooth]),
            (.voiceChat, [.allowBluetooth]),
        ]
        var configured = false
        for (mode, options) in attempts {
            do {
                try session.setCategory(.playAndRecord, mode: mode, options: options)
                configured = true
                break
            } catch {
                NSLog("EYM audio category (%@): %@", mode.rawValue, String(describing: error))
            }
        }
        guard configured else { return }
        do {
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            NSLog("EYM audio activate: %@", String(describing: error))
        }

        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let self else { return }
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt ?? 0
            if raw == AVAudioSession.InterruptionType.ended.rawValue {
                self.activate()
                if self.running { self.startEngine() }
            }
        }
    }

    func start() {
        activate()
        startEngine()
        running = true
    }

    func stop() {
        if engine.isRunning { engine.stop() }
        running = false
        // Oturum açık kalsın; WebRTC geri döndüğünde yeniden "setActive(true)" gerekmesin.
    }

    private func activate() {
        do {
            try AVAudioSession.sharedInstance().setActive(true, options: [])
        } catch {
            NSLog("EYM audio activate: %@", String(describing: error))
        }
    }

    private func startEngine() {
        wireIfNeeded()
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            NSLog("EYM audio engine: %@", String(describing: error))
        }
    }

    private func wireIfNeeded() {
        guard !wired else { return }
        // Sessiz PCM: uygulamayı "ses çalıyor" sayarak askıya alınmaktan korur.
        let source = AVAudioSourceNode { _, _, frameCount, audioBufferList -> OSStatus in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for buffer in buffers {
                if let data = buffer.mData {
                    memset(data, 0, Int(buffer.mDataByteSize))
                }
            }
            _ = frameCount
            return noErr
        }
        engine.attach(source)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 1) else {
            return
        }
        engine.connect(source, to: engine.mainMixerNode, format: format)
        wired = true
    }
}
