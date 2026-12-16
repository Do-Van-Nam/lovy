import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../../shared/widgets/lovy_image.dart';
import '../../memories/providers/memories_provider.dart';

/// "Kỷ niệm mới" / "Sửa kỷ niệm" — the same form in both modes: pass an
/// [id] to edit an existing memory, omit it to create one.
class MemoryFormScreen extends ConsumerStatefulWidget {
  const MemoryFormScreen({super.key, this.id, this.initialPhotos});

  final String? id;

  /// Photos to start a new memory with, e.g. a shot from the camera tab.
  /// Ignored when editing.
  final List<String>? initialPhotos;

  bool get isEditing => id != null;

  @override
  ConsumerState<MemoryFormScreen> createState() => _MemoryFormScreenState();
}

class _MemoryFormScreenState extends ConsumerState<MemoryFormScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  DateTime _date = DateTime.now();
  List<String> _photos = <String>[];
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Seeds the fields from the edited memory (or the handed-over photos) on
  /// first build, once the provider is available.
  void _loadOnce() {
    if (_loaded) return;
    _loaded = true;
    final id = widget.id;
    if (id == null) {
      _photos = [...?widget.initialPhotos];
      return;
    }
    final memory = ref.read(memoryByIdProvider(id));
    if (memory == null) return;
    _title.text = memory.title;
    _note.text = memory.note;
    _date = memory.date;
    _photos = [...memory.photos];
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1970),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _addPhotos() async {
    final picked = await _picker.pickMultiImage(maxWidth: 1600);
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _photos = [..._photos, ...picked.map((x) => x.path)];
      _error = null;
    });
  }

  /// Promotes a photo to the cover by moving it to the front.
  void _makeCover(String src) {
    setState(() {
      _photos = [src, ...(_photos..remove(src))];
    });
  }

  void _removePhoto(String src) {
    setState(() => _photos = [..._photos]..remove(src));
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_photos.isEmpty) {
      setState(() => _error = l10n.memoryNeedPhoto);
      return;
    }

    if (_saving) return;
    final title = _title.text.trim().isEmpty
        ? l10n.memoryCreateTitle
        : _title.text.trim();
    final notifier = ref.read(memoriesProvider.notifier);
    final id = widget.id;

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // New photos are uploaded first, so this can take a moment.
      if (id == null) {
        await notifier.add(
          title: title,
          date: _date,
          photos: _photos,
          note: _note.text.trim(),
        );
      } else {
        final existing = ref.read(memoryByIdProvider(id));
        if (existing != null) {
          await notifier.update(
            existing.copyWith(
              title: title,
              date: _date,
              cover: _photos.first,
              note: _note.text.trim(),
              photos: _photos,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(l10n, e);
        });
      }
      return;
    }

    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.memories);
    }
  }

  @override
  Widget build(BuildContext context) {
    _loadOnce();
    final c = context.c;
    final l10n = context.l10n;
    final cover = _photos.isEmpty ? null : _photos.first;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleSpacing: 0,
        leadingWidth: LovySpace.bodyH + 40.w,
        leading: Padding(
          padding: EdgeInsets.only(left: LovySpace.bodyH),
          child: LovyIconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            size: LovyIconButtonSize.sm,
            tooltip: l10n.commonBack,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(Routes.memories),
          ),
        ),
        title: Text(
          widget.isEditing ? l10n.memoryEditTitle : l10n.memoryCreateTitle,
          style: TextStyle(
            fontFamily: LovyType.family,
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: LovySpace.bodyH),
            child: GestureDetector(
              onTap: _save,
              child: Center(
                child: Text(
                  l10n.commonSave,
                  style: TextStyle(
                    fontFamily: LovyType.family,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: c.accent,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        // The bottom inset rides in the list's own padding instead, so the
        // content scrolls through the gesture area rather than being
        // clipped above it.
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            LovySpace.bodyH,
            LovySpace.s2,
            LovySpace.bodyH,
            LovySpace.s8 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            SizedBox(
              height: 236.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(LovyRadius.xl),
                    child: cover == null
                        ? ColoredBox(
                            color: c.surface2,
                            child: Center(
                              child: Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 40.sp,
                                color: c.textTertiary,
                              ),
                            ),
                          )
                        : LovyImage(src: cover, fit: BoxFit.cover),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _addPhotos,
                      child: Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Color(0x99000000), Color(0x00000000)],
                          ),
                        ),
                        child: Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 9.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xEBFFFFFF),
                              borderRadius:
                                  BorderRadius.circular(LovyRadius.pill),
                            ),
                            child: Text(
                              l10n.memoryChangeCover,
                              style: TextStyle(
                                fontFamily: LovyType.family,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF1A1114),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: LovySpace.s3),

            LovyTextField(
              controller: _title,
              label: l10n.memoryFieldName,
              hintText: l10n.memoryNameHint,
              size: LovyFieldSize.sm,
            ),
            SizedBox(height: LovySpace.s3),

            LovyListSection(
              children: [
                LovyListRow(
                  label: l10n.memoryFieldDate,
                  icon: const Icon(Icons.calendar_today_rounded),
                  trailingText: LovyFormat.date(_date),
                  onTap: _pickDate,
                ),
                LovyListRow(
                  label: l10n.memoryFieldPhotos,
                  trailingText: l10n.commonPhotos(_photos.length),
                  onTap: _addPhotos,
                ),
              ],
            ),
            SizedBox(height: LovySpace.s3),

            LovyTextField(
              controller: _note,
              label: l10n.memoryFieldNote,
              hintText: l10n.memoryNoteHint,
              maxLines: 3,
            ),
            SizedBox(height: LovySpace.s3),

            if (_photos.isNotEmpty)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: _photos.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: LovySpace.s2,
                  crossAxisSpacing: LovySpace.s2,
                ),
                itemBuilder: (context, i) {
                  final src = _photos[i];
                  final isCover = i == 0;
                  return GestureDetector(
                    onTap: () => _makeCover(src),
                    onLongPress: () => _removePhoto(src),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(LovyRadius.md),
                          child: LovyImage(src: src, fit: BoxFit.cover),
                        ),
                        if (isCover)
                          Positioned(
                            left: 6.w,
                            top: 6.h,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: c.accent,
                                borderRadius:
                                    BorderRadius.circular(LovyRadius.pill),
                              ),
                              child: Icon(
                                Icons.star_rounded,
                                size: 12.sp,
                                color: c.onAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              )
            else
              LovyButton(
                label: l10n.memoryAddPhotos,
                variant: LovyButtonVariant.secondary,
                block: true,
                startIcon: const Icon(Icons.add_photo_alternate_outlined),
                onPressed: _addPhotos,
              ),

            if (_error != null) ...[
              SizedBox(height: LovySpace.s3),
              Text(
                _error!,
                style: LovyType.caption.copyWith(color: c.danger),
              ),
            ],
            SizedBox(height: LovySpace.s4),

            LovyButton(
              label: l10n.memorySave,
              size: LovyButtonSize.lg,
              block: true,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
