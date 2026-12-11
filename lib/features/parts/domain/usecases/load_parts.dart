import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';
import 'package:seito_fix_flow/features/parts/domain/failures/parts_exception.dart';
import 'package:seito_fix_flow/features/parts/domain/repositories/parts_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class LoadParts {
  const LoadParts(this._repository);

  final PartsRepository _repository;

  Future<List<Part>> call({String keyword = ''}) async {
    try {
      return await _repository.loadParts(keyword: keyword);
    } on PartsException {
      rethrow;
    } catch (_) {
      throw const PartsException(Failure(FailureCode.unknown));
    }
  }
}
