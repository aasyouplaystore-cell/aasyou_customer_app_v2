/// Canonical image shapes, mirroring the backend's `config/image-ratios.php`.
///
/// These are the ratios the seller is actually cropped to at upload, so a
/// frame built from them holds the artwork exactly: no grey bars, and nothing
/// cropped off a correctly-uploaded image. Hard-coding a pixel height instead
/// (the old `height: 120`) silently produces a different ratio on every screen
/// width, which is how store banners ended up as narrow islands floating in
/// grey strips across four different screens.
///
/// Keep in sync with `aasyou-backend-admin-seller/config/image-ratios.php`.
class ImageAspects {
  const ImageAspects._();

  /// `store_banner` — the seller form recommends 1200 x 600 and the crop tool
  /// hands back exactly this shape.
  static const double storeBanner = 2.0;
}
