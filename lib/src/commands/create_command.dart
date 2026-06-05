import 'dart:io';
import 'dart:isolate';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:mason/mason.dart';
import 'package:path/path.dart' as p;

import 'package:xdevs_cli/src/config/cli_config_store.dart';

const commonDependencies = <String>[
  'flutter_riverpod',
  'freezed_annotation',
  'go_router',
  'json_annotation',
  'riverpod_annotation',
];

const commonDevDependencies = <String>[
  'build_runner',
  'flutter_lints',
  'freezed',
  'json_serializable',
  'riverpod_generator',
];

/// {@template create_command}
/// Creates a new Flutter project using the current Flutter SDK and then
/// overlays the local Mason template on top.
/// {@endtemplate}
class CreateCommand extends Command<int> {
  /// {@macro create_command}
  CreateCommand({required Logger logger, CliConfigStore? configStore})
    : _logger = logger,
      _configStore = configStore ?? CliConfigStore() {
    final featureParser = ArgParser()
      ..addOption(
        'directory',
        help: 'Base directory used to locate an existing Flutter project.',
      )
      ..addFlag(
        'help',
        abbr: 'h',
        negatable: false,
        help:
            'Show help for the feature subcommand. Feature names can be '
            'provided as a comma-separated list, e.g. "foo,bar".',
      );
    argParser
      ..addCommand('feature', featureParser)
      ..addCommand('f', featureParser)
      ..addOption(
        'directory',
        help: 'Base directory where the Flutter project will be created.',
      )
      ..addOption(
        'description',
        abbr: 'd',
        help: 'Project description.',
      )
      ..addOption(
        'platforms',
        abbr: 'p',
        help: 'Comma-separated platforms to generate.',
      )
      ..addOption(
        'org',
        abbr: 'o',
        help: 'Reverse-domain organization name.',
      );
  }

  final Logger _logger;
  final CliConfigStore _configStore;

  @override
  String get description =>
      'Create a new Flutter project from the current Flutter SDK.';

  @override
  String get name => 'create';

  @override
  String get invocation => 'xdevs_cli create <project_name>';

  @override
  Future<int> run() async {
    final subcommand = argResults?.command?.name;
    final featureResults = argResults?.command;
    if ((subcommand == 'feature' || subcommand == 'f') &&
        featureResults != null) {
      return _runFeatureCommand(featureResults);
    }

    final projectName = argResults?.rest.isNotEmpty == true
        ? argResults!.rest.first
        : null;
    if (projectName == null || projectName.trim().isEmpty) {
      _logger
        ..err('Missing required argument: <project_name>.')
        ..info(usage);
      return ExitCode.usage.code;
    }

    final normalizedProjectName = projectName.trim();
    if (!_isValidProjectName(normalizedProjectName)) {
      _logger.err(
        'Invalid project name "$normalizedProjectName". '
        'Use lowercase snake_case.',
      );
      return ExitCode.usage.code;
    }

    final directoryArg = _stringArg('directory');
    final baseDirectory = directoryArg == null
        ? Directory.current
        : Directory(p.normalize(directoryArg));

    if (!baseDirectory.existsSync()) {
      _logger.err('Base directory does not exist: ${baseDirectory.path}');
      return ExitCode.usage.code;
    }

    final existingConfig = await _configStore.read();
    final org = _stringArg('org') ?? existingConfig?.org ?? 'com.example';
    final platforms =
        _stringArg('platforms') ??
        existingConfig?.platforms ??
        'android,ios,linux,macos,web,windows';
    final description =
        _stringArg('description') ??
        'A new Flutter project made with xdevs-cli.';

    final targetDirectory = Directory(
      p.normalize(p.join(baseDirectory.path, normalizedProjectName)),
    );

    if (targetDirectory.existsSync()) {
      _logger.err('Target directory already exists: ${targetDirectory.path}');
      return ExitCode.usage.code;
    }

    final createProgress = _logger.progress('Creating Flutter project');
    final createResult = await _runProcess(
      'flutter',
      <String>[
        'create',
        '--no-pub',
        '--org',
        org,
        '--platforms',
        platforms,
        '--description',
        description,
        normalizedProjectName,
      ],
      workingDirectory: baseDirectory.path,
    );
    if (createResult.exitCode != ExitCode.success.code) {
      createProgress.fail();
      _logger.err(_processError(createResult, 'flutter create failed.'));
      return createResult.exitCode;
    }
    createProgress.complete('Created $normalizedProjectName');

    final brickPath = p.join(
      await _packageRootPath(),
      'bin',
      'bricks',
      'base_project',
    );
    final generator = await MasonGenerator.fromBrick(Brick.path(brickPath));

    final templateProgress = _logger.progress('Applying project template');
    try {
      final target = DirectoryGeneratorTarget(targetDirectory);
      await generator.generate(
        target,
        vars: <String, dynamic>{'project_name': normalizedProjectName},
        fileConflictResolution: FileConflictResolution.overwrite,
      );
    } on Exception catch (error) {
      templateProgress.fail();
      _logger.err('Failed to apply template: $error');
      return ExitCode.software.code;
    }
    templateProgress.complete('Applied project template');

    final dependenciesProgress = _logger.progress(
      'Adding common dependencies',
    );
    final dependenciesResult = await _addPackages(
      workingDirectory: targetDirectory.path,
      packageNames: commonDependencies,
    );
    if (dependenciesResult.exitCode != ExitCode.success.code) {
      dependenciesProgress.fail();
      _logger.err(
        _processError(
          dependenciesResult,
          'flutter pub add failed for dependencies.',
        ),
      );
      return dependenciesResult.exitCode;
    }
    dependenciesProgress.complete('Added common dependencies');

    final devDependenciesProgress = _logger.progress(
      'Adding common dev dependencies',
    );
    final devDependenciesResult = await _addPackages(
      workingDirectory: targetDirectory.path,
      packageNames: commonDevDependencies,
      devDependency: true,
    );
    if (devDependenciesResult.exitCode != ExitCode.success.code) {
      devDependenciesProgress.fail();
      _logger.err(
        _processError(
          devDependenciesResult,
          'flutter pub add failed for dev dependencies.',
        ),
      );
      return devDependenciesResult.exitCode;
    }
    devDependenciesProgress.complete('Added common dev dependencies');

    final buildRunnerProgress = _logger.progress('Running build_runner');
    final buildRunnerResult = await _runProcess(
      'dart',
      const <String>['run', 'build_runner', 'build', '-d'],
      workingDirectory: targetDirectory.path,
    );
    if (buildRunnerResult.exitCode != ExitCode.success.code) {
      buildRunnerProgress.fail();
      _logger.err(_processError(buildRunnerResult, 'build_runner failed.'));
      return buildRunnerResult.exitCode;
    }
    buildRunnerProgress.complete('Generated code');

    _logger
      ..success('Project "$normalizedProjectName" created successfully.')
      ..info('Next steps:')
      ..info('  cd ${targetDirectory.path}')
      ..info('  flutter run')
      ..info('')
      ..info('  # Create a new feature inside the project:')
      ..info('  xdevs_cli create feature <feature_name>')
      ..info('  # Short alias:')
      ..info('  xdevs_cli create f <feature_name>');
    return ExitCode.success.code;
  }

