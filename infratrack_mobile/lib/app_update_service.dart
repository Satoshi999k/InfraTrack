import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api_service.dart';

typedef InstalledBuildNumberLoader = Future<int> Function();
typedef AppUpdateUrlOpener = Future<bool> Function(Uri uri);

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
    required this.releaseNotes,
  });

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    final buildNumber = json['buildNumber'];
    final rawApkUrl = json['apkUrl'];
    final releaseNotes = json['releaseNotes'] ?? '';

    if (version is! String || version.trim().isEmpty) {
      throw const FormatException('Update version is missing.');
    }
    if (buildNumber is! int || buildNumber < 1) {
      throw const FormatException('Update build number is invalid.');
    }
    if (rawApkUrl is! String || rawApkUrl.trim().isEmpty) {
      throw const FormatException('Update APK URL is missing.');
    }
    if (releaseNotes is! String) {
      throw const FormatException('Update release notes are invalid.');
    }

    final apkUrl = Uri.tryParse(rawApkUrl.trim());
    if (apkUrl == null ||
        apkUrl.scheme != 'https' ||
        apkUrl.host.isEmpty ||
        apkUrl.userInfo.isNotEmpty) {
      throw const FormatException('Update APK URL must use HTTPS.');
    }

    return AppUpdateInfo(
      version: version.trim(),
      buildNumber: buildNumber,
      apkUrl: apkUrl,
      releaseNotes: releaseNotes.trim(),
    );
  }

  final String version;
  final int buildNumber;
  final Uri apkUrl;
  final String releaseNotes;
}

class AppUpdateService {
  factory AppUpdateService({
    http.Client? client,
    InstalledBuildNumberLoader? installedBuildNumberLoader,
    AppUpdateUrlOpener? urlOpener,
  }) => AppUpdateService._(
    client,
    installedBuildNumberLoader ?? _loadInstalledBuildNumber,
    urlOpener ?? _openUrlExternally,
  );

  AppUpdateService._(
    this._client,
    this._installedBuildNumberLoader,
    this._urlOpener,
  );

  static const _requestTimeout = Duration(seconds: 4);

  final http.Client? _client;
  final InstalledBuildNumberLoader _installedBuildNumberLoader;
  final AppUpdateUrlOpener _urlOpener;

  Future<AppUpdateInfo?> checkForUpdate() async {
    final endpoint = Uri.parse('$apiBaseUrl/mobile/app-update');

    try {
      final response = await (_client?.get(endpoint) ?? http.get(endpoint))
          .timeout(_requestTimeout);
      if (response.statusCode != 200) {
        debugPrint(
          'InfraTrack update check returned HTTP ${response.statusCode}.',
        );
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Update response must be a JSON object.');
      }

      final update = AppUpdateInfo.fromJson(decoded);
      final installedBuildNumber = await _installedBuildNumberLoader();
      return update.buildNumber > installedBuildNumber ? update : null;
    } on http.ClientException catch (error) {
      debugPrint('InfraTrack update request failed: $error');
      return null;
    } on TimeoutException catch (error) {
      debugPrint('InfraTrack update request timed out: $error');
      return null;
    } on FormatException catch (error) {
      debugPrint('InfraTrack update response is invalid: $error');
      return null;
    } on PlatformException catch (error) {
      debugPrint('Could not read the installed app build: $error');
      return null;
    }
  }

  Future<void> openUpdate(AppUpdateInfo update) async {
    final opened = await _urlOpener(update.apkUrl);
    if (!opened) {
      throw StateError('Could not open the APK download link.');
    }
  }

  static Future<int> _loadInstalledBuildNumber() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final buildNumber = int.tryParse(packageInfo.buildNumber);
    if (buildNumber == null || buildNumber < 1) {
      throw const FormatException('Installed app build number is invalid.');
    }
    return buildNumber;
  }

  static Future<bool> _openUrlExternally(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}
