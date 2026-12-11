/// Backend `billing_period` qiymatlari (`law/lib/services/plans.ts` `BILLING_PERIODS`).
enum BillingPeriod {
  monthly('monthly', 1),
  sixMonth('six_month', 6),
  yearly('yearly', 12),
  prepaidYearly('prepaid_yearly', 12);

  const BillingPeriod(this.wire, this.months);

  /// Backendga yuboriladigan qiymat.
  final String wire;

  /// Davr necha oy davom etadi.
  final int months;

  static BillingPeriod? fromWire(Object? value) {
    final s = value is String ? value.trim().toLowerCase() : '';
    for (final p in values) {
      if (p.wire == s) return p;
    }
    return null;
  }

  /// Berilgan qiymatlardan ma'lumlari, standart tartibda.
  static List<BillingPeriod> listFrom(Iterable<Object?> wires) {
    final set = wires.whereType<String>().map((w) => w.trim().toLowerCase()).toSet();
    return values.where((p) => set.contains(p.wire)).toList();
  }
}
