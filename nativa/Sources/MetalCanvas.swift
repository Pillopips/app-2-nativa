import CoreImage
import MetalKit
import SwiftUI

/// Lienzo Metal: dibuja la foto (a cualquier resolución) ajustada al tamaño de la pantalla.
struct MetalCanvas: UIViewRepresentable {
    var source: CIImage?
    var sourceID: Int
    var adjustments: Adjustments

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> MTKView {
        let v = MTKView(frame: .zero, device: ImageEngine.shared.device)
        v.delegate = context.coordinator
        v.framebufferOnly = false
        v.colorPixelFormat = .bgra8Unorm
        v.isPaused = true
        v.enableSetNeedsDisplay = true
        v.backgroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.07, alpha: 1)
        return v
    }

    func updateUIView(_ v: MTKView, context: Context) {
        context.coordinator.source = source
        context.coordinator.adjustments = adjustments
        v.setNeedsDisplay()
    }

    final class Coordinator: NSObject, MTKViewDelegate {
        var source: CIImage?
        var adjustments = Adjustments()

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            let engine = ImageEngine.shared
            guard let drawable = view.currentDrawable, let cb = engine.queue.makeCommandBuffer() else { return }
            let w = CGFloat(drawable.texture.width), h = CGFloat(drawable.texture.height)
            let bounds = CGRect(x: 0, y: 0, width: w, height: h)
            var out = CIImage(color: CIColor(red: 0.06, green: 0.06, blue: 0.07)).cropped(to: bounds)
            if let src = source {
                let img = engine.apply(adjustments, to: src)
                let e = img.extent
                let s = min(w / e.width, h / e.height)
                let fit = img
                    .transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY))
                    .transformed(by: CGAffineTransform(scaleX: s, y: s))
                    .transformed(by: CGAffineTransform(translationX: (w - e.width * s) / 2, y: (h - e.height * s) / 2))
                out = fit.composited(over: out)
            }
            let dest = CIRenderDestination(mtlTexture: drawable.texture, commandBuffer: cb)
            dest.colorSpace = engine.displayP3
            dest.isFlipped = true
            _ = try? engine.context.startTask(toRender: out, to: dest)
            cb.present(drawable)
            cb.commit()
        }
    }
}
