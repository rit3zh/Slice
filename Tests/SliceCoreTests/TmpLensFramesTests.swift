import CoreGraphics
import CoreImage
import ImageIO
@testable import SliceCore
import XCTest

final class TmpLensFramesTests: XCTestCase {
    func testDumpLensFrames() throws {
        let dir = "/private/tmp/claude-501/-Users-rit3zh-Desktop-screen-recorder/95cbc804-5024-4613-9e6e-b8799650c344/scratchpad"
        let out = CGSize(width: 960, height: 540)
        var p = Project(name: "Zoom")
        p.clips = [Clip(screenFile: "s.mov", duration: 20, screenPixelSize: CGSize(width: 1920, height: 1080),
                        captureRect: CGRect(x: 0, y: 0, width: 1920, height: 1080))]
        p.export.aspect = .landscape16x9
        p.zoomBlocks = [ZoomBlock(start: 1, end: 3, scale: 2, focus: CGPoint(x: 0.35, y: 0.45), kind: .liquidGlass)]
        let scene = RenderScene(project: p, output: out, cursor: CursorTrack(project: p, logs: [:]))
        let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: dir + "/screen.png") as CFURL, nil)!
        let screen = CIImage(cgImage: CGImageSourceCreateImageAtIndex(src, 0, nil)!)
        let r = FrameRenderer()
        try FileManager.default.createDirectory(atPath: dir + "/render", withIntermediateDirectories: true)
        for i in 0 ..< 150 {
            let t = 0.8 + Double(i) / 60
            let img = r.render(scene: scene, time: t, screen: screen, camera: nil)
            let cg = r.context.createCGImage(img, from: CGRect(origin: .zero, size: out))!
            let url = URL(fileURLWithPath: String(format: "%@/render/f%03d.png", dir, i)) as CFURL
            let d = CGImageDestinationCreateWithURL(url, "public.png" as CFString, 1, nil)!
            CGImageDestinationAddImage(d, cg, nil); CGImageDestinationFinalize(d)
        }
    }
}
