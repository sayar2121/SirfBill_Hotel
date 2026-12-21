import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import '../config/api_client.dart';

part 'windows_update_dialog.dart';
part 'windows_update_release_notes.dart';
part 'windows_update_download.dart';

Dio _getUpdaterDio() {
  final dio = Dio();
  if (!kIsWeb) {
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      },
    );
  }
  return dio;
}

class AppUpdateInfo {
  final String latestVersion;
  final String downloadUrl;
  final String releaseNotes;
  final bool isMandatory;

  AppUpdateInfo({
    required this.latestVersion,
    required this.downloadUrl,
    required this.releaseNotes,
    this.isMandatory = false,
  });

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      latestVersion: json['latest_version'] ?? json['version'] ?? '1.0.0',
      downloadUrl: json['download_url'] ?? json['url'] ?? '',
      releaseNotes: json['release_notes'] ??
          json['notes'] ??
          'General improvements and bug fixes.',
      isMandatory: json['is_mandatory'] ?? json['mandatory'] ?? false,
    );
  }
}

class WindowsAutoUpdater {
  static const String githubRepo = 'naiyo-24/SirfBill_Restraunt';

  static Future<AppUpdateInfo?> checkForUpdate() async {
    // Updates and .exe installer downloads are only applicable for Windows desktop
    if (kIsWeb || !Platform.isWindows) {
      return null;
    }

    try {
      // 1. Direct GitHub Releases check (with short 5-second timeout)
      try {
        final ghResponse = await _getUpdaterDio().get(
          'https://api.github.com/repos/$githubRepo/releases/latest',
          options: Options(
            sendTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
            headers: {
              'Accept': 'application/vnd.github.v3+json',
              'User-Agent': 'SirfBill-Updater',
            },
          ),
        );

        if (ghResponse.statusCode == 200 && ghResponse.data != null) {
          final data = ghResponse.data;
          final tagName =
              (data['tag_name'] ?? '').toString().replaceAll('v', '').trim();
          final body = (data['body'] ?? 'New release available.').toString();

          final assets = data['assets'] as List? ?? [];
          String downloadUrl = '';
          // Prefer app-update.zip for silent in-app delta update via updater.exe, fallback to Setup.exe
          for (var asset in assets) {
            final name = (asset['name'] ?? '').toString().toLowerCase();
            if (name == 'app-update.zip') {
              downloadUrl = asset['browser_download_url'] ?? '';
              break;
            }
          }
          if (downloadUrl.isEmpty) {
            for (var asset in assets) {
              final name = (asset['name'] ?? '').toString().toLowerCase();
              if (name.endsWith('.exe') && name.contains('setup')) {
                downloadUrl = asset['browser_download_url'] ?? '';
                break;
              }
            }
          }
          if (downloadUrl.isEmpty) {
            for (var asset in assets) {
              final name = (asset['name'] ?? '').toString().toLowerCase();
              if (name.endsWith('.exe')) {
                downloadUrl = asset['browser_download_url'] ?? '';
                break;
              }
            }
          }

          if (downloadUrl.isNotEmpty && tagName.isNotEmpty) {
            final packageInfo = await PackageInfo.fromPlatform();
            debugPrint(
                '[AutoUpdater] Current version: ${packageInfo.version}, Latest GitHub: $tagName');
            if (_isNewerVersion(packageInfo.version, tagName)) {
              return AppUpdateInfo(
                latestVersion: tagName,
                downloadUrl: downloadUrl,
                releaseNotes: body,
              );
            }
            return null; // Already up-to-date
          }
        }
      } catch (e) {
        debugPrint('[AutoUpdater] GitHub release check error: $e');
      }

      // 2. Secondary check via GitHub release manifest.json
      try {
        final manifestResponse = await _getUpdaterDio().get(
          'https://github.com/$githubRepo/releases/latest/download/manifest.json',
          options: Options(
            sendTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
            headers: {'User-Agent': 'SirfBill-Updater'},
          ),
        );
        if (manifestResponse.statusCode == 200 &&
            manifestResponse.data != null) {
          final mData = manifestResponse.data is Map<String, dynamic>
              ? manifestResponse.data as Map<String, dynamic>
              : (manifestResponse.data is String
                  ? jsonDecode(manifestResponse.data as String)
                      as Map<String, dynamic>
                  : <String, dynamic>{});
          final v = (mData['version'] ?? '').toString().trim();
          final pkgUrl = (mData['package_url'] ?? '').toString();
          final notes =
              (mData['release_notes'] ?? 'General improvements and bug fixes.')
                  .toString();
          if (v.isNotEmpty && pkgUrl.isNotEmpty) {
            final packageInfo = await PackageInfo.fromPlatform();
            if (_isNewerVersion(packageInfo.version, v)) {
              return AppUpdateInfo(
                latestVersion: v,
                downloadUrl: pkgUrl,
                releaseNotes: notes,
              );
            }
            return null; // Already up-to-date
          }
        }
      } catch (e) {
        debugPrint('[AutoUpdater] GitHub manifest.json check error: $e');
      }

      // 3. Fallback Backend API endpoint check (/api/app-version)
      try {
        final response = await ApiClient().dio.get(
              '/api/app-version',
              options: Options(
                sendTimeout: const Duration(seconds: 3),
                receiveTimeout: const Duration(seconds: 3),
              ),
            );
        if (response.statusCode == 200 && response.data != null) {
          final data = Map<String, dynamic>.from(response.data);
          final updateInfo = AppUpdateInfo.fromJson(data);
          final packageInfo = await PackageInfo.fromPlatform();
          if (_isNewerVersion(packageInfo.version, updateInfo.latestVersion)) {
            return updateInfo;
          }
          return null;
        }
      } catch (e) {
        debugPrint('[AutoUpdater] Backend app-version check skipped: $e');
      }

      // 4. Last resort: curl.exe with -k (bypass SSL) to fetch GitHub manifest.json
      //    Handles PCs with outdated/missing root CA certificates (CERTIFICATE_VERIFY_FAILED)
      try {
        final tempDir = await getTemporaryDirectory();
        final tempManifest = '${tempDir.path}/sirfbill_manifest_check.json';
        final curlResult = await Process.run('curl.exe', [
          '-k', // bypass SSL certificate verification
          '-s', // silent
          '-L', // follow redirects
          '--max-time', '10',
          '-o', tempManifest,
          'https://github.com/naiyo-24/SirfBill_Restraunt/releases/latest/download/manifest.json',
        ]);
        if (curlResult.exitCode == 0) {
          final f = File(tempManifest);
          if (await f.exists() && await f.length() > 10) {
            final raw = await f.readAsString();
            try {
              final mData = jsonDecode(raw) as Map<String, dynamic>;
              final v = (mData['version'] ?? '').toString().trim();
              final pkgUrl = (mData['package_url'] ?? '').toString();
              final notes = (mData['release_notes'] ??
                      'General improvements and bug fixes.')
                  .toString();
              if (v.isNotEmpty && pkgUrl.isNotEmpty) {
                final packageInfo = await PackageInfo.fromPlatform();
                debugPrint(
                    '[AutoUpdater] curl.exe manifest check: current=${packageInfo.version}, latest=$v');
                if (_isNewerVersion(packageInfo.version, v)) {
                  return AppUpdateInfo(
                      latestVersion: v,
                      downloadUrl: pkgUrl,
                      releaseNotes: notes);
                }
                return null;
              }
            } catch (parseErr) {
              debugPrint(
                  '[AutoUpdater] curl.exe manifest parse error: $parseErr');
            }
          }
        }
      } catch (e) {
        debugPrint('[AutoUpdater] curl.exe version check skipped: $e');
      }
    } catch (e) {
      debugPrint('[AutoUpdater] Update check failed: $e');
    }
    return null;
  }

