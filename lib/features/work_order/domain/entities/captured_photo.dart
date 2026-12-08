import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Result of the watermark camera page, before upload.
class CapturedPhoto extends Equatable {
  const CapturedPhoto({required this.bytes, required this.capturedAt});

  final Uint8List bytes;
  final DateTime capturedAt;

  @override
  List<Object?> get props => [bytes, capturedAt];
}
