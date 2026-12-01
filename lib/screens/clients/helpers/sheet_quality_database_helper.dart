class SheetQualitySpec {
  final String sheetName;
  final String width;
  final String length;
  final String thickness;
  final String fireResistance;
  final String moistureResistance;
  final String qualitySummary;

  const SheetQualitySpec({
    required this.sheetName,
    required this.width,
    required this.length,
    required this.thickness,
    required this.fireResistance,
    required this.moistureResistance,
    required this.qualitySummary,
  });
}

class SheetQualityDatabaseHelper {
  static const Map<String, SheetQualitySpec> _specs = {
    'Gypsum Board': SheetQualitySpec(
      sheetName: 'Gypsum Board',
      width: '4 Ft (1200 mm)',
      length: '6 Ft (1800 mm)',
      thickness: '12.5 mm',
      fireResistance: 'Class A / Non-combustible core (30–60 min fire rating)',
      moistureResistance: '15–20% Standard (MR Green Board variant up to 85%)',
      qualitySummary: 'Smooth seamless joint finish, thermal & acoustic insulation, crack-free ceiling finish.',
    ),
    'PVC Board': SheetQualitySpec(
      sheetName: 'PVC Board',
      width: '10 in (250 mm)',
      length: '10 Ft (3050 mm)',
      thickness: '8 mm',
      fireResistance: 'Self-extinguishing / Fire-retardant Grade B1',
      moistureResistance: '100% Waterproof & 100% Termite-proof',
      qualitySummary: 'Zero painting required, washable surface, ideal for bathrooms, sit-outs, and damp areas.',
    ),
    'Grid Ceiling': SheetQualitySpec(
      sheetName: 'Grid Ceiling',
      width: '2 Ft (600 mm)',
      length: '2 Ft (600 mm)',
      thickness: '12 mm (0.30–0.40 mm GI T-Grid)',
      fireResistance: 'Fire-retardant / Non-combustible core',
      moistureResistance: '80–95% Humidity & Sag Resistance',
      qualitySummary: 'Modular demountable panels, easy AC/electrical maintenance access, clean commercial look.',
    ),
    'Classic Arch': SheetQualitySpec(
      sheetName: 'Classic Arch',
      width: '4 Ft (1200 mm)',
      length: '6 Ft (1800 mm)',
      thickness: '12 mm',
      fireResistance: 'Non-combustible gypsum core',
      moistureResistance: '20% Indoor humidity resistance (interior dry areas)',
      qualitySummary: 'High-precision molded decorative arch & cove profile, seamless finish.',
    ),
    'Insu Board (Insulation Board)': SheetQualitySpec(
      sheetName: 'Insu Board (Insulation Board)',
      width: '2 Ft (600 mm)',
      length: '4 Ft (1200 mm)',
      thickness: '25 mm',
      fireResistance: 'Fire-retardant / Self-extinguishing closed-cell core',
      moistureResistance: '98–100% Waterproof (Closed-cell zero water absorption)',
      qualitySummary: 'High thermal heat-reduction insulation (reduces indoor heat by 4–6°C), lightweight & durable.',
    ),
    'Fiber Cement Board': SheetQualitySpec(
      sheetName: 'Fiber Cement Board',
      width: '4 Ft (1200 mm)',
      length: '6 Ft (1800 mm)',
      thickness: '6 mm',
      fireResistance: '100% Non-Combustible (Class A1, up to 2–4 hrs fire rating)',
      moistureResistance: '95–100% Weather & Water Resistant (exterior/interior)',
      qualitySummary: 'High impact strength, termite-proof, zero warping in extreme heat or rain.',
    ),
    'Mineral Fiber Board': SheetQualitySpec(
      sheetName: 'Mineral Fiber Board',
      width: '2 Ft (600 mm)',
      length: '2 Ft (600 mm)',
      thickness: '12 mm',
      fireResistance: 'Class A / Fire-rated (up to 60–120 min)',
      moistureResistance: '85–95% Relative Humidity (RH) sag resistance',
      qualitySummary: 'High acoustic sound absorption (NRC 0.55–0.70), thermal insulation, ideal for offices & halls.',
    ),
    'Wooden Ceiling Panels': SheetQualitySpec(
      sheetName: 'Wooden Ceiling Panels',
      width: '1 Ft (300 mm)',
      length: '8 Ft (2440 mm)',
      thickness: '12 mm',
      fireResistance: 'Treated fire-retardant timber/MDF veneer coating',
      moistureResistance: '65–75% Moisture-resistant BWR/HDF core',
      qualitySummary: 'Natural warm wood grain aesthetics, acoustic warmth, premium finish.',
    ),
    'Metal Ceiling Panels': SheetQualitySpec(
      sheetName: 'Metal Ceiling Panels',
      width: '2 Ft (600 mm)',
      length: '2 Ft (600 mm)',
      thickness: '0.60 mm GI / Aluminum',
      fireResistance: '100% Non-Combustible (Class A1)',
      moistureResistance: '100% Waterproof & anti-corrosive powder-coated finish',
      qualitySummary: 'Rust-free, zero sagging, long-life commercial & exterior durability.',
    ),
    'Louvers (Decorative Panels)': SheetQualitySpec(
      sheetName: 'Louvers (Decorative Panels)',
      width: '6 in (150 mm)',
      length: '9.5 Ft (2900 mm)',
      thickness: '12 mm',
      fireResistance: 'Fire-retardant B1 polymer/wood composite',
      moistureResistance: '100% Waterproof & Termite-proof',
      qualitySummary: 'Rich 3D fluted wood/matte texture, zero maintenance, scratch-resistant decorative finish.',
    ),
    'Plywood': SheetQualitySpec(
      sheetName: 'Plywood',
      width: '4 Ft (1220 mm)',
      length: '8 Ft (2440 mm)',
      thickness: '12 mm Marine IS:710',
      fireResistance: 'Standard / Fire-retardant treated option',
      moistureResistance: '85–95% BWR / 100% Marine Grade (termite & borer treated)',
      qualitySummary: 'High screw-holding strength, zero bending, strong structural ceiling base.',
    ),
    'WPC (Wood Plastic Composite)': SheetQualitySpec(
      sheetName: 'WPC (Wood Plastic Composite)',
      width: '6 in (150 mm)',
      length: '9.5 Ft (2900 mm)',
      thickness: '12 mm',
      fireResistance: 'Self-extinguishing / Fire-retardant Grade B1',
      moistureResistance: '100% Waterproof & 100% Termite/Borer-proof',
      qualitySummary: 'Eco-friendly wood-polymer blend, zero swelling or cracking in high humidity, weather-resistant.',
    ),
  };

