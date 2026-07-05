import 'dart:io';

import 'package:mason/mason.dart';
import 'package:xdevs_cli/src/bundles/base_project_bundle.dart';
import 'package:xdevs_cli/src/bundles/feature_module_bundle.dart';

/// A service to handle template generation using Mason bundles.
class MasonService {
  const MasonService();

  /// Generates the base Flutter project template.
  Future<void> generateBaseProject({
    required Directory targetDirectory,
    required String projectName,
  }) async {
    final generator = await MasonGenerator.fromBundle(baseProjectBundle);
    final target = DirectoryGeneratorTarget(targetDirectory);

    await generator.generate(
      target,
      vars: <String, dynamic>{'project_name': projectName},
      fileConflictResolution: FileConflictResolution.overwrite,
    );
  }

  /// Generates a feature module template.
  Future<void> generateFeatureModule({
    required Directory targetDirectory,
    required String projectName,
    required String featureName,
  }) async {
    final generator = await MasonGenerator.fromBundle(featureModuleBundle);
    final target = DirectoryGeneratorTarget(targetDirectory);

    await generator.generate(
      target,
      vars: <String, dynamic>{
        'project_name': projectName,
        'feature_name': featureName,
      },
      fileConflictResolution: FileConflictResolution.overwrite,
    );
  }
}
