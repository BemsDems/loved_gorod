import 'package:equatable/equatable.dart';

/// DTO обращения — для Firebase Realtime Database.
class IssueModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String address;
  final String? imageUrl;
  final double latitude;
  final double longitude;
  final int createdAt; // Unix timestamp (milliseconds)
  final String status;
  final List<String> voters;
  final String authorId;

  const IssueModel({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.status = 'newIssue',
    this.voters = const [],
    required this.authorId,
  });

  factory IssueModel.fromJson(String id, Map<dynamic, dynamic> json) {
    return IssueModel(
      id: id,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      address: json['address'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['createdAt'] as int? ?? 0,
      status: json['status'] as String? ?? 'newIssue',
      voters: (json['voters'] as Map<dynamic, dynamic>?)?.keys.map((e) => e.toString()).toList() ?? [],
      authorId: json['authorId'] as String? ?? '',
    );
  }

  int get votes => voters.length;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'address': address,
        'imageUrl': imageUrl,
        'latitude': latitude,
        'longitude': longitude,
        'createdAt': createdAt,
        'status': status,
        'voters': { for (var v in voters) v: true },
        'authorId': authorId,
      };

  @override
  List<Object?> get props => [id, status, voters];
}
