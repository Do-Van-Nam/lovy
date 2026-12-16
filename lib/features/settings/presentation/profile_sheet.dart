import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/zodiac.dart';
import '../../../data/models/partner.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../shell/providers/app_providers.dart';
import '../../shell/providers/couple_provider.dart';

/// "Sửa thông tin" — edits one partner's name, nickname, birthday and
/// avatar. Opened from the home partner card.
class ProfileSheet extends ConsumerStatefulWidget {
  const ProfileSheet({super.key, required this.partner});

  final Partner partner;

  static Future<void> show(
    BuildContext context,
    WidgetRef ref,
    Partner partner,
  ) {
    return LovyBottomSheet.show<void>(
      context: context,
      builder: (_) => ProfileSheet(partner: partner),
      onVisibilityChanged: (open) =>
          ref.read(sheetOpenProvider.notifier).state = open,
    );
  }

  @override
  ConsumerState<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<ProfileSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.partner.name);
  late final TextEditingController _nickname =
      TextEditingController(text: widget.partner.nickname);
  late DateTime _birthday = widget.partner.birthday;
  late String? _avatar = widget.partner.avatar;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
    );
    if (picked != null && mounted) setState(() => _avatar = picked.path);
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _birthday = picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(coupleProvider.notifier).updatePartner(
            widget.partner.copyWith(
              name: _name.text.trim().isEmpty
                  ? widget.partner.name
                  : _name.text.trim(),
              nickname: _nickname.text.trim(),
              birthday: _birthday,
              avatar: _avatar,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(context.l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;

    return LovyBottomSheet(
      title: l10n.profileSheetTitle,
      subtitle: l10n.profileSheetSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Column(
              children: [
                LovyAvatar(
                  src: _avatar,
                  name: _name.text,
                  size: LovyAvatarSize.lg,
                  ring: LovyAvatarRing.accent,
                ),
                SizedBox(height: LovySpace.s2),
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Text(
                    l10n.profileChangeAvatar,
                    style: TextStyle(
                      fontFamily: LovyType.family,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: c.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: LovySpace.s4),
          LovyTextField(
            controller: _name,
            label: l10n.profileFieldName,
            size: LovyFieldSize.sm,
          ),
          SizedBox(height: LovySpace.s3),
          LovyTextField(
            controller: _nickname,
            label: l10n.profileFieldNickname,
            size: LovyFieldSize.sm,
          ),
          SizedBox(height: LovySpace.s4),
          LovyListSection(
            children: [
              LovyListRow(
                label: l10n.profileFieldBirthday,
                icon: const Icon(Icons.calendar_today_rounded),
                trailingText: LovyFormat.date(_birthday),
                onTap: _pickBirthday,
              ),
              LovyListRow(
                label: l10n.profileFieldZodiac,
                trailingText: Zodiac.of(_birthday).label(l10n),
                chevron: false,
              ),
            ],
          ),
          SizedBox(height: LovySpace.s4),
          if (_error != null) ...[
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: LovyType.footnote.copyWith(color: c.danger),
            ),
            SizedBox(height: LovySpace.s3),
          ],
          LovyButton(
            label: l10n.profileSaveChanges,
            size: LovyButtonSize.lg,
            block: true,
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
