
class SurahLog {
  final int id;
  final int targetId;
  final String title;
  final String? notes;
  final String? imageUrl;
  final int? lastVerse;
  final String readingDate;

  SurahLog({
    required this.id,
    required this.targetId,
    required this.title,
    this.notes,
    this.imageUrl,
    this.lastVerse,
    required this.readingDate,
  });

  factory SurahLog.fromJson(Map<String, dynamic> json) {
    return SurahLog(
      id: json['id'],
      targetId: json['target_id'],
      title: json['title'],
      notes: json['notes'],
      imageUrl: json['image_url'],
      lastVerse: json['last_verse'],
      readingDate: json['reading_date'],
    );
  }
}
