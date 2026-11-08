
class SpoolImageResolver {
  const SpoolImageResolver._();

  static const String fallback = 'assets/images/spool_base.png';

  static const Map<String, String> _images = {
    'PLA': 'spool_pla.png',
    'PETG': 'spool_petg.png',
    'ABS': 'spool_abs.png',
    'ASA': 'spool_asa.png',
    'TPU': 'spool_tpu.png',
    'HIPS': 'spool_hips.png',
    'CPE': 'spool_cpe.png',
    'TPC': 'spool_tpc.png',
    'TPE': 'spool_tpe.png',
    'PVB': 'spool_pvb.png',
    'PVA': 'spool_pva.png',
    'PMMA': 'spool_pmma.png',
    'CARBON': 'spool_carbon.png',
    'PC': 'spool_pc.png',
    'PA': 'spool_pa.png',
    'PP': 'spool_pp.png',
    'PCTG': 'spool_pctg.png',
    'PEI': 'spool_pei.png',
    'WOOD': 'spool_wood.png',
    'PAHT': 'spool_paht.png',
    'PET': 'spool_pet.png',
    'PPA': 'spool_ppa.png',
    'PPS': 'spool_pps.png',
    'PHA': 'spool_pha.png',
    'PEBA': 'spool_peba.png',
    'PC-PBT': 'spool_pc_pbt.png',
    'BVOH': 'spool_bvoh.png',
    'PC-ABS': 'spool_pc_abs.png',
    'SMP': 'spool_smp.png',
    'COPA': 'spool_copa.png',
  };

  static String resolve(String material) {
    final normalized = material
        .trim()
        .toUpperCase()
        .replaceAll('_', '-')
        .replaceAll(RegExp(r'\s+'), '');

    if (normalized.isEmpty) {
      return fallback;
    }

    if (normalized.contains('RIFD')) {
      return 'assets/images/spool_pla.png';
    }

    final exact = _images[normalized];
    if (exact != null) {
      return 'assets/images/$exact';
    }

    // Bei zusammengesetzten Materialnamen immer die längsten
    // Bezeichnungen zuerst prüfen.
    final names = _images.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final name in names) {
      if (normalized.contains(name)) {
        return 'assets/images/${_images[name]}';
      }
    }

    return fallback;
  }
}
