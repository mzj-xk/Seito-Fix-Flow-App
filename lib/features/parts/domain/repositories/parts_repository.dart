import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';

abstract interface class PartsRepository {
  Future<List<Part>> loadParts({String keyword = ''});
}
