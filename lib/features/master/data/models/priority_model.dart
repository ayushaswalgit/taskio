import '../../domain/entities/priority_entity.dart';

class PriorityModel {
  const PriorityModel({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory PriorityModel.fromJson(Map<String, dynamic> json) {
    return PriorityModel(
      id: json['id'] as int,
      name: (json['name'] ?? '').toString(),
    );
  }

  PriorityEntity toEntity() {
    return PriorityEntity(
      id: id,
      name: name,
    );
  }
}