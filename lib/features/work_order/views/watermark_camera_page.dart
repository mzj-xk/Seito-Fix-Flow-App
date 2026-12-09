import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/captured_photo.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/widgets/watermark_renderer.dart';
import 'package:seito_fix_flow/features/work_order/widgets/watermark_style.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/theme/app_palette.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:intl/intl.dart';

/// Live camera with a fixed watermark; the engineer can retake until happy,
/// then the page returns [CapturedPhoto] to the detail Bloc for upload.
class WatermarkCameraPage extends StatefulWidget {
  const WatermarkCameraPage({
    super.key,
    required this.order,
    required this.scene,
    required this.operator,
  });

  final WorkOrder order;
  final MediaScene scene;
  final User operator;

  @override
  State<WatermarkCameraPage> createState() => _WatermarkCameraPageState();
}

class _WatermarkCameraPageState extends State<WatermarkCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void>? _initializing;
  CapturedPhoto? _photo;
  String? _error;
  bool _busy = false;
  Timer? _clock;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _releaseCamera();
      case AppLifecycleState.resumed:
        if (_photo == null &&
            (_controller == null || !_controller!.value.isInitialized)) {
          _initializeCamera();
        }
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _releaseCamera() {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      unawaited(controller.dispose());
    }
  }

  Future<void> _initializeCamera({bool resetError = false}) async {
    if (resetError && mounted) {
      setState(() => _error = null);
    }
    final existing = _initializing;
    if (existing != null) {
      return existing;
    }
    final future = _doInitializeCamera();
    _initializing = future;
    try {
      await future;
    } finally {
      _initializing = null;
    }
  }

  Future<void> _doInitializeCamera() async {
    if (!mounted) return;
    _error = null;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() => _error = context.l10n.workOrderPhotoCameraFailed);
        }
        return;
      }
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (!mounted ||
          (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = error.code == 'CameraAccessDenied'
            ? context.l10n.workOrderPhotoCameraDenied
            : context.l10n.workOrderPhotoCameraFailed,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = context.l10n.workOrderPhotoCameraFailed);
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _busy) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final file = await controller.takePicture();
      final raw = await file.readAsBytes();
      final capturedAt = DateTime.now();
      final bytes = await WatermarkRenderer.render(
        source: raw,
        jobNo: widget.order.jobNo,
        operatorId: widget.operator.watermarkId,
        capturedAt: capturedAt,
      );
      if (!mounted) return;
      setState(
        () => _photo = CapturedPhoto(bytes: bytes, capturedAt: capturedAt),
      );
    } on WatermarkRenderException {
      if (mounted) {
        setState(() => _error = context.l10n.workOrderPhotoRenderFailed);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.workOrderPhotoCameraFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _retake() {
    setState(() => _photo = null);
    if (_controller == null) {
      _initializeCamera(resetError: true);
    }
  }

  void _upload() {
    final photo = _photo;
    if (photo != null) {
      Navigator.of(context).pop(photo);
    }
  }

  String _sceneLabel(BuildContext context) => switch (widget.scene) {
    MediaScene.arrive => context.l10n.workOrderPhotoSceneArrive,
    MediaScene.fault => context.l10n.workOrderPhotoSceneFault,
    MediaScene.complete => context.l10n.workOrderPhotoSceneComplete,
  };

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    final preview = photo != null
        ? _CapturedPreview(photo: photo)
        : _LivePreview(
            controller: _controller,
            error: _error,
            jobNo: widget.order.jobNo,
            operatorId: widget.operator.watermarkId,
            now: _now,
            onRetry: () => _initializeCamera(resetError: true),
          );
    final controls = _Controls(
      hasPhoto: photo != null,
      busy: _busy,
      onCapture: _capture,
      onRetake: _retake,
      onUpload: _upload,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wideLandscape =
            constraints.maxWidth >= Breakpoints.expanded &&
            constraints.maxHeight >= Breakpoints.compact &&
            constraints.maxWidth > constraints.maxHeight;
        return Scaffold(
          backgroundColor: AppPalette.black,
          appBar: AppBar(
            title: Text(
              '${context.l10n.workOrderPhotoTitle} · ${_sceneLabel(context)}',
            ),
          ),
          body: wideLandscape
              ? Row(
                  children: [
                    Expanded(child: preview),
                    SizedBox(width: 320, child: controls),
                  ],
                )
              : preview,
          bottomNavigationBar: wideLandscape ? null : controls,
        );
      },
    );
  }
}

class _LivePreview extends StatelessWidget {
  const _LivePreview({
    required this.controller,
    required this.error,
    required this.jobNo,
    required this.operatorId,
    required this.now,
    required this.onRetry,
  });

  final CameraController? controller;
  final String? error;
  final String jobNo;
  final String operatorId;
  final DateTime now;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return _CameraError(message: error!, onRetry: onRetry);
    }
    final camera = controller;
    if (camera == null || !camera.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final portrait = constraints.maxHeight >= constraints.maxWidth;
        final aspect = portrait
            ? 1 / camera.value.aspectRatio
            : camera.value.aspectRatio;
        return Center(
          child: AspectRatio(
            aspectRatio: aspect,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(camera),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _WatermarkOverlay(
                    jobNo: jobNo,
                    operatorId: operatorId,
                    capturedAt: now,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WatermarkOverlay extends StatelessWidget {
  const _WatermarkOverlay({
    required this.jobNo,
    required this.operatorId,
    required this.capturedAt,
  });

  final String jobNo;
  final String operatorId;
  final DateTime capturedAt;

  @override
  Widget build(BuildContext context) {
    const style = WatermarkStyle.preview;
    final identity = [
      jobNo,
      operatorId,
    ].where((part) => part.trim().isNotEmpty).join('  ');
    final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(capturedAt);

    return Container(
      width: double.infinity,
      color: style.scrim,
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: Insets.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            identity,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: style.text,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            timestamp,
            style: TextStyle(
              color: style.text,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CapturedPreview extends StatelessWidget {
  const _CapturedPreview({required this.photo});

  final CapturedPhoto photo;

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      maxScale: 3,
      child: Center(child: Image.memory(photo.bytes, fit: BoxFit.contain)),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined, size: 48),
            const SizedBox(height: Insets.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppPalette.cameraHint),
            ),
            const SizedBox(height: Insets.lg),
            FilledButton(
              onPressed: onRetry,
              child: Text(context.l10n.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.hasPhoto,
    required this.busy,
    required this.onCapture,
    required this.onRetake,
    required this.onUpload,
  });

  final bool hasPhoto;
  final bool busy;
  final VoidCallback onCapture;
  final VoidCallback onRetake;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  busy
                      ? context.l10n.workOrderPhotoCapturing
                      : context.l10n.workOrderPhotoHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppPalette.cameraHint,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: Insets.md),
                if (hasPhoto)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: busy ? null : onRetake,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppPalette.white,
                            side: const BorderSide(
                              color: AppPalette.cameraOutline,
                            ),
                            minimumSize: const Size.fromHeight(
                              ControlSize.button,
                            ),
                          ),
                          child: Text(context.l10n.workOrderPhotoRetake),
                        ),
                      ),
                      const SizedBox(width: Insets.md),
                      Expanded(
                        child: FilledButton(
                          onPressed: busy ? null : onUpload,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              ControlSize.button,
                            ),
                          ),
                          child: Text(context.l10n.workOrderPhotoUpload),
                        ),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: busy ? null : onCapture,
                      icon: busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt_outlined),
                      label: Text(context.l10n.workOrderPhotoCapture),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
