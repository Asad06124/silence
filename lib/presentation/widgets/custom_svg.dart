import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomSvg extends StatelessWidget {
  final String? name;
  final Color? color;
  final double? height, width;

  const CustomSvg({
    super.key,
    this.name,
    this.color,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    if (name == null) return const SizedBox.shrink();

    return SvgPicture.asset(
      "assets/icons/$name.svg",
      color: color,
      height: height,
      width: width,
    );
  }
}
