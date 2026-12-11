import 'package:seito_fix_flow/features/parts/data/dto/part_dto.dart';
import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';
import 'package:seito_fix_flow/features/parts/domain/failures/parts_exception.dart';
import 'package:seito_fix_flow/features/parts/domain/repositories/parts_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_envelope.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';

class HttpPartsRepository implements PartsRepository {
  HttpPartsRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  @override
  Future<List<Part>> loadParts({String keyword = ''}) async {
    try {
      final page = await _api.get<Paginated<PartDto>>(
        '/parts',
        query: {
          'page': 1,
          'pageSize': 100,
          if (keyword.trim().isNotEmpty) 'keyword': keyword.trim(),
        },
        parse: (data) => parsePaginated(data, PartDto.fromJson),
      );
      return page.items.map((dto) => dto.toEntity()).toList(growable: false);
    } on ApiException catch (error) {
      throw PartsException(Failure(error.failureCode));
    } on FormatException {
      throw const PartsException(Failure(FailureCode.unknown));
    }
  }
}
