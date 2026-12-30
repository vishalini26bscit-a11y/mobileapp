enum RoofMaterial {
  metal(
    id: 'metal',
    label: 'Metal Sheet',
    runoffCoefficient: 0.90,
    description: 'Smooth corrugated metal or standing seam roof (highest yield).',
  ),
  tile(
    id: 'tile',
    label: 'Clay / Concrete Tile',
    runoffCoefficient: 0.85,
    description: 'Glazed or concrete tiles with minimal absorption.',
  ),
  concrete(
    id: 'concrete',
    label: 'Flat Concrete',
    runoffCoefficient: 0.80,
    description: 'Reinforced flat terrace slab with good drainage slope.',
  ),
  asphalt(
    id: 'asphalt',
    label: 'Asphalt Shingle',
    runoffCoefficient: 0.75,
    description: 'Standard textured shingles with moderate retention loss.',
  );

  const RoofMaterial({
    required this.id,
    required this.label,
    required this.runoffCoefficient,
    required this.description,
  });

  final String id;
  final String label;
  final double runoffCoefficient;
  final String description;

  static RoofMaterial fromId(String id) {
    return RoofMaterial.values.firstWhere(
      (m) => m.id == id,
      orElse: () => RoofMaterial.metal,
    );
  }
}
