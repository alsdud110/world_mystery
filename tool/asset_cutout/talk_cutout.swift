import Foundation
import Vision
import CoreImage

// A talk portrait without its paper (`characters/talk/<name>.webp`, read by
// ArtAssets.talkCutout): macOS Vision's foreground mask, written as RGBA PNG.
//
//     swiftc -O -o /tmp/talk_cutout tool/asset_cutout/talk_cutout.swift
//     /tmp/talk_cutout assets/seasons/<season>/characters/<name>.webp /tmp/<name>.png
//     cwebp -q 90 -alpha_q 100 /tmp/<name>.png -o assets/seasons/<season>/characters/talk/<name>.webp
//     dart run tool/season_factory/season_factory.dart packs <seasonDir>   # the pack lists them
//
// Tokyo's 14 (2026-11-28) were made this way; the earlier seasons' copies have no tool recorded.
let args = CommandLine.arguments
guard args.count == 3, let ci = CIImage(contentsOf: URL(fileURLWithPath: args[1])) else { print("usage: cutout <in> <out.png>"); exit(2) }
let handler = VNImageRequestHandler(ciImage: ci)
let req = VNGenerateForegroundInstanceMaskRequest()
try handler.perform([req])
guard let r = req.results?.first else { print("no subject found"); exit(3) }
let masked = try r.generateMaskedImage(ofInstances: r.allInstances, from: handler, croppedToInstancesExtent: false)
let out = CIImage(cvPixelBuffer: masked)
try CIContext().writePNGRepresentation(of: out, to: URL(fileURLWithPath: args[2]), format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
print("ok \(Int(out.extent.width))x\(Int(out.extent.height))")
