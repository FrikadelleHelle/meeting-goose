import AppKit
import SwiftUI

@MainActor
func writeArtwork(to directory: String) throws {
    let output = URL(fileURLWithPath: directory, isDirectory: true)
    func png<V: View>(_ view: V, at url: URL, scale: CGFloat = 1) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let cg = renderer.cgImage,
              let data = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: url)
    }
    let folder = output.appendingPathComponent("Goose.iconset")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    for side in [16, 32, 128, 256, 512] {
        let icon = ZStack {
            RoundedRectangle(cornerRadius: 88).fill(Ink.blue)
            GooseMedallion().frame(width: 475, height: 330)
        }.frame(width: 512, height: 512)
        for factor in [1, 2] {
            let name = "icon_\(side)x\(side)" + (factor == 2 ? "@2x" : "") + ".png"
            try png(icon, at: folder.appendingPathComponent(name), scale: CGFloat(side * factor) / 512)
        }
    }
    let view = AlertPoster(meeting: .preview, preview: true, remaining: 0, elapsed: 2, dismiss: {})
    try png(view.frame(width: 1040, height: 730), at: output.appendingPathComponent("preview.png"))
}

let app = NSApplication.shared
if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--artwork" {
    try writeArtwork(to: CommandLine.arguments[2])
} else {
    let delegate = GooseApp()
    app.setActivationPolicy(.accessory)
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
