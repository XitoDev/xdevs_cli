import 'dart:io';

import 'package:mason/mason.dart';
import 'package:xdevs_cli/src/bundles/base_project_bundle.dart';
import 'package:xdevs_cli/src/bundles/feature_module_bundle.dart';
import 'package:xdevs_cli/src/config/cli_options.dart';

/// A service to handle template generation using Mason bundles.
class MasonService {
  const MasonService();

  /// Generates the base Flutter project template.
  Future<void> generateBaseProject({
    required Directory targetDirectory,
    required String projectName,
    required StateManagement stateManagement,
    required UiStyle ui,
  }) async {
    final generator = await MasonGenerator.fromBundle(baseProjectBundle);
    await generator.generate(
      DirectoryGeneratorTarget(targetDirectory),
      vars: <String, dynamic>{
        'project_name': projectName,
        ..._templateVars(stateManagement, ui),
      },
      fileConflictResolution: FileConflictResolution.overwrite,
    );
  }

  /// Generates a feature module template.
  Future<void> generateFeatureModule({
    required Directory targetDirectory,
    required String projectName,
    required String featureName,
    required StateManagement stateManagement,
    required UiStyle ui,
  }) async {
    final generator = await MasonGenerator.fromBundle(featureModuleBundle);
    await generator.generate(
      DirectoryGeneratorTarget(targetDirectory),
      vars: <String, dynamic>{
        'project_name': projectName,
        'feature_name': featureName,
        ..._templateVars(stateManagement, ui),
      },
      fileConflictResolution: FileConflictResolution.overwrite,
    );
  }

  Map<String, dynamic> _templateVars(
    StateManagement stateManagement,
    UiStyle ui,
  ) {
    return <String, dynamic>{
      'is_riverpod': stateManagement == StateManagement.riverpod,
      'is_minimal_mvn': stateManagement == StateManagement.minimalMvn,
      'ui_material': ui == UiStyle.material,
      'ui_cupertino': ui == UiStyle.cupertino,
      'ui_adaptive': ui == UiStyle.adaptive,
    };
  }
}
