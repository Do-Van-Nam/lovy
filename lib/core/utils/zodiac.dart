/// The twelve western zodiac signs, used for the partner cards.
enum Zodiac {
  aries,
  taurus,
  gemini,
  cancer,
  leo,
  virgo,
  libra,
  scorpio,
  sagittarius,
  capricorn,
  aquarius,
  pisces;

  /// Resolves the sign from a birth date using the conventional
  /// start day of each sign.
  static Zodiac of(DateTime date) {
    final md = date.month * 100 + date.day;
    if (md >= 321 && md <= 419) return Zodiac.aries;
    if (md >= 420 && md <= 520) return Zodiac.taurus;
    if (md >= 521 && md <= 620) return Zodiac.gemini;
    if (md >= 621 && md <= 722) return Zodiac.cancer;
    if (md >= 723 && md <= 822) return Zodiac.leo;
    if (md >= 823 && md <= 922) return Zodiac.virgo;
    if (md >= 923 && md <= 1022) return Zodiac.libra;
    if (md >= 1023 && md <= 1121) return Zodiac.scorpio;
    if (md >= 1122 && md <= 1221) return Zodiac.sagittarius;
    if (md >= 1222 || md <= 119) return Zodiac.capricorn;
    if (md >= 120 && md <= 218) return Zodiac.aquarius;
    return Zodiac.pisces;
  }
}
