import 'package:equatable/equatable.dart';

/// 工程师在“出发前确认携带零件”弹窗中的本地草稿。
///
/// 只保存已确认的 partId，不保存价格/客户等敏感数据；
/// fingerprint 用来判断工单零件是否在草稿创建后被 Web 修改。
class PartsChecklistDraft extends Equatable {
  const PartsChecklistDraft({
    required this.userId,
    required this.orderId,
    required this.confirmedPartIds,
    required this.fingerprint,
    required this.updatedAt,
  });

  final String userId;
  final String orderId;
  final Set<String> confirmedPartIds;
  final String fingerprint;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'version': 1,
    'userId': userId,
    'orderId': orderId,
    'confirmedPartIds': confirmedPartIds.toList()..sort(),
    'fingerprint': fingerprint,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  static PartsChecklistDraft? fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final orderId = json['orderId'];
    final fingerprint = json['fingerprint'];
    final updatedAt = json['updatedAt'];
    final ids = json['confirmedPartIds'];
    if (userId is! String ||
        orderId is! String ||
        fingerprint is! String ||
        updatedAt is! String ||
        ids is! List) {
      return null;
    }
    final parsed = DateTime.tryParse(updatedAt);
    if (parsed == null) return null;
    return PartsChecklistDraft(
      userId: userId,
      orderId: orderId,
      confirmedPartIds: Set.unmodifiable(ids.whereType<String>()),
      fingerprint: fingerprint,
      updatedAt: parsed,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    orderId,
    confirmedPartIds,
    fingerprint,
    updatedAt,
  ];
}
