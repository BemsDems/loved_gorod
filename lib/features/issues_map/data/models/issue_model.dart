/// Чистый DTO для задачи на карте города.
/// Содержит только поля и конструктор.
/// Маппинг из Firestore и в Entity → [IssueMapper].
class IssueModel {
  final String id;
  final String title;
  final String description;
  final double lat;
  final double lng;
  final String status;

  const IssueModel({
    required this.id,
    required this.title,
    required this.description,
    required this.lat,
    required this.lng,
    required this.status,
  });
}
