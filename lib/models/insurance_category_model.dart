class InsuranceCategoryModel {
  final int id;
  final String name;

  InsuranceCategoryModel({
    required this.id,
    required this.name,
  });

  factory InsuranceCategoryModel.fromJson(Map<String, dynamic> json) {
    return InsuranceCategoryModel(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
