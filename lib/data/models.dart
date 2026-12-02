class SimInfo {
  final int slot;
  final int subId;
  final String carrier;
  final String name;

  const SimInfo({
    required this.slot,
    required this.subId,
    required this.carrier,
    required this.name,
  });

  factory SimInfo.fromMap(Map<dynamic, dynamic> m) => SimInfo(
        slot: (m['slot'] as num?)?.toInt() ?? 0,
        subId: (m['subId'] as num?)?.toInt() ?? -1,
        carrier: (m['carrier'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
      );

  String get label =>
      'SIM ${slot + 1}${carrier.isNotEmpty ? ' · $carrier' : ''}';
}

class Bundle {
  final int id;
  final String carrier;
  final int simSlot;
  final int totalBytes;
  final DateTime startAt;
  final DateTime? expiryAt;
  final String source;
  final String status;

  const Bundle({
    required this.id,
    required this.carrier,
    required this.simSlot,
    required this.totalBytes,
    required this.startAt,
    required this.expiryAt,
    required this.source,
    required this.status,
  });

  factory Bundle.fromMap(Map<String, Object?> m) => Bundle(
        id: m['id'] as int,
        carrier: m['carrier'] as String,
        simSlot: m['sim_slot'] as int,
        totalBytes: m['total_bytes'] as int,
        startAt: DateTime.fromMillisecondsSinceEpoch(m['start_at'] as int),
        expiryAt: m['expiry_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['expiry_at'] as int),
        source: m['source'] as String,
        status: m['status'] as String,
      );
}

/// 1 GB = 1024 MB, which is how Nigerian carriers count bundles.
String formatBytes(int bytes) {
  const mb = 1024 * 1024;
  const gb = 1024 * mb;
  if (bytes >= gb) {
    return '${(bytes / gb).toStringAsFixed(bytes % gb == 0 ? 0 : 2)} GB';
  }
  return '${(bytes / mb).toStringAsFixed(bytes % mb == 0 ? 0 : 1)} MB';
}
