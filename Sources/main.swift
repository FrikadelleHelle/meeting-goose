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
    let sheet = VStack(spacing: 0) {
        ForEach(0..<Parade.rows, id: \.self) { row in
            HStack(spacing: 0) {
                ForEach(0..<Parade.columns, id: \.self) { column in
                    Herald(frame: row * Parade.columns + column)
                        .frame(width: Parade.cell.width, height: Parade.cell.height)
                }
            }
        }
    }
    try writeHorn(to: output.appendingPathComponent("toot-toot.wav"))
    try png(sheet, at: output.appendingPathComponent("goose-parade.png"))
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
