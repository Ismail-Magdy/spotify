import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/app_strings.dart';

class CustomText extends StatelessWidget {
  const CustomText({
    super.key,
    required this.text,
    required this.color,
    required this.size,
    required this.weight,
    this.textAlign = .center,
    this.maxLines = 1,
    this.overflow,
  });
  final String text;
  final Color color;
  final double size;
  final FontWeight weight;
  final int maxLines;
  final TextAlign textAlign;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: TextStyle(
        color: color,
        fontSize: size.sp,
        fontWeight: weight,
        fontFamily: AppStrings.fontFamily,
      ),
    );
  }
}
