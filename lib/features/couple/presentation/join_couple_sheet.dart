import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../memories/providers/memories_provider.dart';
import '../../shell/providers/app_providers.dart';
import '../../shell/providers/couple_provider.dart';

/// "Nhập mã của người ấy" — links this account to the partner's couple
/// with the 8-character invite code they share from their settings.
///
/// A user who already set up a couple alone is asked to confirm first:
/// joining replaces that couple and its memories. Pops `true` once linked.
class JoinCoupleSheet extends ConsumerStatefulWidget {
  const JoinCoupleSheet({super.key});

  static const codeLength = 8;

  static Future<bool?> show(BuildContext context, WidgetRef ref) {
    return LovyBottomSheet.show<bool>(
      context: context,
      builder: (_) => const JoinCoupleSheet(),
      onVisibilityChanged: (open) =>
          ref.read(sheetOpenProvider.notifier).state = open,
    );
  }

  @override
  ConsumerState<JoinCoupleSheet> createState() => _JoinCoupleSheetState();
}

class _JoinCoupleSheetState extends ConsumerState<JoinCoupleSheet> {
  final _code = TextEditingController();
  bool _busy = false;
  bool _confirming = false;
  String? _error;

  String get _value => _code.text.trim().toUpperCase();
  bool get _complete => _value.length == JoinCoupleSheet.codeLength;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_complete || _busy) return;
    final notifier = ref.read(coupleProvider.notifier);
    // A couple set up alone during onboarding gets replaced: confirm first.
    if (notifier.loaded && !_confirming) {
      FocusScope.of(context).unfocus();
      setState(() => _confirming = true);
      return;
    }
    await _join(replaceCurrent: notifier.loaded);
  }

  Future<void> _join({required bool replaceCurrent}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(coupleProvider.notifier)
          .join(_value, replaceCurrent: replaceCurrent);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(context.l10n, e);
          _confirming = false;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;

    if (_confirming) {
      final memories = ref.watch(memoriesProvider).length;
      return LovyBottomSheet(
        title: l10n.coupleJoinReplaceTitle,
        subtitle: l10n.coupleJoinReplaceBody(memories),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            LovyButton(
              label: l10n.coupleJoinReplaceConfirm,
              size: LovyButtonSize.lg,
              block: true,
              loading: _busy,
              onPressed: () => _join(replaceCurrent: true),
            ),
            SizedBox(height: LovySpace.s2),
            LovyButton(
              label: l10n.commonCancel,
              variant: LovyButtonVariant.ghost,
              block: true,
              onPressed:
                  _busy ? null : () => setState(() => _confirming = false),
            ),
          ],
        ),
      );
    }

    return LovyBottomSheet(
      title: l10n.coupleJoinTitle,
      subtitle: l10n.coupleJoinSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _code,
            autofocus: true,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: JoinCoupleSheet.codeLength,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
              _UpperCaseFormatter(),
            ],
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _submit(),
            cursorColor: c.accent,
            style: TextStyle(
              fontFamily: LovyType.family,
              fontSize: 30.sp,
              fontWeight: FontWeight.w900,
              letterSpacing: 6.w,
              color: c.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: c.surface3,
              hintText: 'ABCD1234',
              hintStyle: TextStyle(
                fontFamily: LovyType.family,
                fontSize: 30.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: 6.w,
                color: c.textTertiary.withValues(alpha: 0.5),
              ),
              contentPadding: EdgeInsets.symmetric(vertical: LovySpace.s4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LovyRadius.xl),
                borderSide: _error == null
                    ? BorderSide.none
                    : BorderSide(color: c.danger, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LovyRadius.xl),
                borderSide: _error == null
                    ? BorderSide.none
                    : BorderSide(color: c.danger, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LovyRadius.xl),
                borderSide: BorderSide(
                  color: _error == null ? c.accent : c.danger,
                  width: 1.5,
                ),
              ),
            ),
          ),
          SizedBox(height: LovySpace.s3),
          Text(
            _error ?? l10n.coupleJoinHint,
            textAlign: TextAlign.center,
            style: LovyType.footnote.copyWith(
              color: _error != null ? c.danger : c.textTertiary,
            ),
          ),
          SizedBox(height: LovySpace.s5),
          LovyButton(
            label: l10n.coupleJoinAction,
            size: LovyButtonSize.lg,
            block: true,
            loading: _busy,
            onPressed: _complete ? _submit : null,
          ),
        ],
      ),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
