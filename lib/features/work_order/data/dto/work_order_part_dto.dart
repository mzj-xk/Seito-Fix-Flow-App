import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_part.dart';

class WorkOrderPartDto {
  const WorkOrderPartDto({
    required this.partId,
    required this.partNo,
    required this.nameEn,
    required this.nameZhCn,
    required this.nameZhTw,
    required this.quantity,
    required this.unit,
    required this.unitPriceHkd,
    required this.unitPriceCny,
    required this.lineTotalHkd,
    required this.lineTotalCny,
  });

  factory WorkOrderPartDto.fromJson(Map<String, dynamic> json) {
    final partId = json['partId'];
    final quantity = json['quantity'];
    if (partId is! String || quantity is! int) {
      throw const FormatException('Malformed work order part');
    }
    return WorkOrderPartDto(
      partId: partId,
      partNo: json['partNo'] is String ? json['partNo'] as String : '',
      nameEn: json['nameEn'] is String ? json['nameEn'] as String : '',
      nameZhCn: json['nameZhCn'] is String ? json['nameZhCn'] as String : '',
      nameZhTw: json['nameZhTw'] is String ? json['nameZhTw'] as String : '',
      quantity: quantity,
      unit: json['unit'] is String ? json['unit'] as String : 'pcs',
      unitPriceHkd: (json['unitPriceHkd'] as num?)?.toDouble() ?? 0,
      unitPriceCny: (json['unitPriceCny'] as num?)?.toDouble() ?? 0,
      lineTotalHkd: (json['lineTotalHkd'] as num?)?.toDouble() ?? 0,
      lineTotalCny: (json['lineTotalCny'] as num?)?.toDouble() ?? 0,
    );
  }

  final String partId;
  final String partNo;
  final String nameEn;
  final String nameZhCn;
  final String nameZhTw;
  final int quantity;
  final String unit;
  final double unitPriceHkd;
  final double unitPriceCny;
  final double lineTotalHkd;
  final double lineTotalCny;

  WorkOrderPart toEntity() => WorkOrderPart(
    partId: partId,
    partNo: partNo,
    nameEn: nameEn,
    nameZhCn: nameZhCn,
    nameZhTw: nameZhTw,
    quantity: quantity,
    unit: unit,
    unitPriceHkd: unitPriceHkd,
    unitPriceCny: unitPriceCny,
    lineTotalHkd: lineTotalHkd,
    lineTotalCny: lineTotalCny,
  );
}
