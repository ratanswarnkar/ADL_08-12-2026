import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_sizing.dart';

class AspectSize {
  static double scale(BuildContext context, double size) {
    final isAndroid = ScreenSize.isAndroid;
    final width = isAndroid ? ScreenSize.width : ScreenSize.width / 1.4;
    return size * (width / 375.0);
  }
}

class TextStyles {
  static TextStyle heading1(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 28),
    fontWeight: FontWeight.bold,
  );
  static TextStyle heading2(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 22),
    fontWeight: FontWeight.w700,
  );
  static TextStyle heading3(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 19),
    fontWeight: FontWeight.w700,
  );
  static TextStyle heading4(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 17),
    fontWeight: FontWeight.w700,
  );
  static TextStyle body(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 15),
    fontWeight: FontWeight.normal,
  );
  static TextStyle body1(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 13.5),
    fontWeight: FontWeight.normal,
    height: 1,
  );
  static TextStyle button(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 16),
    fontWeight: FontWeight.w600,
    letterSpacing: 1.1,
  );

  static TextStyle viewAllBtn(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 12),
    fontWeight: FontWeight.w600,
    // letterSpacing: 1.1,
  );
  static TextStyle caption(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 11),
    fontWeight: FontWeight.w400,
    color: Colors.grey,
  );
  static TextStyle caption2(BuildContext context) => GoogleFonts.nunito(
    fontSize: AspectSize.scale(context, 9),
    fontWeight: FontWeight.w400,
    color: Colors.grey,
  );
}
