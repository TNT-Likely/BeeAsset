// BeeScaffold —— 带统一 StatusBar 样式、背景色、SafeArea 的 Scaffold 封装。
// 所有 feature 页面的根 widget 都应该用它，避免到处写 SystemChrome/SafeArea。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/bee_color_tokens.dart';

class BeeScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  /// 是否用 scaffoldBg 以外的自定义背景（如欢迎页的深色）。
  final Color? backgroundColor;

  /// 是否让 body 自动加 SafeArea（默认 true）。
  final bool safeArea;

  /// 首屏 / 底部的 StatusBar 样式。默认跟随主题：亮背景用 dark icons。
  final SystemUiOverlayStyle? overlayStyle;

  const BeeScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.safeArea = true,
    this.overlayStyle,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final style = overlayStyle ??
        (brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark);

    final child = safeArea ? SafeArea(child: body) : body;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: style,
      child: Scaffold(
        appBar: appBar,
        body: child,
        backgroundColor: backgroundColor ?? context.beeColors.bg,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
