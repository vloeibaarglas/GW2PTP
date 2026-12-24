/// Native stub for the web theme-color sync: there is no browser chrome
/// to tint off-web. The real implementation lives in theme_color_web.dart
/// behind a conditional import, so package:web never reaches the native
/// compilers.
library;

import 'package:material_ui/material_ui.dart';

/// Tints the browser chrome (iOS standalone status-bar area, Android
/// Chrome toolbar) to [color] so it reads as a continuous block with the
/// app bar. No-op off-web.
void syncBrowserThemeColor(Color color) {}
