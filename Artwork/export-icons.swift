// Run from the repository root. The SVG is the only artwork source.
import Foundation
import CoreGraphics
import ImageIO

let catalogue = URL(fileURLWithPath: "GitTracker/GitTracker/Assets.xcassets/AppIcon.appiconset")
let manifest = catalogue.appendingPathComponent("Contents.json")
let master = try XMLDocument(contentsOf: URL(fileURLWithPath: "Artwork/GitTracker.svg"))

enum ExportError: Error { case invalidAsset, cannotRender, cannotWrite }

func export(pixels: Int, to url: URL) throws {
    guard let rectangles = master.rootElement()?.elements(forName: "rect"),
          let space = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        throw ExportError.cannotRender
    }
    // Read the master's simple SVG rect subset without implicit colour conversion.
    context.translateBy(x: 0, y: CGFloat(pixels))
    context.scaleBy(x: CGFloat(pixels) / 1024, y: -CGFloat(pixels) / 1024)
    for rect in rectangles {
        func value(_ key: String) throws -> CGFloat {
            guard let text = rect.attribute(forName: key)?.stringValue else { return 0 }
            guard let number = Double(text) else { throw ExportError.invalidAsset }
            return CGFloat(number)
        }
        guard let fill = rect.attribute(forName: "fill")?.stringValue,
              let rgb = UInt32(fill.dropFirst(), radix: 16) else { throw ExportError.invalidAsset }
        context.setFillColor(red: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                             blue: CGFloat(rgb & 255) / 255, alpha: 1)
        let bounds = try CGRect(x: value("x"), y: value("y"), width: value("width"), height: value("height"))
        context.addPath(try CGPath(roundedRect: bounds, cornerWidth: value("rx"),
                                   cornerHeight: value("ry"), transform: nil))
        context.fillPath()
    }

    guard let bitmap = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil) else {
        throw ExportError.cannotWrite
    }
    CGImageDestinationAddImage(destination, bitmap, nil)
    guard CGImageDestinationFinalize(destination) else { throw ExportError.cannotWrite }
}

let json = try JSONSerialization.jsonObject(with: Data(contentsOf: manifest))
guard let catalogueInfo = json as? [String: Any], let slots = catalogueInfo["images"] as? [[String: Any]] else {
    throw ExportError.invalidAsset
}
for slot in slots {
    guard let name = slot["filename"] as? String else { continue }
    guard let size = slot["size"] as? String, let side = Int(size.prefix(while: { $0.isNumber })),
          let scale = Int((slot["scale"] as? String ?? "1x").dropLast()) else {
        throw ExportError.invalidAsset
    }
    try export(pixels: side * scale, to: catalogue.appendingPathComponent(name))
}
