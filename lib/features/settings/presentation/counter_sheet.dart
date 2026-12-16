import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../shell/providers/app_providers.dart';
import '../../shell/providers/couple_provider.dart';

/// "Ngày bên nhau" — sets the start date, the counter label and the
/// yearly reminder. Opened by tapping the home counter card.
class CounterSheet extends ConsumerStatefulWidget {
  const CounterSheet({super.key});

  static Future<void> show(BuildContext context, WidgetRef ref) {
    return LovyBottomSheet.show<void>(
      context: context,
      builder: (_) => const CounterSheet(),
      onVisibilityChanged: (open) =>
          ref.read(sheetOpenProvider.notifier).state = open,
    );
  }

  @override
  ConsumerState<CounterSheet> createState() => _CounterSheetState();
}

class _CounterSheetState extends ConsumerState<CounterSheet> {
  DateTime? _since;
  String? _label;
  bool? _reminder;
  bool _saving = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final couple = ref.watch(coupleProvider);
    final now = DateTime.now();

    final since = _since ?? couple.since;
    final label = _label ??
        (couple.counterLabel.isEmpty
            ? l10n.homeCounterLabel
            : couple.counterLabel);
    final reminder = _reminder ?? couple.anniversaryReminder;
    final days = couple.copyWith(since: since).daysTogether(now);

    Future<void> pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: since,
        firstDate: DateTime(1970),
        lastDate: now,
      );
      if (picked != null && mounted) setState(() => _since = picked);
    }

    Future<void> editLabel() async {
      final controller = TextEditingController(text: label);
      final value = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: c.surface2,
          title: Text(
            l10n.counterFieldLabel,
            style: LovyType.title3.copyWith(color: c.textPrimary),
          ),
          content: LovyTextField(
            controller: controller,
            size: LovyFieldSize.sm,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                l10n.commonCancel,
                style: TextStyle(color: c.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: Text(l10n.commonSave, style: TextStyle(color: c.accent)),
            ),
          ],
        ),
      );
      if (value != null && value.isNotEmpty && mounted) {
        setState(() => _label = value);
      }
    }

    Future<void> save() async {
      if (_saving) return;
      setState(() {
        _saving = true;
        _error = null;
      });
      try {
        await ref.read(coupleProvider.notifier).updateCounter(
              since: since,
              counterLabel: label,
              anniversaryReminder: reminder,
            );
        if (context.mounted) Navigator.of(context).pop();
      } catch (e) {
        if (mounted) {
          setState(() {
            _saving = false;
            _error = errorMessage(l10n, e);
          });
        }
      }
    }

    return LovyBottomSheet(
      title: l10n.counterSheetTitle,
      subtitle: l10n.counterSheetSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(LovySpace.s4),
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(LovyRadius.xl),
            ),
            child: Column(
              children: [
                Text(
                  LovyFormat.count(days),
                  style: TextStyle(
                    fontFamily: LovyType.family,
                    fontSize: 44.sp,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    color: c.onAccent,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  l10n.counterDaysSince(LovyFormat.date(since)),
                  style: TextStyle(
                    fontFamily: LovyType.family,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: c.onAccent.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: LovySpace.s4),
          LovyListSection(
            children: [
              LovyListRow(
                label: l10n.counterFieldStart,
                icon: const Icon(Icons.calendar_today_rounded),
                trailingText: LovyFormat.date(since),
                onTap: pickDate,
              ),
              LovyListRow(
                label: l10n.counterFieldLabel,
                trailingText: label,
                onTap: editLabel,
              ),
              LovyListRow(
                label: l10n.counterFieldReminder,
                chevron: false,
                trailing: LovyToggle(
                  value: reminder,
                  onChanged: (v) => setState(() => _reminder = v),
                ),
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
            label: l10n.commonSave,
            size: LovyButtonSize.lg,
            block: true,
            loading: _saving,
            onPressed: save,
          ),
        ],
      ),
    );
  }
}
