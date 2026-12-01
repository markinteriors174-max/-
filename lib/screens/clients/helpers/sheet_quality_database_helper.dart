class SheetQualitySpec {
  final String sheetName;
  final String width;
  final String length;
  final String thickness;
  final String fireResistance;
  final String moistureResistance;
  final String qualitySummary;
  final String companyWarranty;
  final bool isWaterproof;
  final bool isFireResistant;

  const SheetQualitySpec({
    required this.sheetName,
    required this.width,
    required this.length,
    required this.thickness,
    required this.fireResistance,
    required this.moistureResistance,
    required this.qualitySummary,
    required this.companyWarranty,
    this.isWaterproof = false,
    this.isFireResistant = true,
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
      moistureResistance: '15–20% Standard Humidity Resistance',
      qualitySummary: 'Smooth seamless joint finish, thermal & acoustic insulation, crack-free ceiling finish.',
      companyWarranty: '10 Years Manufacturer Warranty (Indoor Conditions)',
      isWaterproof: false,
      isFireResistant: true,
    ),
    'PVC Board': SheetQualitySpec(
      sheetName: 'PVC Board',
      width: '10 in (250 mm)',
      length: '10 Ft (3050 mm)',
      thickness: '8 mm',
      fireResistance: 'Self-extinguishing / Fire-retardant Grade B1',
      moistureResistance: '100% Waterproof & 100% Termite-proof',
      qualitySummary: 'Zero painting required, washable surface, ideal for bathrooms, sit-outs, and damp areas.',
      companyWarranty: '10–15 Years Manufacturer Warranty (Waterproof & Termite-proof)',
      isWaterproof: true,
      isFireResistant: true,
    ),
    'Grid Ceiling': SheetQualitySpec(
      sheetName: 'Grid Ceiling',
      width: '2 Ft (600 mm)',
      length: '2 Ft (600 mm)',
      thickness: '12 mm (0.30–0.40 mm GI T-Grid)',
      fireResistance: 'Fire-retardant / Non-combustible core',
      moistureResistance: '80–95% Humidity & Sag Resistance',
      qualitySummary: 'Modular demountable panels, easy AC/electrical maintenance access, clean commercial look.',
      companyWarranty: '5–10 Years Manufacturer Warranty (Tile & Grid System)',
      isWaterproof: false,
      isFireResistant: true,
    ),
    'Classic Arch': SheetQualitySpec(
      sheetName: 'Classic Arch',
      width: '4 Ft (1200 mm)',
      length: '6 Ft (1800 mm)',
      thickness: '12 mm',
      fireResistance: 'Non-combustible gypsum core',
      moistureResistance: '20% Indoor humidity resistance (interior dry areas)',
      qualitySummary: 'High-precision molded decorative arch & cove profile, seamless finish.',
      companyWarranty: 'As per Manufacturer / Standard Indoor Warranty',
      isWaterproof: false,
      isFireResistant: true,
    ),
    'Insu Board (Insulation Board)': SheetQualitySpec(
      sheetName: 'Insu Board (Insulation Board)',
      width: '2 Ft (600 mm)',
      length: '4 Ft (1200 mm)',
      thickness: '25 mm',
      fireResistance: 'Fire-retardant / Self-extinguishing closed-cell core',
      moistureResistance: '98–100% Waterproof (Closed-cell zero water absorption)',
      qualitySummary: 'High thermal heat-reduction insulation (reduces indoor heat by 4–6°C), lightweight & durable.',
      companyWarranty: '10–15 Years Manufacturer Warranty (Thermal Insulation Performance)',
      isWaterproof: true,
      isFireResistant: true,
    ),
    'Fiber Cement Board': SheetQualitySpec(
      sheetName: 'Fiber Cement Board',
      width: '4 Ft (1200 mm)',
      length: '6 Ft (1800 mm)',
      thickness: '6 mm',
      fireResistance: '100% Non-Combustible (Class A1, up to 2–4 hrs fire rating)',
      moistureResistance: '95–100% Weather & Water Resistant (exterior/interior)',
      qualitySummary: 'High impact strength, termite-proof, zero warping in extreme heat or rain.',
      companyWarranty: '15–25 Years Manufacturer Warranty (Weather, Fire & Termite)',
      isWaterproof: true,
      isFireResistant: true,
    ),
    'Mineral Fiber Board': SheetQualitySpec(
      sheetName: 'Mineral Fiber Board',
      width: '2 Ft (600 mm)',
      length: '2 Ft (600 mm)',
      thickness: '12 mm',
      fireResistance: 'Class A / Fire-rated (up to 60–120 min)',
      moistureResistance: '85–95% Relative Humidity (RH) sag resistance',
      qualitySummary: 'High acoustic sound absorption (NRC 0.55–0.70), thermal insulation, ideal for offices & halls.',
      companyWarranty: '10 Years Manufacturer Warranty (Sag & RH Resistance)',
      isWaterproof: false,
      isFireResistant: true,
    ),
    'Wooden Ceiling Panels': SheetQualitySpec(
      sheetName: 'Wooden Ceiling Panels',
      width: '1 Ft (300 mm)',
      length: '8 Ft (2440 mm)',
      thickness: '12 mm',
      fireResistance: 'Treated fire-retardant timber/MDF veneer coating',
      moistureResistance: '65–75% Moisture-resistant BWR/HDF core',
      qualitySummary: 'Natural warm wood grain aesthetics, acoustic warmth, premium finish.',
      companyWarranty: '5–10 Years Manufacturer Warranty (Interior BWR/HDF)',
      isWaterproof: false,
      isFireResistant: true,
    ),
    'Metal Ceiling Panels': SheetQualitySpec(
      sheetName: 'Metal Ceiling Panels',
      width: '2 Ft (600 mm)',
      length: '2 Ft (600 mm)',
      thickness: '0.60 mm GI / Aluminum',
      fireResistance: '100% Non-Combustible (Class A1)',
      moistureResistance: '100% Waterproof & anti-corrosive powder-coated finish',
      qualitySummary: 'Rust-free, zero sagging, long-life commercial & exterior durability.',
      companyWarranty: '15–20 Years Manufacturer Warranty (Anti-Corrosion Finish)',
      isWaterproof: true,
      isFireResistant: true,
    ),
    'Louvers (Decorative Panels)': SheetQualitySpec(
      sheetName: 'Louvers (Decorative Panels)',
      width: '6 in (150 mm)',
      length: '9.5 Ft (2900 mm)',
      thickness: '12 mm',
      fireResistance: 'Fire-retardant B1 polymer/wood composite',
      moistureResistance: '100% Waterproof & Termite-proof',
      qualitySummary: 'Rich 3D fluted wood/matte texture, zero maintenance, scratch-resistant decorative finish.',
      companyWarranty: '10–15 Years Manufacturer Warranty (Polymer Indoor Finish)',
      isWaterproof: true,
      isFireResistant: true,
    ),
    'Plywood': SheetQualitySpec(
      sheetName: 'Plywood',
      width: '4 Ft (1220 mm)',
      length: '8 Ft (2440 mm)',
      thickness: '12 mm Marine IS:710',
      fireResistance: 'Standard / Fire-retardant treated option',
      moistureResistance: '85–95% BWR / 100% Marine Grade (termite & borer treated)',
      qualitySummary: 'High screw-holding strength, zero bending, strong structural ceiling base.',
      companyWarranty: '10–25 Years Manufacturer Warranty (Marine / BWR Grade)',
      isWaterproof: true,
      isFireResistant: true,
    ),
    'WPC (Wood Plastic Composite)': SheetQualitySpec(
      sheetName: 'WPC (Wood Plastic Composite)',
      width: '6 in (150 mm)',
      length: '9.5 Ft (2900 mm)',
      thickness: '12 mm',
      fireResistance: 'Self-extinguishing / Fire-retardant Grade B1',
      moistureResistance: '100% Waterproof & 100% Termite/Borer-proof',
      qualitySummary: 'Eco-friendly wood-polymer blend, zero swelling or cracking in high humidity, weather-resistant.',
      companyWarranty: '15–20 Years Manufacturer Warranty (Waterproof & Termite Composite)',
      isWaterproof: true,
      isFireResistant: true,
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
      companyWarranty: '10 Years Manufacturer Warranty',
      isWaterproof: false,
      isFireResistant: true,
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

  static List<String> getAvailableWidths(String sheetName) {
    final s = sheetName.toLowerCase();
    if (s.contains('pvc')) {
      return ['10 in (250 mm)', '12 in (300 mm)', '8 in (200 mm)', '4 Ft (1200 mm)'];
    } else if (s.contains('grid') || s.contains('mineral') || s.contains('metal')) {
      return ['2 Ft (600 mm)', '1 Ft (300 mm)', '600 mm'];
    } else if (s.contains('louver') || s.contains('wpc')) {
      return ['6 in (150 mm)', '8 in (200 mm)', '12 in (300 mm)'];
    }
    return ['4 Ft (1200 mm)', '2 Ft (600 mm)', '3 Ft (900 mm)', '1.22 m'];
  }

  static List<String> getAvailableLengths(String sheetName) {
    final s = sheetName.toLowerCase();
    if (s.contains('pvc') || s.contains('louver') || s.contains('wpc')) {
      return ['10 Ft (3050 mm)', '9.5 Ft (2900 mm)', '8 Ft (2440 mm)', '12 Ft (3660 mm)'];
    } else if (s.contains('grid') || s.contains('mineral') || s.contains('metal')) {
      return ['2 Ft (600 mm)', '4 Ft (1200 mm)', '600 mm'];
    }
    return ['6 Ft (1800 mm)', '8 Ft (2440 mm)', '10 Ft (3050 mm)', '1.83 m'];
  }

  static List<String> getAvailableThicknesses(String sheetName) {
    final s = sheetName.toLowerCase();
    if (s.contains('insu')) {
      return ['25 mm', '20 mm', '30 mm', '40 mm', '50 mm'];
    } else if (s.contains('gypsum')) {
      return ['12.5 mm', '9.5 mm', '15 mm', '12 mm'];
    } else if (s.contains('pvc')) {
      return ['8 mm', '5 mm', '7 mm', '10 mm'];
    } else if (s.contains('fiber cement')) {
      return ['6 mm', '8 mm', '10 mm', '12 mm'];
    } else if (s.contains('plywood')) {
      return ['12 mm Marine IS:710', '6 mm BWR', '9 mm BWR', '16 mm', '18 mm'];
    } else if (s.contains('metal')) {
      return ['0.60 mm GI', '0.50 mm Aluminum', '0.70 mm Steel'];
    }
    return ['12 mm', '8 mm', '10 mm', '15 mm', '20 mm', '25 mm'];
  }
}
