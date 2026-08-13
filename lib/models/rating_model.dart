import 'package:json_annotation/json_annotation.dart';

part 'rating_model.g.dart';

@JsonSerializable()
class RatingModel {
  final String id;
  final String rideId;
  final String raterId;
  final String rateeId;
  final double rating;
  final String? comment;
  final DateTime createdAt;
  
  RatingModel({
    required this.id,
    required this.rideId,
    required this.raterId,
    required this.rateeId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });
  
  factory RatingModel.fromJson(Map<String, dynamic> json) => _$RatingModelFromJson(json);
  Map<String, dynamic> toJson() => _$RatingModelToJson(this);
}