  static bool _isNewerVersion(String current, String latest) {
    try {
      final cParts = current.split('+')[0].split('.').map(int.parse).toList();
      final lParts = latest.split('+')[0].split('.').map(int.parse).toList();

      for (int i = 0; i < 3; i++) {
        final c = i < cParts.length ? cParts[i] : 0;
        final l = i < lParts.length ? lParts[i] : 0;
        if (l > c) return true;
        if (l < c) return false;
      }
    } catch (_) {}
    return false;
  }

  static bool _isDialogShowing = false;

  /// Checks for updates and displays the dialog.
  /// If [showFeedbackWhenLatest] is true (e.g. when triggered manually by user click),
  /// a snackbar or alert will notify the user if their app is already up to date or if check failed.
  static Future<void> checkAndShowUpdateIfAvailable(
    BuildContext context, {
    bool showFeedbackWhenLatest = false,
  }) async {
    try {
      if (_isDialogShowing) return;
      final updateInfo = await checkForUpdate();
      if (!context.mounted) return;

      if (updateInfo != null && !_isDialogShowing) {
        await showUpdateDialog(context, updateInfo);
      } else if (showFeedbackWhenLatest) {
        final info = await PackageInfo.fromPlatform();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text('App is up to date (v${info.version})'),
                ],
              ),
              backgroundColor: const Color(0xFF10B981),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Auto-update check encountered error: $e');
      if (showFeedbackWhenLatest && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not check for updates: $e'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static Future<void> showUpdateDialog(
      BuildContext context, AppUpdateInfo info) async {
    if (_isDialogShowing) return;
    _isDialogShowing = true;
    try {
      return await showDialog<void>(
        context: context,
        barrierDismissible: !info.isMandatory,
        builder: (ctx) => _UpdateDialog(info: info),
      );
    } finally {
      _isDialogShowing = false;
    }
  }
}
