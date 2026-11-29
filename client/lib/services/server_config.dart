import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import 'server_addresses_fallback.dart'
    if (dart.library.io) 'server_addresses_io.dart';

/// Resolves the API address at startup so the Android app follows the device's
/// current network instead of a hard-coded PC IP.
class ServerConfig {
  static const _overrideKey = 'classmate_api_base_url';
  static const _lastDiscoveredKey = 'classmate_api_last_discovered';
  static const _probeTimeout = Duration(milliseconds: 400);
  static const _manualTimeout = Duration(seconds: 3);
  static const _batchSize = 48;

  /// Stored manual override → (debug only) cached/discovered LAN address →
  /// build-time fallback.
  ///
  /// Release builds never silently connect to a probed host; they stay on the
  /// build default until the user reviews and saves an address in Server
  /// settings. Debug builds auto-detect so `flutter run` on a phone works.
  static Future<String> resolve() async {
    final override = await loadOverride();
    if (override != null) return override;

    if (kDebugMode) {
      final cached = await loadLastDiscovered();
      if (cached != null) return cached;
      final discovered = await discover();
      if (discovered != null) return discovered;
    }
    return AppConfig.apiBaseUrl;
  }

  static Future<String?> loadOverride() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_overrideKey);
    if (value == null || value.trim().isEmpty) return null;
    return normalizeBaseUrl(value);
  }

  static Future<void> saveOverride(String baseUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_overrideKey, normalizeBaseUrl(baseUrl));
  }

  static Future<void> clearOverride() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_overrideKey);
  }

  /// Last debug-discovered address, reused so later launches skip the scan.
  static Future<String?> loadLastDiscovered() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_lastDiscoveredKey);
    if (value == null || value.trim().isEmpty) return null;
    try {
      return normalizeBaseUrl(value);
    } on FormatException {
      await clearLastDiscovered();
      return null;
    }
  }

  static Future<void> clearLastDiscovered() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastDiscoveredKey);
  }

  /// Accepts `192.168.5.234:3000`, `http://192.168.5.234:3000` and URLs that
  /// already include `/api`, always returning a clean `<scheme>://host/api`.
  static String normalizeBaseUrl(String input) {
    var value = input.trim();
    if (value.isEmpty || value.contains(RegExp(r'\s'))) {
      throw const FormatException('Enter the server address.');
    }
    if (!value.contains('://')) value = 'http://$value';

    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const FormatException('Use an address like http://192.168.5.234:3000/api');
    }

    var path = uri.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (path.isEmpty) path = '/api';

    return uri.replace(path: path, query: null, fragment: null).toString();
  }

  /// Probes `/api/health` on every host of the device's LAN subnet in parallel
  /// batches. Returns `null` when the API is offline or not on this network.
  static Future<String?> discover() async {
    final configured = Uri.parse(AppConfig.apiBaseUrl);
    final port = configured.port == 0
        ? (configured.scheme == 'https' ? 443 : 80)
        : configured.port;
    final scheme = configured.scheme == 'https' ? 'https' : 'http';

    final candidates = <String>{};
    for (final address in (await deviceLanIpv4s()).take(2)) {
      for (final host in hostsInSubnet(address, skip: address)) {
        candidates.add('$scheme://$host:$port/api');
      }
    }
    if (candidates.isEmpty) return null;

    final urls = candidates.toList();
    for (var offset = 0; offset < urls.length; offset += _batchSize) {
      final batch = urls.skip(offset).take(_batchSize).toList();
      final results = await Future.wait(
        batch.map(
          (url) => isReachable(url, timeout: _probeTimeout),
        ),
      );
      for (var index = 0; index < results.length; index++) {
        if (results[index]) {
          final found = batch[index];
          if (kDebugMode) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_lastDiscoveredKey, found);
          }
          return found;
        }
      }
    }
    return null;
  }

  static Future<bool> isReachable(
    String baseUrl, {
    Duration timeout = _manualTimeout,
  }) async {
    try {
      final uri = Uri.parse('${normalizeBaseUrl(baseUrl)}/health');
      final response = await http.get(uri).timeout(timeout);
      if (response.statusCode != 200) return false;
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> &&
          decoded['service'] == 'classmate-api';
    } catch (_) {
      return false;
    }
  }

  static List<String> hostsInSubnet(String address, {String? skip}) {
    final parts = address.split('.').map(int.parse).toList();
    if (parts.length != 4) return const <String>[];

    final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
    final hosts = <String>[];
    for (var host = 1; host <= 254; host++) {
      final candidate = '$prefix.$host';
      if (candidate != skip) hosts.add(candidate);
    }
    return hosts;
  }
}
