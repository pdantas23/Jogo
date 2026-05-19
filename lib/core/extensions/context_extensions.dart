import 'package:flutter/material.dart';

/// Extensões de conveniência sobre [BuildContext].
extension ContextExtensions on BuildContext {
  /// Atalho para [Theme.of(context)].
  ThemeData get theme => Theme.of(this);

  /// Atalho para [MediaQuery.of(context).size].
  Size get screenSize => MediaQuery.of(this).size;

  /// Atalho para [MediaQuery.of(context).size.width].
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Atalho para [MediaQuery.of(context).size.height].
  double get screenHeight => MediaQuery.of(this).size.height;
}
