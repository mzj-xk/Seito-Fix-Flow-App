import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/parts/bloc/parts_event.dart';
import 'package:seito_fix_flow/features/parts/domain/failures/parts_exception.dart';
import 'package:seito_fix_flow/features/parts/domain/usecases/load_parts.dart';

class PartsBloc extends Bloc<PartsEvent, PartsState> {
  PartsBloc({required LoadParts loadParts})
      : _load = loadParts,
        super(const PartsInitial()) {
    on<PartsStarted>(_onStarted, transformer: droppable());
    on<PartsKeywordChanged>(_onKeywordChanged, transformer: restartable());
    on<PartsRefreshed>(_onRefreshed, transformer: droppable());
  }

  final LoadParts _load;
  String _keyword = '';

  Future<void> _onStarted(
    PartsStarted event,
    Emitter<PartsState> emit,
  ) =>
      _loadParts(emit, _keyword);

  Future<void> _onKeywordChanged(
    PartsKeywordChanged event,
    Emitter<PartsState> emit,
  ) {
    _keyword = event.keyword;
    return _loadParts(emit, _keyword);
  }

  Future<void> _onRefreshed(
    PartsRefreshed event,
    Emitter<PartsState> emit,
  ) =>
      _loadParts(emit, _keyword);

  Future<void> _loadParts(Emitter<PartsState> emit, String keyword) async {
    emit(const PartsInProgress());
    try {
      final parts = await _load(keyword: keyword);
      if (emit.isDone) return;
      emit(PartsSuccess(parts: parts, keyword: keyword));
    } on PartsException catch (error) {
      if (emit.isDone) return;
      emit(PartsFailure(error.failure));
    }
  }
}
