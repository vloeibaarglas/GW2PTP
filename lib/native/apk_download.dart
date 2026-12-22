/// Web stub for the APK download: browsers have no file system to
/// download an APK into and no installer to hand it to, and the web
/// build is always current anyway. The real implementation lives in
/// apk_download_io.dart behind a conditional import, so dart:io never
/// reaches the web compiler.
library;

import 'package:http/http.dart' as http;

/// Downloads the release APK to the platform cache dir, verifies its
/// SHA-256 against [expectedSha] when given, and returns the file
/// path. Throws a String message on download/verification failure.
Future<String> downloadApkToFile({
  required http.Client client,
  required String url,
  required String? expectedSha,
  required void Function(double progress) onProgress,
}) {
  throw UnsupportedError('APK download is Android-only');
}
