import 'package:equatable/equatable.dart';

class WorkOrderPart extends Equatable {
  const WorkOrderPart({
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

  String nameFor(String languageTag) {
    if (languageTag.startsWith('zh')) {
      return languageTag.contains('TW') || languageTag.contains('Hant')
          ? nameZhTw
          : nameZhCn;
    }
    return nameEn;
  }

  @override
  List<Object?> get props => [
        partId,
        partNo,
        nameEn,
        nameZhCn,
        nameZhTw,
        quantity,
        unit,
        unitPriceHkd,
        unitPriceCny,
        lineTotalHkd,
        lineTotalCny,
      ];
}
