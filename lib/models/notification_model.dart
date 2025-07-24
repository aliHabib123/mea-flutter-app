import 'package:hive/hive.dart';

part 'notification_model.g.dart';

@HiveType(typeId: 0)
class NotificationModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final DateTime receivedAt;

  @HiveField(4)
  bool isRead;
  
  @HiveField(5)
  final Map<String, dynamic>? payload;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.isRead = false,
    this.payload,
  });
  
  // Helper method to check if notification has mutual_id
  bool hasMutualId() {
    return payload != null && payload!.containsKey('mutual_id') && payload!['mutual_id'] != null;
  }
  
  // Helper method to get mutual_id from payload
  String? getMutualId() {
    if (hasMutualId()) {
      return payload!['mutual_id'];
    }
    return null;
  }
}