  bool _isValidProjectName(String value) {
    return RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value);
  }

  String? _stringArg(String name) {
    return _stringArgFrom(argResults, name);
  }

  String? _stringArgFrom(ArgResults? results, String name) {
    final value = results?[name] as String?;
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }

  String _processError(ProcessResult result, String fallbackMessage) {
    final stderr = result.stderr.toString().trim();
    return stderr.isEmpty ? fallbackMessage : stderr;
  }

  Future<ProcessResult> _addPackages({
    required String workingDirectory,
    required List<String> packageNames,
    bool devDependency = false,
  }) {
    return _runProcess(
      'flutter',
      <String>[
        'pub',
        'add',
        if (devDependency) '--dev',
        ...packageNames,
      ],
      workingDirectory: workingDirectory,
    );
  }

  Future<ProcessResult> _runProcess(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async {
    try {
      return Process.run(
        executable,
        arguments,
        workingDirectory: workingDirectory,
        runInShell: true,
      );
    } on ProcessException catch (error) {
      return ProcessResult(
        0,
        ExitCode.software.code,
        '',
        error.toString(),
      );
    }
  }

  Future<String> _packageRootPath() async {
    final packageUri = Uri.parse('package:xdevs_cli/xdevs_cli.dart');
    final resolvedPackageUri = await Isolate.resolvePackageUri(packageUri);
    if (resolvedPackageUri == null) {
      return Directory.current.path;
    }

    final packageFile = File.fromUri(resolvedPackageUri);
    return p.dirname(p.dirname(packageFile.path));
  }

  Future<int> _runFeatureCommand(ArgResults featureResults) {
    return CreateFeatureCommand(
      logger: _logger,
      commandName: featureResults.name ?? 'feature',
    ).runWithResults(featureResults);
  }
}

/// {@template create_feature_command}
/// Creates a feature module inside an existing Flutter project.
/// {@endtemplate}
class CreateFeatureCommand extends Command<int> {
  /// {@macro create_feature_command}
  CreateFeatureCommand({required Logger logger, required String commandName})
    : _logger = logger,
      _commandName = commandName;

  final Logger _logger;
  final String _commandName;

  @override
  String get description =>
      'Create one or more features using the local feature brick '
      '(comma-separated names allowed). Example: xdevs_cli create feature '
      'foo,bar,baz. Existing features will be skipped and reported.';

  @override
  String get name => _commandName;

  @override
  String get invocation =>
      'xdevs_cli create $_commandName <feature_name[,feature_name2,...]>';

  @override
  String get usage {
    final base = super.usage;
    final examples =
        '''
Examples:
  # Create a single feature
  xdevs_cli create $_commandName my_feature

  # Create multiple features (comma-separated). Existing features will be skipped and reported:
  xdevs_cli create $_commandName feature_one,feature_two,feature_three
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

    final brickPath = p.join(
      await _packageRootPath(),
      'bin',
      'bricks',
      'feature_module',
    );
    final generator = await MasonGenerator.fromBrick(Brick.path(brickPath));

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
        final target = DirectoryGeneratorTarget(projectRoot);
        await generator.generate(
          target,
          vars: <String, dynamic>{
            'project_name': projectName,
            'feature_name': featureName,
          },
          fileConflictResolution: FileConflictResolution.overwrite,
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

  Future<String> _packageRootPath() async {
    final packageUri = Uri.parse('package:xdevs_cli/xdevs_cli.dart');
    final resolvedPackageUri = await Isolate.resolvePackageUri(packageUri);
    if (resolvedPackageUri == null) {
      return Directory.current.path;
    }

    final packageFile = File.fromUri(resolvedPackageUri);
    return p.dirname(p.dirname(packageFile.path));
  }
}
