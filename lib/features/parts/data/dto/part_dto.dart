import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';

class PartDto {
  const PartDto({
    required this.id,
    required this.partNo,
    required this.nameEn,
    required this.nameZhCn,
    required this.nameZhTw,
    required this.priceHkd,
    required this.priceCny,
    required this.stockQuantity,
    required this.unit,
    required this.isActive,
    this.category,
  });

  factory PartDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final partNo = json['partNo'];
    final priceHkd = json['priceHkd'];
    final priceCny = json['priceCny'];
    final stock = json['stockQuantity'];
    if (id is! String ||
        partNo is! String ||
        priceHkd is! num ||
        priceCny is! num ||
        stock is! int) {
      throw const FormatException('Malformed part payload');
    }
    return PartDto(
      id: id,
      partNo: partNo,
      nameEn: json['nameEn'] is String ? json['nameEn'] as String : '',
      nameZhCn: json['nameZhCn'] is String ? json['nameZhCn'] as String : '',
      nameZhTw: json['nameZhTw'] is String ? json['nameZhTw'] as String : '',
      priceHkd: priceHkd.toDouble(),
      priceCny: priceCny.toDouble(),
      stockQuantity: stock,
      unit: json['unit'] is String ? json['unit'] as String : 'pcs',
      category: json['category'] is String ? json['category'] as String : null,
      isActive: json['isActive'] == true,
    );
  }

  final String id;
  final String partNo;
  final String nameEn;
  final String nameZhCn;
  final String nameZhTw;
  final double priceHkd;
  final double priceCny;
  final int stockQuantity;
  final String unit;
  final String? category;
  final bool isActive;

  Part toEntity() => Part(
    id: id,
    partNo: partNo,
    nameEn: nameEn,
    nameZhCn: nameZhCn,
    nameZhTw: nameZhTw,
    priceHkd: priceHkd,
    priceCny: priceCny,
    stockQuantity: stockQuantity,
    unit: unit,
    category: category,
    isActive: isActive,
  );
}
