class PollOptionModel {
  final int id;
  final int pollId;
  final String text;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;
  int voteCount; // Made mutable for UI updates
  double votePercentage; // Made mutable for UI updates

  PollOptionModel({
    required this.id,
    required this.pollId,
    required this.text,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
    required this.voteCount,
    required this.votePercentage,
  });

  factory PollOptionModel.fromJson(Map<String, dynamic> json) {
    return PollOptionModel(
      id: json['id'],
      pollId: json['poll_id'],
      text: json['text'],
      order: json['order'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      voteCount: json['vote_count'] ?? 0,
      votePercentage: json['vote_percentage'] != null ? json['vote_percentage'].toDouble() : 0.0,
    );
  }
}
