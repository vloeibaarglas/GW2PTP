/// Web implementation of the browser theme-color sync. See
/// theme_color.dart for the contract.
library;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

String? _lastApplied;

/// The meta tag and body background start as the light theme's cream in
/// index.html; when the user picks the dark theme, iOS standalone paints
/// the reserved status-bar area from the page background, so both have to
/// follow the app theme or the bar stays a cream block over a dark app.
void syncBrowserThemeColor(Color color) {
  final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  if (hex == _lastApplied) return;
  _lastApplied = hex;
  final meta = web.document.querySelector('meta[name="theme-color"]');
  meta?.setAttribute('content', hex);
  web.document.body?.style.backgroundColor = hex;
}
