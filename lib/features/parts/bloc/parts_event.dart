import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

sealed class PartsEvent extends Equatable {
  const PartsEvent();
  @override
  List<Object?> get props => const [];
}

final class PartsStarted extends PartsEvent {
  const PartsStarted();
}

final class PartsKeywordChanged extends PartsEvent {
  const PartsKeywordChanged(this.keyword);
  final String keyword;
  @override
  List<Object?> get props => [keyword];
}

final class PartsRefreshed extends PartsEvent {
  const PartsRefreshed();
}

sealed class PartsState extends Equatable {
  const PartsState();
  @override
  List<Object?> get props => const [];
}

final class PartsInitial extends PartsState {
  const PartsInitial();
}

final class PartsInProgress extends PartsState {
  const PartsInProgress();
}

final class PartsSuccess extends PartsState {
  const PartsSuccess({required this.parts, required this.keyword});
  final List<Part> parts;
  final String keyword;
  @override
  List<Object?> get props => [parts, keyword];
}

final class PartsFailure extends PartsState {
  const PartsFailure(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}
