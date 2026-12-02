import 'database.dart';
import 'models.dart';

class BundleRepository {
  static Future<int> add({
    required String carrier,
    required int simSlot,
    required int totalBytes,
    int? validityDays,
    String source = 'manual',
    String? rawSms,
  }) {
    final now = DateTime.now();
    final expiry =
        validityDays == null ? null : now.add(Duration(days: validityDays));
    return AppDatabase.instance.insertBundle({
      'carrier': carrier,
      'sim_slot': simSlot,
      'total_bytes': totalBytes,
      'start_at': now.millisecondsSinceEpoch,
      'expiry_at': expiry?.millisecondsSinceEpoch,
      'source': source,
      'status': 'active',
      'raw_sms': rawSms,
    });
  }

  /// Active bundles. Bundles past their expiry date are closed automatically.
  static Future<List<Bundle>> active() async {
    final all = (await AppDatabase.instance.activeBundles())
        .map(Bundle.fromMap)
        .toList();
    final now = DateTime.now();
    final result = <Bundle>[];
    for (final b in all) {
      if (b.expiryAt != null && b.expiryAt!.isBefore(now)) {
        await finish(b.id);
      } else {
        result.add(b);
      }
    }
    return result;
  }

  static Future<void> finish(int id) async {
    final d = await AppDatabase.instance.db;
    await d.update('bundles', {'status': 'finished'},
        where: 'id = ?', whereArgs: [id]);
  }
}
