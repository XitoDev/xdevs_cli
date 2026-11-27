import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/core/mason_service.dart';

/// {@template create_feature_command}
/// Creates a feature module inside an existing Flutter project.
/// {@endtemplate}
class CreateFeatureCommand extends Command<int> {
  /// {@macro create_feature_command}
  CreateFeatureCommand({
    required Logger logger,
    required String commandName,
    CliConfigStore? configStore,
    MasonService? masonService,
  }) : _logger = logger,
       _commandName = commandName,
       _configStore = configStore ?? CliConfigStore(),
       _masonService = masonService ?? const MasonService() {
    argParser
      ..addOption(
        'directory',
        help: 'Base directory used to locate an existing Flutter project.',
      )
      ..addOption(
        'state-management',
        abbr: 's',
        help: 'State management to use for the feature (riverpod, bloc, cubit).',
        allowed: ['riverpod', 'bloc', 'cubit'],
      );
  }

  final Logger _logger;
  final String _commandName;
  final CliConfigStore _configStore;
  final MasonService _masonService;

  @override
  String get description =>
      'Create one or more features using the local feature brick '
      '(comma-separated names allowed). Example: xdevs_cli feature '
      'foo,bar,baz. Existing features will be skipped and reported.';

  @override
  String get name => _commandName;

  @override
  String get invocation =>
      'xdevs_cli $_commandName <feature_name[,feature_name2,...]>';

  @override
  String get usage {
    final base = super.usage;
    final examples = '''
Examples:
  # Create a single feature
  xdevs_cli $_commandName my_feature

  # Create multiple features (comma-separated):
  xdevs_cli $_commandName feature_one,feature_two,feature_three
''';
    return '$base\n$examples';
  }

  @override
  Future<int> run() async {
    final results = argResults;
    if (results == null) {
      throw StateError('Feature command arguments were not initialized.');
    }
    return runWithResults(results);
  }

  Future<int> runWithResults(ArgResults featureResults) async {
    final raw = featureResults.rest.isNotEmpty
        ? featureResults.rest.join(' ')
        : null;
    if (raw == null || raw.trim().isEmpty) {
      _logger
        ..err('Missing required argument: <feature_name>.')
        ..info(usage);
      return ExitCode.usage.code;
    }

    final names = raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (names.isEmpty) {
      _logger
        ..err('Missing required argument: <feature_name>.')
        ..info(usage);
      return ExitCode.usage.code;
    }

    final directoryArg = _stringArgFrom(featureResults, 'directory');
    final baseDirectory = directoryArg == null
        ? Directory.current
        : Directory(p.normalize(directoryArg));

    if (!baseDirectory.existsSync()) {
      _logger.err('Base directory does not exist: ${baseDirectory.path}');
      return ExitCode.usage.code;
    }

    final projectRoot = await _resolveFlutterProjectRoot(baseDirectory);
    if (projectRoot == null) {
      _logger.err(
        'No Flutter project found. Run this command inside a Flutter project '
        'or inside its lib/ folder, or pass --directory pointing inside the '
        'project.',
      );
      return ExitCode.usage.code;
    }

    final projectName = _readProjectName(projectRoot);
    if (projectName == null || projectName.isEmpty) {
      _logger.err(
        'Could not read the Flutter package name from '
        '${p.join(projectRoot.path, 'pubspec.yaml')}.',
      );
      return ExitCode.data.code;
    }

    final existingConfig =
        await _configStore.read() ??
        const CliConfig(
          org: 'com.example',
          platforms: 'android,ios,linux,macos,web,windows',
        );

    final smArg = _stringArgFrom(featureResults, 'state-management');
    final stateManagement =
        smArg != null
            ? StateManagement.fromString(smArg)
            : existingConfig.stateManagement;

    var createdCount = 0;
    final skipped = <String>[];
    final invalid = <String>[];

    for (final rawName in names) {
      final featureName = rawName.trim();
      if (!_isValidName(featureName)) {
        invalid.add(featureName);
        _logger.err(
          'Invalid feature name "$featureName". Use lowercase snake_case.',
        );
        continue;
      }

      final featureDirectory = Directory(
        p.join(projectRoot.path, 'lib', 'features', featureName),
      );
      if (featureDirectory.existsSync()) {
        skipped.add(featureName);
        _logger.info(
          'Feature already exists: ${featureDirectory.path} (skipped)',
        );
        continue;
      }

      final generateProgress = _logger.progress(
        'Generating $featureName feature',
      );
      try {
        await _masonService.generateFeatureModule(
          targetDirectory: projectRoot,
          projectName: projectName,
          featureName: featureName,
          stateManagement: stateManagement,
        );
      } on Exception catch (error) {
        generateProgress.fail();
        _logger.err('Failed to generate feature $featureName: $error');
        continue;
      }
      generateProgress.complete('Generated $featureName feature');
      _logger.success('Feature "$featureName" created successfully.');
      createdCount++;
    }

    if (createdCount > 0) {
      _logger.info('Created $createdCount feature(s).');
    }
    if (skipped.isNotEmpty) {
      _logger.info('Skipped existing features: ${skipped.join(', ')}');
    }
    if (invalid.isNotEmpty) {
      _logger.info('Invalid feature names skipped: ${invalid.join(', ')}');
    }

    return ExitCode.success.code;
  }

  bool _isValidName(String value) {
    return RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value);
  }

  String? _stringArgFrom(ArgResults? results, String name) {
    final value = results?[name] as String?;
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }

  Future<Directory?> _resolveFlutterProjectRoot(
    Directory startDirectory,
  ) async {
    var currentDirectory = startDirectory;
    while (true) {
      if (_isFlutterProjectRoot(currentDirectory)) {
        return currentDirectory;
      }

      final parentDirectory = currentDirectory.parent;
      if (parentDirectory.path == currentDirectory.path) {
        return null;
      }

      currentDirectory = parentDirectory;
    }
  }

  bool _isFlutterProjectRoot(Directory directory) {
    final pubspec = File(p.join(directory.path, 'pubspec.yaml'));
    final libDirectory = Directory(p.join(directory.path, 'lib'));
    return pubspec.existsSync() && libDirectory.existsSync();
  }

  String? _readProjectName(Directory projectRoot) {
    final pubspec = File(p.join(projectRoot.path, 'pubspec.yaml'));
    if (!pubspec.existsSync()) {
      return null;
    }

    final match = RegExp(
      r'^name:\s*(.+)$',
      multiLine: true,
    ).firstMatch(pubspec.readAsStringSync());
    return match?.group(1)?.trim();
  }
}
