import AppKit
import QuartzCore

@main
struct ParadeFrames {
    static func main() {
        let url = URL(fileURLWithPath: "Artwork/goose-parade.png")
        let source = CGImageSourceCreateWithURL(url as CFURL, nil)!
        let sheet = CGImageSourceCreateImageAtIndex(source, 0, nil)!
        let width = sheet.width / Parade.columns
        let height = sheet.height / Parade.rows
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)

        func pixels(_ image: CGImage, rect: CGRect) -> Data {
            let layer = CALayer()
            layer.bounds = bounds
            layer.contents = image
            layer.contentsRect = rect
            let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            layer.render(in: ctx)
            return Data(bytes: ctx.data!, count: ctx.bytesPerRow * height)
        }

        for frame in 0..<(Parade.columns * Parade.rows) {
            let topLeft = CGPoint(x: (frame % Parade.columns) * width, y: (frame / Parade.columns) * height)
            let reference = sheet.cropping(to: CGRect(origin: topLeft, size: bounds.size))!
            let expected = pixels(reference, rect: CGRect(x: 0, y: 0, width: 1, height: 1))
            precondition(pixels(sheet, rect: Parade.rect(frame)) == expected, "Wrong pixels in frame \(frame)")
        }
        print("All 36 Core Animation poses match the top-down sprite sheet pixel for pixel.")
    }
}
