import 'package:flutter/widgets.dart';

import '../language/generated/app_localizations.dart';
import '../utils/zodiac.dart';

/// `context.l10n.homeCounterLabel` — the shorthand used by every screen.
extension L10nX on BuildContext {
  L get l10n => L.of(this);
}

/// Localized names of the zodiac signs shown on the partner cards.
extension ZodiacL10n on Zodiac {
  String label(L l10n) => switch (this) {
        Zodiac.aries => l10n.zodiacAries,
        Zodiac.taurus => l10n.zodiacTaurus,
        Zodiac.gemini => l10n.zodiacGemini,
        Zodiac.cancer => l10n.zodiacCancer,
        Zodiac.leo => l10n.zodiacLeo,
        Zodiac.virgo => l10n.zodiacVirgo,
        Zodiac.libra => l10n.zodiacLibra,
        Zodiac.scorpio => l10n.zodiacScorpio,
        Zodiac.sagittarius => l10n.zodiacSagittarius,
        Zodiac.capricorn => l10n.zodiacCapricorn,
        Zodiac.aquarius => l10n.zodiacAquarius,
        Zodiac.pisces => l10n.zodiacPisces,
      };
}
