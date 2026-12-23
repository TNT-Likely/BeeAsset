// 蜜蜂 logo 图形 —— 设计稿 BeeLogo 的 Flutter 封装。
// 来源：`assets/icon/bee_logo.svg`（与 primitives.jsx 原版 1:1 对齐）。
//
// 使用场景：Onboarding slide 1、Login（未来 W2+）、Loading splash、Pro 徽章等。
// 多处想用同一个 logo 的地方都走这个 widget，避免散落 SvgPicture.asset 调用。

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BeeLogoMark extends StatelessWidget {
  /// logo 方形尺寸。默认 72。
  final double size;

  const BeeLogoMark({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icon/bee_logo.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
