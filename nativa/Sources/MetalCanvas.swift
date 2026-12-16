import CoreImage
import MetalKit
import SwiftUI

/// Lienzo Metal: dibuja la foto revelada ajustada al tamaño de la pantalla.
struct MetalCanvas: UIViewRepresentable {
    var image: CIImage?
    var tick: Int

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> MTKView {
        let v = MTKView(frame: .zero, device: ImageEngine.shared.device)
        v.delegate = context.coordinator
        v.framebufferOnly = false
        // Siempre en coma flotante con EDR: lo SDR se ve igual y lo HDR puede pasar del blanco de la pantalla (luces de verdad)
        v.colorPixelFormat = .rgba16Float
        if let layer = v.layer as? CAMetalLayer {
            layer.wantsExtendedDynamicRangeContent = true
            layer.colorspace = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)
        }
        v.isPaused = true
        v.layer.contentsGravity = .resizeAspect      // al cambiar de tamaño (modo herramienta) la última imagen no se deforma
        v.enableSetNeedsDisplay = true
        v.backgroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.07, alpha: 1)
        return v
    }

    func updateUIView(_ v: MTKView, context: Context) {
        context.coordinator.image = image
        v.setNeedsDisplay()
    }

    final class Coordinator: NSObject, MTKViewDelegate {
        var image: CIImage?

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) { view.setNeedsDisplay() }

        func draw(in view: MTKView) {
            let engine = ImageEngine.shared
            guard let drawable = view.currentDrawable, let cb = engine.queue.makeCommandBuffer() else { return }
            let w = CGFloat(drawable.texture.width), h = CGFloat(drawable.texture.height)
            let bounds = CGRect(x: 0, y: 0, width: w, height: h)
            var out = CIImage(color: CIColor(red: 0.06, green: 0.06, blue: 0.07)).cropped(to: bounds)
            if let img = image {
                let e = img.extent
                let s = min(w / e.width, h / e.height)
                let fit = img
                    .transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY))
                    .transformed(by: CGAffineTransform(scaleX: s, y: s))
                    .transformed(by: CGAffineTransform(translationX: (w - e.width * s) / 2, y: (h - e.height * s) / 2))
                out = fit.composited(over: out)
            }
            let dest = CIRenderDestination(mtlTexture: drawable.texture, commandBuffer: cb)
            dest.colorSpace = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)
            dest.isFlipped = true
            _ = try? engine.context.startTask(toRender: out, to: dest)
            cb.present(drawable)
            cb.commit()
        }
    }
}