  static SheetQualitySpec getSpecForSheet(String rawName) {
    if (rawName.isEmpty) return _specs['Gypsum Board']!;
    for (var key in _specs.keys) {
      if (rawName.toLowerCase().contains(key.toLowerCase()) || key.toLowerCase().contains(rawName.toLowerCase())) {
        return _specs[key]!;
      }
    }
    return SheetQualitySpec(
      sheetName: rawName,
      width: '4 Ft',
      length: '6 Ft',
      thickness: '12 mm',
      fireResistance: 'Class A Fire-rated core',
      moistureResistance: 'High moisture resistance',
      qualitySummary: 'Premium quality ceiling board, smooth finish & thermal insulation.',
    );
  }

  static String enrichBrandQuality(String brandName, String baseSummary) {
    if (brandName.isEmpty) return '$baseSummary [Certified Installation & QA by PCM WAYANAD]';
    final b = brandName.toLowerCase();
    if (b.contains('pcm') || b.contains('premium ceiling masters')) {
      return '$baseSummary [Certified Premium Installation & 10-Year Quality Assurance by PCM WAYANAD]';
    } else if (b.contains('fire')) {
      return '$baseSummary [Enhanced Fire-Shield Rating by $brandName]';
    } else if (b.contains('mr') || b.contains('shera') || b.contains('everest') || b.contains('hilux') || b.contains('v-board')) {
      return '$baseSummary [High Moisture & All-Weather Resistance by $brandName]';
    } else if (b.contains('gyproc')) {
      return '$baseSummary [Saint-Gobain Gyproc Certified Genuine Material & Smooth Finish]';
    } else {
      return '$baseSummary [Genuine Quality Assured by $brandName]';
    }
  }
}
