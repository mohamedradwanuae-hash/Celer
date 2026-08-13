import 'package:json_annotation/json_annotation.dart';

part 'payment_model.g.dart';

enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  refunded,
}

@JsonSerializable()
class PaymentModel {
  final String id;
  final String rideId;
  final String userId;
  final double amount;
  final PaymentMethod paymentMethod;
  final PaymentStatus status;
  final String? stripePaymentIntentId;
  final String? transactionId;
  final DateTime createdAt;
  final DateTime? processedAt;
  final String? failureReason;
  final String? receiptUrl;
  
  PaymentModel({
    required this.id,
    required this.rideId,
    required this.userId,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    this.stripePaymentIntentId,
    this.transactionId,
    required this.createdAt,
    this.processedAt,
    this.failureReason,
    this.receiptUrl,
  });
  
  factory PaymentModel.fromJson(Map<String, dynamic> json) => _$PaymentModelFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentModelToJson(this);
  
  bool get isCompleted => status == PaymentStatus.completed;
  bool get isPending => status == PaymentStatus.pending;
  bool get isFailed => status == PaymentStatus.failed;
  
  PaymentModel copyWith({
    String? id,
    String? rideId,
    String? userId,
    double? amount,
    PaymentMethod? paymentMethod,
    PaymentStatus? status,
    String? stripePaymentIntentId,
    String? transactionId,
    DateTime? createdAt,
    DateTime? processedAt,
    String? failureReason,
    String? receiptUrl,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      rideId: rideId ?? this.rideId,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      stripePaymentIntentId: stripePaymentIntentId ?? this.stripePaymentIntentId,
      transactionId: transactionId ?? this.transactionId,
      createdAt: createdAt ?? this.createdAt,
      processedAt: processedAt ?? this.processedAt,
      failureReason: failureReason ?? this.failureReason,
      receiptUrl: receiptUrl ?? this.receiptUrl,
    );
  }
}

enum PaymentMethod { card, cash }

extension PaymentMethodExtension on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.card:
        return 'Credit/Debit Card';
      case PaymentMethod.cash:
        return 'Cash';
    }
  }
}
