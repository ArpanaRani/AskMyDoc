//
//  SpeechManager.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 03/12/26.
//


import AVFoundation

@MainActor
final class SpeechManager: NSObject, AVSpeechSynthesizerDelegate {

    static let shared = SpeechManager()

    private let synthesizer = AVSpeechSynthesizer()
    private var currentUtterance: AVSpeechUtterance?
    private var speechContinuation: CheckedContinuation<Void, Never>?

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    var onFinish: (() -> Void)?

    func setOnFinish(_ handler: @escaping () -> Void) {
        onFinish = handler
    }

    func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        guard utterance === currentUtterance else {
            return
        }

        currentUtterance = nil

        speechContinuation?.resume()
        speechContinuation = nil
    }

    func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        guard utterance === currentUtterance else {
            return
        }

        currentUtterance = nil

        speechContinuation?.resume()
        speechContinuation = nil
    }


    
    // Start speaking
    func speak(_ text: String) async {

        // Finish any previous speech session
        stop()

        await withCheckedContinuation { continuation in

            speechContinuation = continuation

            let utterance = AVSpeechUtterance(string: text)

            utterance.voice = AVSpeechSynthesisVoice(
                language: "en-US"
            )

            utterance.rate = AVSpeechUtteranceDefaultSpeechRate

            currentUtterance = utterance

            synthesizer.speak(utterance)
        }
    }
    // Pause speech
    func pause() {
        synthesizer.pauseSpeaking(at: .word)
    }

    // Resume speech
    func resume() {
        synthesizer.continueSpeaking()
    }

    // Stop speech
    func stop() {
        currentUtterance = nil

        synthesizer.stopSpeaking(at: .immediate)

        speechContinuation?.resume()
        speechContinuation = nil
    }
}
