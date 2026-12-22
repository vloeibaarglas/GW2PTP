/// Real APK download (dart:io platforms). See apk_download.dart for
/// the web stub this is conditionally imported over.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'app_install.dart';

/// Downloads the release APK to the platform cache dir, verifies its
/// SHA-256 against [expectedSha] when given, and returns the file
/// path. Throws a String message on download/verification failure.
Future<String> downloadApkToFile({
  required http.Client client,
  required String url,
  required String? expectedSha,
  required void Function(double progress) onProgress,
}) async {
  // The APK must land in the platform cache dir: the FileProvider
  // serves exactly that dir, and a path outside its root makes the
  // install handoff fail (seen on device as "Could not open the
  // Android installer"). Directory.systemTemp is only the fallback —
  // it is not guaranteed to be under the provider's root.
  var downloadDir = Directory.systemTemp.path;
  try {
    downloadDir = await AppInstall.cacheDir ?? downloadDir;
  } catch (_) {
    // Channel unavailable (tests without the mock, old builds):
    // keep the fallback and let the handoff report the real result.
  }
  final request = http.Request('GET', Uri.parse(url));
  final response = await client.send(request);
  if (response.statusCode != 200) {
    throw 'Download failed (HTTP ${response.statusCode}).';
  }
  final total = response.contentLength ?? -1;
  final file = File('$downloadDir/gw2-ptp-update.apk');
  final sink = file.openWrite();
  var received = 0;
  await for (final chunk in response.stream) {
    sink.add(chunk);
    received += chunk.length;
    if (total > 0) {
      onProgress(received / total);
    }
  }
  await sink.close();
  if (expectedSha != null) {
    final actual = sha256.convert(await file.readAsBytes()).toString();
    if (actual != expectedSha) {
      await file.delete();
      throw 'Download failed the SHA-256 check — deleted, not installed.';
    }
  }
  return file.path;
}
