//
//  SoundManager.swift
//  FoxWhack
//
//  Created by Antigravity on 2026/7/14.
//

import AVFoundation

class SoundManager {
    static let shared = SoundManager()
    
    private var audioEngine: AVAudioEngine
    private var mainMixer: AVAudioMixerNode
    private var isAudioSessionConfigured = false
    
    private init() {
        audioEngine = AVAudioEngine()
        mainMixer = audioEngine.mainMixerNode
        
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        #if os(iOS)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            isAudioSessionConfigured = true
        } catch {
            print("Failed to set up AVAudioSession: \(error)")
        }
        #endif
        
        // Start engine
        do {
            try audioEngine.start()
        } catch {
            print("Failed to start AVAudioEngine: \(error)")
        }
    }
    
    func playPop() {
        ensureEngineIsRunning()
        // Quick high-to-low chirp
        playSynth(frequency: 500, duration: 0.08, type: .sine, pitchSlide: -220, volume: 0.15)
    }
    
    func playHit(combo: Int) {
        ensureEngineIsRunning()
        // Ascending tone. Pitch climbs by combo.
        let baseFreq = 523.25 // C5
        let comboFactor = 1.0 + Double(min(combo, 8) - 1) * 0.12
        playSynth(frequency: baseFreq * comboFactor, duration: 0.12, type: .triangle, pitchSlide: 250, volume: 0.18)
    }
    
    func playOops() {
        ensureEngineIsRunning()
        // Low buzzer sound
        playSynth(frequency: 150, duration: 0.22, type: .sawtooth, pitchSlide: -30, volume: 0.22)
    }
    
    func playTriumph() {
        ensureEngineIsRunning()
        // A short retro arpeggio (C5 -> E5 -> G5 -> C6)
        let notes = [523.25, 659.25, 783.99, 1046.50]
        for (index, freq) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                self.playSynth(frequency: freq, duration: 0.12, type: .sine, volume: 0.15)
            }
        }
    }
    
    private func ensureEngineIsRunning() {
        if !audioEngine.isRunning {
            do {
                try audioEngine.start()
            } catch {
                print("Failed to restart AVAudioEngine: \(error)")
            }
        }
    }
    
    enum WaveType {
        case sine
        case triangle
        case sawtooth
    }
    
    private func playSynth(frequency: Double, duration: Double, type: WaveType, pitchSlide: Double = 0, volume: Float = 0.2) {
        let sampleRate = 44100.0
        let totalSamples = Int(sampleRate * duration)
        var currentSample = 0
        
        let sourceNode = AVAudioSourceNode { (_, _, frameCount, audioBufferList) -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            
            for frame in 0..<Int(frameCount) {
                if currentSample >= totalSamples {
                    // Fill remaining buffer with zero
                    for buffer in ablPointer {
                        let buf: UnsafeMutableBufferPointer<Float> = UnsafeMutableBufferPointer(buffer)
                        buf[frame] = 0
                    }
                    continue
                }
                
                let progress = Double(currentSample) / Double(totalSamples)
                let currentFreq = frequency + pitchSlide * progress
                let time = Double(currentSample) / sampleRate
                let phase = 2.0 * Double.pi * currentFreq * time
                
                var value = 0.0
                switch type {
                case .sine:
                    value = sin(phase)
                case .triangle:
                    let normalizedPhase = phase / (2.0 * Double.pi)
                    value = 2.0 * abs(2.0 * (normalizedPhase - floor(normalizedPhase + 0.5))) - 1.0
                case .sawtooth:
                    let normalizedPhase = phase / (2.0 * Double.pi)
                    value = 2.0 * (normalizedPhase - floor(normalizedPhase + 0.5))
                }
                
                // Envelope (anti-click and fade out)
                let envelope: Double
                if progress < 0.08 {
                    envelope = progress / 0.08
                } else if progress > 0.82 {
                    envelope = (1.0 - progress) / 0.18
                } else {
                    envelope = 1.0
                }
                
                let sampleValue = Float(value * envelope * Double(volume))
                
                for buffer in ablPointer {
                    let buf: UnsafeMutableBufferPointer<Float> = UnsafeMutableBufferPointer(buffer)
                    buf[frame] = sampleValue
                }
                
                currentSample += 1
            }
            return noErr
        }
        
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        audioEngine.attach(sourceNode)
        audioEngine.connect(sourceNode, to: mainMixer, format: format)
        
        // Clean up node after duration has elapsed
        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.05) { [weak self] in
            guard let self = self else { return }
            self.audioEngine.disconnectNodeOutput(sourceNode)
            self.audioEngine.detach(sourceNode)
        }
    }
}
