import 'package:json_annotation/json_annotation.dart';

part 'chat_message_model.g.dart';

@JsonSerializable()
class ChatMessageModel {
  final String id;
  final String rideId;
  final String senderId;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  
  ChatMessageModel({
    required this.id,
    required this.rideId,
    required this.senderId,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });
  
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) => _$ChatMessageModelFromJson(json);
  Map<String, dynamic> toJson() => _$ChatMessageModelToJson(this);
}
