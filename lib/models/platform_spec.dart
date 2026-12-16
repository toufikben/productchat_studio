/// The image rules of the marketplaces sellers actually publish to.
///
/// The pipeline used to check every image against a placeholder spec called
/// "Catalog", so the answer was true of nothing in particular. These are the
/// real rules, kept here so the check can name the marketplace it is judging
/// for and the advice can be specific ("Amazon" rather than "the platform").
///
/// Values are the documented *minimums*; the recommended size is what a listing
/// should aim for, and the two differ enough to matter - an image that passes at
/// 1000px still looks soft next to one at 2000px.
class PlatformSpec {
  final String name;
  final int minSize;
  final int recommendedSize;
  final bool squareOnly;

  /// Required background, as `#RRGGBB`. White for every catalogue here.
  final String bgHex;

  /// The format the marketplace accepts by preference.
  final String format;

  /// How much of the frame the product should fill, as a fraction.
  ///
  /// Amazon's own guidance asks for at least 85%; photography sites say 85-95%.
  final double minCoverage;

  /// The largest file the marketplace accepts, in megabytes.
  final int maxFileMb;

  const PlatformSpec(
    this.name,
    this.minSize, {
    int? recommendedSize,
    this.squareOnly = false,
    this.bgHex = '#FFFFFF',
    this.format = 'jpg',
    this.minCoverage = 0.85,
    this.maxFileMb = 10,
  })  : recommendedSize = recommendedSize ?? minSize,
        assert(minSize > 0, 'A marketplace cannot accept a zero-pixel image'),
        assert(minCoverage > 0 && minCoverage <= 1, 'Coverage is a fraction');

  /// Amazon: 1000px minimum on the longest side, 1600px recommended for zoom,
  /// pure white background, product at 85% of the frame.
  static const amazon = PlatformSpec(
    'Amazon',
    1000,
    recommendedSize: 2000,
    bgHex: '#FFFFFF',
    minCoverage: 0.85,
  );

  /// eBay: square preferred, 500px minimum, 1600px recommended.
  static const ebay = PlatformSpec(
    'eBay',
    500,
    recommendedSize: 1600,
    squareOnly: true,
    minCoverage: 0.80,
  );

  /// Etsy: 570px minimum on the short side, 2000px recommended for zoom.
  static const etsy = PlatformSpec(
    'Etsy',
    570,
    recommendedSize: 2000,
    minCoverage: 0.75,
  );

  /// Shopify themes render square crops, so square is what a listing wants.
  static const shopify = PlatformSpec(
    'Shopify',
    800,
    recommendedSize: 2048,
    squareOnly: true,
    minCoverage: 0.80,
    maxFileMb: 20,
  );

  /// Walmart: 1000px minimum, 2200px recommended.
  static const walmart = PlatformSpec(
    'Walmart',
    1000,
    recommendedSize: 2200,
    minCoverage: 0.85,
  );

  /// Everything a seller might publish to, in the order the UI offers it.
  static const all = <PlatformSpec>[amazon, ebay, etsy, shopify, walmart];

  /// Look a spec up by name, falling back to Amazon.
  ///
  /// The fallback is Amazon because it has the strictest rules of the five: an
  /// image that satisfies Amazon satisfies the rest on size and background, and
  /// the failure mode of a wrong fallback should be "asked to do more", not
  /// "shipped an image eBay rejects".
  static PlatformSpec byName(String? name) {
    if (name == null) return amazon;
    for (final spec in all) {
      if (spec.name.toLowerCase() == name.toLowerCase()) return spec;
    }
    return amazon;
  }
}
