import UIKit

extension UIImage {
    static func verticallyConcatenate(images: [UIImage]) -> UIImage? {
        guard !images.isEmpty else { return nil }
        let totalWidth = images.map { $0.size.width }.max() ?? 0
        let totalHeight = images.reduce(0) { $0 + $1.size.height }
        let size = CGSize(width: totalWidth, height: totalHeight)
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let img = renderer.image { ctx in
            var y: CGFloat = 0
            for image in images {
                image.draw(in: CGRect(origin: CGPoint(x: 0, y: y), size: image.size))
                y += image.size.height
            }
        }
        return img
    }
}
