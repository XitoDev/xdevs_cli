import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:xdevs_cli/src/config/cli_options.dart';
import 'package:xdevs_cli/src/version.dart';

const projectManifestFileName = '.xdevs_cli.json';

class ProjectManifest {
  const ProjectManifest({
    required this.projectName,
    required this.stateManagement,
    required this.ui,
    this.generatorVersion = packageVersion,
  });

  factory ProjectManifest.fromJson(Map<String, dynamic> json) {
    return ProjectManifest(
      projectName: json['projectName'] as String? ?? '',
      stateManagement:
          stateManagementFrom(json['stateManagement'] as String?) ??
          StateManagement.riverpod,
      ui: uiStyleFrom(json['ui'] as String?) ?? UiStyle.adaptive,
      generatorVersion: json['generatorVersion'] as String? ?? packageVersion,
    );
  }

  final String projectName;
  final StateManagement stateManagement;
  final UiStyle ui;
  final String generatorVersion;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schemaVersion': 1,
      'generatorVersion': generatorVersion,
      'projectName': projectName,
      'stateManagement': stateManagement.value,
      'ui': ui.value,
    };
  }
}

class ProjectManifestStore {
  const ProjectManifestStore();

  File fileIn(Directory projectRoot) =>
      File(p.join(projectRoot.path, projectManifestFileName));

  ProjectManifest? read(Directory projectRoot) {
    final file = fileIn(projectRoot);
    if (!file.existsSync()) return null;
    try {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map) {
        return ProjectManifest.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  void write(Directory projectRoot, ProjectManifest manifest) {
    fileIn(projectRoot).writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(manifest.toJson()),
    );
  }
}
