/// Xizmat qo'shish/tahrirlash tanasi (web `bodyOf`). Narx — butun so'm.
class ServiceInput {
  const ServiceInput({
    required this.serviceId,
    required this.selectedPrice,
    required this.experienceNote,
    required this.status,
  });

  final String serviceId;
  final int selectedPrice;

  /// Ko'pi bilan 2000 belgi.
  final String experienceNote;
  final String status;

  static const noteMax = 2000;

  Map<String, dynamic> toJson() {
    final note = experienceNote.trim();
    return {
      'selected_price': selectedPrice < 0 ? 0 : selectedPrice,
      'experience_note': note.length > noteMax ? note.substring(0, noteMax) : note,
      'status': status,
    };
  }
}
