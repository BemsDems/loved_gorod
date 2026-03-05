/// Сущность задачи/проблемы на карте города.
class IssueEntity {
  final String id;
  final String title;
  final String description;
  final double lat;
  final double lng;
  final String status;

  const IssueEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.lat,
    required this.lng,
    required this.status,
  });
}
