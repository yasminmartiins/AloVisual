import 'package:flutter/widgets.dart';

/// Tamanhos de tela usados para adaptar o layout.
///
/// - compact: celular (menos de 600 px de largura)
/// - medium: tablet ou janela estreita (600 a 1023 px)
/// - expanded: notebook e desktop (1024 px ou mais)
enum ScreenSize { compact, medium, expanded }

extension ResponsiveContext on BuildContext {
  ScreenSize get screenSize {
    final width = MediaQuery.sizeOf(this).width;
    if (width >= 1024) return ScreenSize.expanded;
    if (width >= 600) return ScreenSize.medium;
    return ScreenSize.compact;
  }

  bool get isCompact => screenSize == ScreenSize.compact;
  bool get isExpanded => screenSize == ScreenSize.expanded;
}
