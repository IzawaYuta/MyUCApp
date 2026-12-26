
import UIKit

// MARK: - お薬の画像の変換

/// 選んだ画像を、保存用に、小さい JPEG のデータにします。
/// 選んだ時点で1回だけ変換して、そのデータを保存します。
/// 保存のたびに作り直さないので、何度編集しても、画質が落ちません。
enum MedicationImageProcessor {

    /// 長いほうの辺の、最大のピクセル数
    static let maxLength: CGFloat = 1024

    /// JPEG の品質(0〜1)
    static let jpegQuality: CGFloat = 0.8

    /// 画像のデータから、縮小した JPEG のデータを作る。画像として読めないときは nil。
    static func makeJPEGData(from data: Data) -> Data? {

        guard let image = UIImage(data: data) else { return nil }

        let size = image.size
        let longest = max(size.width, size.height)

        guard longest > 0 else { return nil }

        // 最大より小さい画像は、大きくしない
        let scale = min(1, maxLength / longest)
        let newSize = CGSize(
            width: (size.width * scale).rounded(),
            height: (size.height * scale).rounded()
        )

        // 画面の倍率(@2x など)ではなく、ピクセル数のとおりにする
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        let resized = UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }

        return resized.jpegData(compressionQuality: jpegQuality)
    }
}
