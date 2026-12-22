import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('catalogue bundle excludes inactive working and backup files', (
    tester,
  ) async {
    final manifest = await tester.runAsync(
      () => AssetManifest.loadFromAssetBundle(rootBundle),
    );

    expect(manifest, isNotNull);
    final catalogueAssets = manifest!
        .listAssets()
        .where((asset) => asset.startsWith('assets/data/'))
        .toList();

    expect(
      catalogueAssets,
      unorderedEquals(<String>[
        'assets/data/filament_catalog.csv',
        'assets/data/SPOOLMANDB_LICENSE.txt',
      ]),
    );

    final catalogue = await tester.runAsync(
      () => rootBundle.loadString('assets/data/filament_catalog.csv'),
    );
    expect(catalogue, isNotNull);
    expect(
      catalogue,
      startsWith('Brand;Material;Variant;Color;Hex;Density'),
    );
  });
}
