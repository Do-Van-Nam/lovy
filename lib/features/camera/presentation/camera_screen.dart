import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../shell/presentation/lovy_shell.dart';

/// Why the live preview could not start.
enum _CameraIssue { denied, unavailable }

/// Only images are read from the device library, for the gallery thumbnail.
const _libraryAccess = PermissionRequestOption(
  androidPermission: AndroidPermission(
    type: RequestType.image,
    mediaLocation: false,
  ),
);

/// The camera tab: a square live viewfinder, the shutter, and the
/// gallery/flip controls around it. A shot (or a pick from the gallery)
/// opens the new-memory form with that photo.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();

  List<CameraDescription> _cameras = const [];
  CameraController? _controller;
  _CameraIssue? _issue;
  bool _starting = false;

  /// App is backgrounded or covered by a system sheet (picker, permission
  /// prompt).
  bool _paused = false;

  /// The new-memory form is pushed above this tab.
  bool _covered = false;

  /// Thumbnail of the newest photo in the device library.
  Uint8List? _libraryThumb;

  bool _flash = false;
  bool _front = true;

  bool get _shouldRun => mounted && !_paused && !_covered;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  /// Releases the camera while the app is in the background (or covered by
  /// a system sheet) and reopens it on return, as the platforms expect.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _paused = true;
      _releaseCamera();
    } else if (state == AppLifecycleState.resumed) {
      _paused = false;
      if (_covered) return;
      _startCamera();
      // The user may have shot something with another app meanwhile.
      _loadLibraryThumb();
    }
  }

  Future<void> _init() async {
    await _initCameras();
    // Asked after the camera so the two permission prompts don't collide.
    await _loadLibraryThumb(request: true);
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      if (mounted) setState(() => _issue = _issueFor(e));
      return;
    }
    if (_cameras.isEmpty) {
      if (mounted) setState(() => _issue = _CameraIssue.unavailable);
      return;
    }
    await _startCamera();
  }

  /// The lens matching [_front], falling back to whatever the device has.
  CameraDescription get _lens {
    final wanted = _front
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    return _cameras.firstWhere(
      (cam) => cam.lensDirection == wanted,
      orElse: () => _cameras.first,
    );
  }

  bool get _hasBothLenses =>
      _cameras.any((cam) => cam.lensDirection == CameraLensDirection.front) &&
      _cameras.any((cam) => cam.lensDirection == CameraLensDirection.back);

  Future<void> _startCamera() async {
    if (_cameras.isEmpty || _starting || _controller != null) return;
    _starting = true;
    final controller = CameraController(
      _lens,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await controller.initialize();
    } on CameraException catch (e) {
      await controller.dispose();
      if (mounted) setState(() => _issue = _issueFor(e));
      return;
    } finally {
      _starting = false;
    }
    // Checked when the (possibly slow) start lands, not when it began: the
    // app may have been backgrounded or the form pushed in between.
    if (!_shouldRun) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _issue = null;
    });
    await _applyFlash(silent: true);
  }

  Future<void> _releaseCamera() async {
    final controller = _controller;
    if (controller == null) return;
    if (mounted) setState(() => _controller = null);
    await controller.dispose();
  }

  _CameraIssue _issueFor(CameraException e) =>
      e.code.contains('Access') || e.code.contains('ermission')
      ? _CameraIssue.denied
      : _CameraIssue.unavailable;

  /// Loads the newest library photo for the gallery button. Only asks for
  /// access when [request] is set, so a refusal isn't re-prompted on every
  /// resume.
  Future<void> _loadLibraryThumb({bool request = false}) async {
    // photo_manager has no web implementation.
    if (kIsWeb) return;
    try {
      final permission = request
          ? await PhotoManager.requestPermissionExtend(
              requestOption: _libraryAccess,
            )
          : await PhotoManager.getPermissionState(
              requestOption: _libraryAccess,
            );
      if (!permission.hasAccess) return;

      final newest = await PhotoManager.getAssetListRange(
        start: 0,
        end: 1,
        type: RequestType.image,
        filterOption: FilterOptionGroup(orders: [const OrderOption()]),
      );
      final bytes = newest.isEmpty
          ? null
          : await newest.first.thumbnailDataWithSize(
              const ThumbnailSize.square(200),
            );
      if (mounted) setState(() => _libraryThumb = bytes);
    } on Exception {
      // The button still opens the picker without a thumbnail.
    }
  }

  /// Pushes [_flash] to the current lens. Front lenses usually have no
  /// flash unit; the toggle then stays on for when the user flips back.
  Future<void> _applyFlash({bool silent = false}) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setFlashMode(_flash ? FlashMode.always : FlashMode.off);
    } on CameraException {
      if (!silent && mounted) _toast(context.l10n.cameraFlashUnavailable);
    }
  }

  Future<void> _toggleFlash() async {
    setState(() => _flash = !_flash);
    await _applyFlash();
  }

  Future<void> _flip() async {
    if (!_hasBothLenses) return;
    setState(() => _front = !_front);
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setDescription(_lens);
    } on CameraException catch (e) {
      if (mounted) setState(() => _issue = _issueFor(e));
      return;
    }
    await _applyFlash(silent: true);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return;
    }
    final XFile shot;
    try {
      shot = await controller.takePicture();
    } on CameraException {
      if (mounted) _toast(context.l10n.cameraCaptureFailed);
      return;
    }
    await _openCreate(shot.path);
  }

  Future<void> _pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
    );
    if (picked != null) await _openCreate(picked.path);
  }

  /// Opens the new-memory form with [photo], keeping the camera released
  /// while the form is up and reopening it once the user comes back.
  Future<void> _openCreate(String photo) async {
    if (!mounted) return;
    _covered = true;
    await _releaseCamera();
    if (!mounted) return;
    await context.pushNamed(Routes.memoryCreate, extra: [photo]);
    _covered = false;
    if (!_shouldRun) return;
    _startCamera();
  }

  void _toast(String text) {
    final c = context.c;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            text,
            style: LovyType.footnote.copyWith(color: c.onAccent),
          ),
          backgroundColor: c.accent,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(LovySpace.s5, 0, LovySpace.s5, 100.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LovyRadius.pill),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final controller = _controller;
    final live = controller != null && controller.value.isInitialized;
    final thumb = _libraryThumb;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          LovySpace.bodyH,
          LovySpace.s2,
          LovySpace.bodyH,
          // Clear the floating tab bar (inset included) plus air under the
          // shutter row.
          LovyShell.clearanceOf(context) + LovySpace.s4,
        ),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LovyIconButton(
                icon: const Icon(Icons.close_rounded),
                size: LovyIconButtonSize.sm,
                variant: LovyIconButtonVariant.plain,
                tooltip: l10n.cameraClose,
                onPressed: () => context.go(Routes.home),
              ),
              LovyIconButton(
                icon: Icon(_flash ? Icons.bolt_rounded : Icons.bolt_outlined),
                size: LovyIconButtonSize.sm,
                variant: LovyIconButtonVariant.plain,
                tooltip: l10n.cameraFlash,
                onPressed: _toggleFlash,
              ),
            ],
          ),
          SizedBox(height: LovySpace.s5),

          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: BorderRadius.circular(LovyRadius.card),
              ),
              clipBehavior: Clip.antiAlias,
              child: live
                  ? _Viewfinder(controller: controller)
                  : _ViewfinderPlaceholder(issue: _issue),
            ),
          ),
          SizedBox(height: LovySpace.s5),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: LovySpace.s3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Tooltip(
                  message: l10n.cameraGallery,
                  child: GestureDetector(
                    onTap: _pickFromGallery,
                    child: Container(
                      width: 52.w,
                      height: 52.w,
                      decoration: BoxDecoration(
                        color: c.surface2,
                        borderRadius: BorderRadius.circular(LovyRadius.md),
                      ),
                      clipBehavior: Clip.antiAlias,
                      // Raw thumbnail bytes from the library, so this is
                      // the one photo that doesn't go through LovyImage.
                      child: thumb == null
                          ? Icon(
                              Icons.photo_library_outlined,
                              size: 22.sp,
                              color: c.textSecondary,
                            )
                          : Image.memory(
                              thumb,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            ),
                    ),
                  ),
                ),
                LovyShutterButton(onPressed: live ? _capture : null),
                LovyIconButton(
                  icon: const Icon(Icons.flip_camera_ios_outlined),
                  tooltip: l10n.cameraFlip,
                  onPressed: live && _hasBothLenses ? _flip : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The live camera feed, cropped to fill the square frame.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    // `previewSize` is reported in sensor (landscape) orientation; swap it
    // so the portrait feed covers the square instead of letterboxing.
    final size = controller.value.previewSize;
    if (size == null) return CameraPreview(controller);
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.height,
          height: size.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

/// Stands in for the feed while the camera starts, or explains why it
/// could not.
class _ViewfinderPlaceholder extends StatelessWidget {
  const _ViewfinderPlaceholder({required this.issue});

  final _CameraIssue? issue;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final message = switch (issue) {
      _CameraIssue.denied => l10n.cameraPermissionDenied,
      _CameraIssue.unavailable => l10n.cameraUnavailable,
      null => null,
    };

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: LovySpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              issue == null
                  ? Icons.photo_camera_outlined
                  : Icons.no_photography_outlined,
              size: 48.sp,
              color: c.textTertiary,
            ),
            if (message != null) ...[
              SizedBox(height: LovySpace.s3),
              Text(
                message,
                textAlign: TextAlign.center,
                style: LovyType.footnote.copyWith(color: c.textTertiary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
