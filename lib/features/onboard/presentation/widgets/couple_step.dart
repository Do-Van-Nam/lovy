import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/extensions/l10n_extension.dart';
import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/ds/ds.dart';
import '../../providers/onboard_provider.dart';
import 'step_heading.dart';

/// Step 3 — name, nickname, birthday and avatar for "Nam" and "Nữ".
class CoupleStep extends ConsumerWidget {
  const CoupleStep({super.key, required this.showErrors});

  /// Set once the user tried to finish, so missing fields are flagged
  /// only after that.
  final bool showErrors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(onboardProvider);
    final notifier = ref.read(onboardProvider.notifier);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        LovySpace.bodyH,
        LovySpace.s6,
        LovySpace.bodyH,
        LovySpace.s4,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        StepHeading(
          title: l10n.onboardCoupleTitle,
          body: l10n.onboardCoupleBody,
        ),
        SizedBox(height: LovySpace.s6),
        _PartnerForm(
          label: l10n.onboardHim,
          icon: Icons.male_rounded,
          draft: draft.him,
          onUpdate: notifier.updateHim,
          showErrors: showErrors,
          isMe: draft.meIsHim,
          onMarkMe: () => notifier.setMeIsHim(true),
        ),
        SizedBox(height: LovySpace.s4),
        _PartnerForm(
          label: l10n.onboardHer,
          icon: Icons.female_rounded,
          draft: draft.her,
          onUpdate: notifier.updateHer,
          showErrors: showErrors,
          isMe: !draft.meIsHim,
          onMarkMe: () => notifier.setMeIsHim(false),
        ),
      ],
    );
  }
}

class _PartnerForm extends StatefulWidget {
  const _PartnerForm({
    required this.label,
    required this.icon,
    required this.draft,
    required this.onUpdate,
    required this.showErrors,
    required this.isMe,
    required this.onMarkMe,
  });

  final String label;
  /// Whether this profile is the person filling in the form; the other
  /// one is left open for the partner to claim with the invite code.
  final bool isMe;
  final VoidCallback onMarkMe;
  final IconData icon;
  final PartnerDraft draft;
  final void Function(PartnerDraft Function(PartnerDraft)) onUpdate;
  final bool showErrors;

  @override
  State<_PartnerForm> createState() => _PartnerFormState();
}

class _PartnerFormState extends State<_PartnerForm> {
  // Seeded from the draft so values survive paging back and forth.
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.name,
  );
  late final TextEditingController _nickname = TextEditingController(
    text: widget.draft.nickname,
  );
  late final TextEditingController _birthday = TextEditingController(
    text: _formatBirthday(widget.draft.birthday),
  );

  static String _formatBirthday(DateTime? d) =>
      d == null ? '' : LovyFormat.date(d);

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    _birthday.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
    );
    if (picked != null) {
      widget.onUpdate((d) => d.copyWith(avatar: picked.path));
    }
  }

  Future<void> _pickBirthday() async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.draft.birthday ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    _birthday.text = _formatBirthday(picked);
    widget.onUpdate((d) => d.copyWith(birthday: picked));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final draft = widget.draft;

    return LovyCard(
      padded: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _pickAvatar,
                child: LovyAvatar(
                  src: draft.avatar,
                  name: draft.name,
                  size: LovyAvatarSize.md,
                  ring: LovyAvatarRing.none,
                ),
              ),
              SizedBox(width: LovySpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(widget.icon, size: 18.sp, color: c.accent),
                        SizedBox(width: LovySpace.s1),
                        Text(
                          widget.label,
                          style: LovyType.title3.copyWith(color: c.textPrimary),
                        ),
                        const Spacer(),
                        LovyChip(
                          label: widget.isMe
                              ? l10n.onboardThisIsMe
                              : l10n.onboardMarkAsMe,
                          small: true,
                          tone: widget.isMe
                              ? LovyChipTone.selected
                              : LovyChipTone.neutral,
                          onTap: widget.isMe ? null : widget.onMarkMe,
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Text(
                        draft.avatar == null
                            ? l10n.onboardAddAvatar
                            : l10n.profileChangeAvatar,
                        style: LovyType.footnote.copyWith(
                          color: c.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: LovySpace.s4),
          LovyTextField(
            controller: _name,
            label: l10n.profileFieldName,
            size: LovyFieldSize.sm,
            error: widget.showErrors && draft.name.trim().isEmpty
                ? l10n.onboardNameRequired
                : null,
            onChanged: (v) => widget.onUpdate((d) => d.copyWith(name: v)),
          ),
          SizedBox(height: LovySpace.s3),
          LovyTextField(
            controller: _nickname,
            label: l10n.profileFieldNickname,
            size: LovyFieldSize.sm,
            onChanged: (v) => widget.onUpdate((d) => d.copyWith(nickname: v)),
          ),
          SizedBox(height: LovySpace.s3),
          LovyTextField(
            controller: _birthday,
            label: l10n.profileFieldBirthday,
            hintText: l10n.onboardBirthdayPick,
            size: LovyFieldSize.sm,
            readOnly: true,
            onTap: _pickBirthday,
            endAdornment: Icon(
              Icons.calendar_today_rounded,
              size: 18.sp,
              color: c.textSecondary,
            ),
            error: widget.showErrors && draft.birthday == null
                ? l10n.onboardBirthdayRequired
                : null,
          ),
        ],
      ),
    );
  }
}
