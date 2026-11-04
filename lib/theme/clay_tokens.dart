abstract final class ClayRadius {
  static const sm = 16.0;
  static const md = 24.0;
  static const lg = 32.0;
  static const pill = 999.0;
}

abstract final class ClaySpace {
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
}

abstract final class ClayDurations {
  static const pressDown = Duration(milliseconds: 120);
  static const pressUp = Duration(milliseconds: 240);
  static const entrance = Duration(milliseconds: 460);
  static const stagger = Duration(milliseconds: 60);
  static const route = Duration(milliseconds: 240);
}

abstract final class ClaySize {
  static const border = 2.0;
  static const minTouch = 48.0;
  static const maxContentWidth = 480.0;
  static const cardMinHeight = 132.0;
  static const heroButtonHeight = 44.0;
}
