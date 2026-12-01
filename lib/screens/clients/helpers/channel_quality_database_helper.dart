class ChannelQualitySpec {
  final String brandName;
  final String width;
  final String length;
  final String thickness;
  final bool isRustProof;
  final String antiRustStatus;
  final String brandQualitySummary;

  const ChannelQualitySpec({
    required this.brandName,
    required this.width,
    required this.length,
    required this.thickness,
    this.isRustProof = true,
    required this.antiRustStatus,
    required this.brandQualitySummary,
  });
}

class ChannelQualityDatabaseHelper {
  static const Map<String, ChannelQualitySpec> _specs = {
    'Gyproc': ChannelQualitySpec(
      brandName: 'Gyproc Ultra',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.50 mm (26 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'Saint-Gobain Gyproc Ultra high-tensile galvanized steel framing, zero bending/sagging, 100% anti-rust zinc coating.',
    ),
    'Jindal': ChannelQualitySpec(
      brandName: 'Jindal GI Channel',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.50 mm (26 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'Jindal heavy-galvanized anti-rust steel framing for maximum structural stability and humidity protection.',
    ),
    'Two Steel': ChannelQualitySpec(
      brandName: 'Two Steel Channel',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.45 mm (28 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'Two Steel precision GI section for heavy-duty ceiling framework and level support.',
    ),
    'JK': ChannelQualitySpec(
      brandName: 'JK Steel Channel',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.50 mm (26 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'JK galvanized steel channel engineered for anti-sagging structural framing.',
    ),
    'Expert': ChannelQualitySpec(
      brandName: 'Expert Channel',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.45 mm (28 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'Expert premium GI ceiling framing for durable, rust-resistant ceiling framework.',
    ),
    'PCM WAYANAD': ChannelQualitySpec(
      brandName: 'PCM WAYANAD Heavy Duty Framing',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.55 mm (24 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Premium Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'Certified PCM WAYANAD heavy-duty galvanized GI framing with 10-Year Structural Level & Rust-Proof Guarantee.',
    ),
    'Premium Ceiling Masters': ChannelQualitySpec(
      brandName: 'PCM Certified Frame',
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.55 mm (24 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Premium Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: 'PCM Certified High-Load Anti-Rust GI Framework for flawless architectural finish.',
    ),
  };

  static ChannelQualitySpec getSpecForBrand(String rawBrand) {
    if (rawBrand.isEmpty) return _specs['Gyproc']!;
    for (var key in _specs.keys) {
      if (rawBrand.toLowerCase().contains(key.toLowerCase()) || key.toLowerCase().contains(rawBrand.toLowerCase())) {
        return _specs[key]!;
      }
    }
    return ChannelQualitySpec(
      brandName: rawBrand,
      width: '80 mm',
      length: '12 Ft (3600 mm)',
      thickness: '0.50 mm (26 Gauge)',
      isRustProof: true,
      antiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      brandQualitySummary: '$rawBrand high-tensile galvanized steel, zero bending/sagging, anti-rust zinc coating, long-life ceiling framing support.',
    );
  }

  static List<String> getAvailableWidths() => ['80 mm', '45 mm', '50 mm', '25 mm'];
  static List<String> getAvailableLengths() => ['12 Ft (3600 mm)', '8 Ft (2440 mm)', '4 Ft (1200 mm)', '10 Ft (3050 mm)'];
  static List<String> getAvailableThicknesses() => ['0.50 mm (26 Gauge)', '0.45 mm (28 Gauge)', '0.55 mm (24 Gauge)', '0.60 mm (22 Gauge)'];
}
