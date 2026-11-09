import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class ClayText {
  static const _display = 'Fredoka';
  static const _body = 'Nunito';

  static const headline = TextStyle(
    fontFamily: _display,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.3,
  );

  static const title = TextStyle(
    fontFamily: _display,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );

  static const cardTitle = TextStyle(
    fontFamily: _display,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );

  static const cardTitleSm = TextStyle(
    fontFamily: _display,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );

  static const button = TextStyle(
    fontFamily: _display,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static const buttonLg = TextStyle(
    fontFamily: _display,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static const caption = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.35,
    letterSpacing: 0.1,
  );

  static const label = TextStyle(
    fontFamily: _display,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.4,
    letterSpacing: 0.8,
  );

  static const badge = TextStyle(
    fontFamily: _display,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.2,
  );

  // TOD (Truth or Dare) Inter Styles
  static TextStyle get todTag => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 3.0,
    height: 1.2,
  );

  static TextStyle get todPrompt => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle get todButton => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
}
