enum UnitFamily { pieces, volume, weight, length, custom }

class UnitDef {
  final String code; // e.g. 'ml'
  final String label; // e.g. 'Milliliters (ml)'
  final UnitFamily family;
  final double factorToBase; // multiply by this to get the family's base unit

  const UnitDef(this.code, this.label, this.family, this.factorToBase);
}

class Units {
  static const List<UnitDef> standard = [
    UnitDef('pcs', 'Pieces (pcs)', UnitFamily.pieces, 1),

    UnitDef('ml', 'Milliliters (ml)', UnitFamily.volume, 1),
    UnitDef('l', 'Liters (l)', UnitFamily.volume, 1000),
    UnitDef('fl_oz', 'Fluid ounces (fl oz)', UnitFamily.volume, 29.5735),
    UnitDef('gal', 'Gallons (gal)', UnitFamily.volume, 3785.41),

    UnitDef('g', 'Grams (g)', UnitFamily.weight, 1),
    UnitDef('kg', 'Kilograms (kg)', UnitFamily.weight, 1000),
    UnitDef('oz', 'Ounces (oz)', UnitFamily.weight, 28.3495),
    UnitDef('lb', 'Pounds (lb)', UnitFamily.weight, 453.592),

    UnitDef('mm', 'Millimeters (mm)', UnitFamily.length, 1),
    UnitDef('cm', 'Centimeters (cm)', UnitFamily.length, 10),
    UnitDef('m', 'Meters (m)', UnitFamily.length, 1000),
    UnitDef('in', 'Inches (in)', UnitFamily.length, 25.4),
  ];

  static UnitDef? find(String code) {
    for (final u in standard) {
      if (u.code == code) return u;
    }
    return null;
  }

  static List<UnitDef> siblings(String code) {
    final def = find(code);
    if (def == null || def.family == UnitFamily.pieces) return [];
    return standard.where((u) => u.family == def.family && u.code != code).toList();
  }

  static double? convert(double value, String fromCode, String toCode) {
    final from = find(fromCode);
    final to = find(toCode);
    if (from == null || to == null) return null;
    if (from.family != to.family || from.family == UnitFamily.pieces) return null;
    final base = value * from.factorToBase;
    return base / to.factorToBase;
  }
}
