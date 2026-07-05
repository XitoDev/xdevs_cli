import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:mason/mason.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/core/mason_service.dart';
import 'package:xdevs_cli/src/core/process_runner.dart';

const commonDependencies = <String>[
  'flutter_riverpod',
  'dart_mappable',
  'go_router',
  'riverpod_annotation',
];

const commonDevDependencies = <String>[
  'build_runner',
  'flutter_lints',
  'dart_mappable_builder',
  'riverpod_generator',
];

/// {@template create_command}
/// Creates a new Flutter project using the current Flutter SDK and then
/// overlays the local Mason template on top.
/// {@endtemplate}
class CreateCommand extends Command<int> {
  /// {@macro create_command}
  CreateCommand({
    required Logger logger,
    CliConfigStore? configStore,
    ProcessRunner? processRunner,
    MasonService? masonService,
  }) : _logger = logger,
       _configStore = configStore ?? CliConfigStore(),
       _processRunner = processRunner ?? const ProcessRunner(),
       _masonService = masonService ?? const MasonService() {
    argParser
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
  final ProcessRunner _processRunner;
  final MasonService _masonService;

  @override
  String get description =>
      'Create a new Flutter project from the current Flutter SDK.';

  @override
  String get name => 'create';

  @override
  String get invocation => 'xdevs_cli create <project_name>';

  @override
  Future<int> run() async {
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
    final createResult = await _processRunner.createFlutterProject(
      workingDirectory: baseDirectory.path,
      projectName: normalizedProjectName,
      org: org,
      platforms: platforms,
      description: description,
    );
    if (createResult.exitCode != ExitCode.success.code) {
      createProgress.fail();
      _logger.err(_processError(createResult, 'flutter create failed.'));
      return createResult.exitCode;
    }
    createProgress.complete('Created $normalizedProjectName');

    final templateProgress = _logger.progress('Applying project template');
    try {
      await _masonService.generateBaseProject(
        targetDirectory: targetDirectory,
        projectName: normalizedProjectName,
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
    final dependenciesResult = await _processRunner.addPackages(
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
    final devDependenciesResult = await _processRunner.addPackages(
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
    final buildRunnerResult = await _processRunner.runBuildRunner(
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
      ..info('  xdevs_cli feature <feature_name>')
      ..info('  # Short alias:')
      ..info('  xdevs_cli f <feature_name>');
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
}
