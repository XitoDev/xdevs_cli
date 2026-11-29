import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:xdevs_cli/src/config/cli_config.dart';

class CliConfigStore {
  CliConfigStore({String? appName}) : _appName = appName ?? 'xdevs_cli';

  final String _appName;

  Future<CliConfig?> read() async {
    final file = File(_configFilePath);
    if (!file.existsSync()) {
      return null;
    }

    try {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map) {
        return CliConfig.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> write(CliConfig config) async {
    final file = File(_configFilePath);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(config.toJson()),
    );
  }

  String get _configFilePath {
    final configDirectory = _configDirectory;
    return p.join(configDirectory.path, 'config.json');
  }

  Directory get _configDirectory {
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null && appData.isNotEmpty) {
        return Directory(p.join(appData, _appName));
      }
    }

    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      return Directory(p.join(home, '.config', _appName));
    }

    return Directory(p.join(Directory.current.path, '.$_appName'));
  }
}
