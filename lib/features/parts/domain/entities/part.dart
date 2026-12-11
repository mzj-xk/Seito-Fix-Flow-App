import 'package:equatable/equatable.dart';

class Part extends Equatable {
  const Part({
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

  /// [languageTag] comes from `Locale.toLanguageTag()` in the view.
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
    id,
    partNo,
    nameEn,
    nameZhCn,
    nameZhTw,
    priceHkd,
    priceCny,
    stockQuantity,
    unit,
    category,
    isActive,
  ];
}
