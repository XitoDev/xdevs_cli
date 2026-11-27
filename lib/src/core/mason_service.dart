import 'dart:io';

import 'package:mason/mason.dart';
import 'package:xdevs_cli/src/bundles/base_project_bundle.dart';
import 'package:xdevs_cli/src/bundles/feature_module_bundle.dart';
import 'package:xdevs_cli/src/config/cli_config.dart';

/// A service to handle template generation using Mason bundles.
class MasonService {
  const MasonService();

  /// Generates the base Flutter project template.
  Future<void> generateBaseProject({
    required Directory targetDirectory,
    required String projectName,
    StateManagement stateManagement = StateManagement.riverpod,
    String? uiLibrary,
  }) async {
    final generator = await MasonGenerator.fromBundle(baseProjectBundle);
    final target = DirectoryGeneratorTarget(targetDirectory);
    final vars = <String, dynamic>{
      'project_name': projectName,
      'use_riverpod': stateManagement == StateManagement.riverpod,
      'use_bloc': stateManagement == StateManagement.bloc,
      'use_cubit': stateManagement == StateManagement.cubit,
      'use_material': uiLibrary == 'material',
      'use_cupertino': uiLibrary == 'cupertino',
    };

    await generator.generate(
      target,
      vars: vars,
      fileConflictResolution: FileConflictResolution.overwrite,
    );

    await generator.hooks.postGen(
      vars: vars,
      workingDirectory: targetDirectory.path,
    );
  }

  /// Generates a feature module template.
  Future<void> generateFeatureModule({
    required Directory targetDirectory,
    required String projectName,
    required String featureName,
    StateManagement stateManagement = StateManagement.riverpod,
  }) async {
    final generator = await MasonGenerator.fromBundle(featureModuleBundle);
    final target = DirectoryGeneratorTarget(targetDirectory);
    final vars = <String, dynamic>{
      'project_name': projectName,
      'feature_name': featureName,
      'use_riverpod': stateManagement == StateManagement.riverpod,
      'use_bloc': stateManagement == StateManagement.bloc,
      'use_cubit': stateManagement == StateManagement.cubit,
    };

    await generator.generate(
      target,
      vars: vars,
      fileConflictResolution: FileConflictResolution.overwrite,
    );

    await generator.hooks.postGen(
      vars: vars,
      workingDirectory: targetDirectory.path,
    );
  }
}
