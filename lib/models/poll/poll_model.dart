import 'package:mea_mobile/models/poll/poll_option_model.dart';

class PollModel {
  final int id;
  final String question;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final bool showResults;
  final int priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int totalVotes;
  final List<PollOptionModel> options;
  final bool userHasVoted;
  final int? userSelectedOptionId;

  PollModel({
    required this.id,
    required this.question,
    this.description,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.showResults,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.totalVotes,
    required this.options,
    required this.userHasVoted,
    required this.userSelectedOptionId,
  });

  factory PollModel.fromJson(Map<String, dynamic> json) {
    List<PollOptionModel> options = [];
    if (json['options'] != null) {
      options = List<PollOptionModel>.from(
        json['options'].map((option) => PollOptionModel.fromJson(option)),
      );
    }

    return PollModel(
      id: json['id'],
      question: json['question'],
      description: json['description'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      isActive: json['is_active'],
      showResults: json['show_results'],
      priority: json['priority'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      totalVotes: json['total_votes'] ?? 0, // Default to 0 if not provided
      options: options,
      userHasVoted: json['user_has_voted'] ?? false,
      userSelectedOptionId: json['user_selected_option_id'],
    );
  }
}

class PollPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final List<PollModel> polls;

  PollPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.polls,
  });

  factory PollPagination.fromJson(Map<String, dynamic> json) {
    // Handle the nested structure with 'success' and 'data' keys
    final dataMap = json['success'] != null && json['data'] != null
        ? json['data'] as Map<String, dynamic>
        : json;
    
    List<PollModel> polls = [];
    if (dataMap['data'] != null) {
      polls = List<PollModel>.from(
        dataMap['data'].map((poll) => PollModel.fromJson(poll)),
      );
    }

    return PollPagination(
      currentPage: dataMap['current_page'],
      lastPage: dataMap['last_page'],
      perPage: dataMap['per_page'],
      total: dataMap['total'],
      polls: polls,
    );
  }
}
