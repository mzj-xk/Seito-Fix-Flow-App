import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/parts/bloc/parts_bloc.dart';
import 'package:seito_fix_flow/features/parts/bloc/parts_event.dart';
import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';
import 'package:seito_fix_flow/features/parts/domain/failures/parts_exception.dart';
import 'package:seito_fix_flow/features/parts/domain/repositories/parts_repository.dart';
import 'package:seito_fix_flow/features/parts/domain/usecases/load_parts.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

const _part = Part(
  id: 'p-1',
  partNo: 'K404-00007A',
  nameEn: 'Thermal print head',
  nameZhCn: '热敏打印头',
  nameZhTw: '熱敏打印頭',
  priceHkd: 1280.5,
  priceCny: 1180,
  stockQuantity: 12,
  unit: 'pcs',
  isActive: true,
);

class _FakePartsRepository implements PartsRepository {
  _FakePartsRepository({this.error});

  final Failure? error;
  String? lastKeyword;

  @override
  Future<List<Part>> loadParts({String keyword = ''}) async {
    lastKeyword = keyword;
    if (error != null) throw PartsException(error!);
    return const [_part];
  }
}

void main() {
  blocTest<PartsBloc, PartsState>(
    'loads parts on start',
    build: () => PartsBloc(loadParts: LoadParts(_FakePartsRepository())),
    act: (bloc) => bloc.add(const PartsStarted()),
    expect: () => [
      isA<PartsInProgress>(),
      isA<PartsSuccess>().having((state) => state.parts, 'parts', [_part]),
    ],
  );

  blocTest<PartsBloc, PartsState>(
    'passes the keyword and keeps the latest search',
    build: () {
      final repository = _FakePartsRepository();
      addTearDown(() => expect(repository.lastKeyword, 'K404'));
      return PartsBloc(loadParts: LoadParts(repository));
    },
    act: (bloc) => bloc.add(const PartsKeywordChanged('K404')),
    wait: const Duration(milliseconds: 20),
    expect: () => [
      isA<PartsInProgress>(),
      isA<PartsSuccess>().having((state) => state.keyword, 'keyword', 'K404'),
    ],
  );

  blocTest<PartsBloc, PartsState>(
    'emits failure when loading fails',
    build: () => PartsBloc(
      loadParts: LoadParts(
        _FakePartsRepository(error: const Failure(FailureCode.unknown)),
      ),
    ),
    act: (bloc) => bloc.add(const PartsStarted()),
    expect: () => [
      isA<PartsInProgress>(),
      isA<PartsFailure>().having(
        (state) => state.failure.code,
        'failure.code',
        FailureCode.unknown,
      ),
    ],
  );
}
