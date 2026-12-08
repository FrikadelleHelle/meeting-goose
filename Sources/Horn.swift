import AVFoundation

// The two attacks share their frame times with the drawing. A short upward scoop
// and brighter attack give the notes a little brass without a recorded sample.
func writeHorn(to url: URL) throws {
    let rate = 22050.0
    let format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1)!
    let length = AVAudioFrameCount(ceil(ParadeTrack.duration * rate))
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: length)!
    buffer.frameLength = length
    let samples = buffer.floatChannelData![0]
    samples.initialize(repeating: 0, count: Int(length))
    for (index, onset) in ParadeTrack.tootTimes.enumerated() {
        let frequency = index == 0 ? 349.23 : 466.16
        let duration = index == 0 ? 0.19 : 0.30
        var phase = 0.0
        for offset in 0..<Int(duration * rate) {
            let t = Double(offset) / rate
            phase += 2 * .pi * frequency * (1 - 0.09 * exp(-48*t)) / rate
            let attack = min(1, t/0.019)
            let release = min(1, (duration-t)/0.067)
            let envelope = attack * release * release
            let buzz = sin(phase) + 0.50*sin(2*phase) + 0.31*sin(3*phase) + 0.16*sin(4*phase) + 0.07*sin(5*phase)
            samples[Int(onset * rate) + offset] = Float(0.20 * envelope * buzz)
        }
    }
    let file = try AVAudioFile(forWriting: url, settings: [
        AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: rate, AVNumberOfChannelsKey: 1,
        AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false
    ])
    try file.write(from: buffer)
}
