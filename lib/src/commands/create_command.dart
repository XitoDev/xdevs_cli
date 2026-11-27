import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:mason/mason.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;
import 'package:xdevs_cli/src/config/cli_config.dart';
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
      ..addFlag(
        'wd',
        negatable: false,
        help: 'Create the project in the current working directory (ignores config).',
      )
      ..addOption(
        'state-management',
        abbr: 's',
        help: 'State management to use (riverpod, bloc, cubit).',
        allowed: ['riverpod', 'bloc', 'cubit'],
      )
      ..addOption(
        'ui',
        help: 'UI library to use (material, cupertino).',
        allowed: ['material', 'cupertino'],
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
    final useWd = argResults?['wd'] == true;

    if (directoryArg != null && useWd) {
      _logger.err(
        'Cannot use both "--directory" and "--wd" at the same time.',
      );
      return ExitCode.usage.code;
    }

    final existingConfig =
        await _configStore.read() ??
        const CliConfig(
          org: 'com.example',
          platforms: 'android,ios,linux,macos,web,windows',
        );

    final Directory baseDirectory;
    if (useWd) {
      baseDirectory = Directory.current;
    } else if (directoryArg != null) {
      baseDirectory = Directory(p.absolute(p.normalize(directoryArg)));
    } else if (existingConfig.defaultDirectory != null) {
      baseDirectory =
          Directory(p.absolute(p.normalize(existingConfig.defaultDirectory!)));
    } else {
      baseDirectory = Directory.current;
    }

    if (!baseDirectory.existsSync()) {
      _logger.err('Base directory does not exist: ${baseDirectory.path}');
      return ExitCode.usage.code;
    }

    final org = _stringArg('org') ?? existingConfig.org;
    final platforms = _stringArg('platforms') ?? existingConfig.platforms;
    final description =
        _stringArg('description') ??
        'A new Flutter project made with xdevs-cli.';

    final smArg = _stringArg('state-management');
    final stateManagement =
        smArg != null
            ? StateManagement.fromString(smArg)
            : existingConfig.stateManagement;

    final uiArg = _stringArg('ui');
    final flutterVersionInfo = await _processRunner.getFlutterVersion();
    final frameworkVersion = flutterVersionInfo?['frameworkVersion'] as String?;
    final isNewFlutter = _isVersionGreaterOrEqual(frameworkVersion, '3.47.0');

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
        stateManagement: stateManagement,
        uiLibrary: isNewFlutter ? uiArg : null,
      );
    } on Exception catch (error) {
      templateProgress.fail();
      _logger.err('Failed to apply template: $error');
      return ExitCode.software.code;
    }
    templateProgress.complete('Applied project template');

    final dependenciesProgress = _logger.progress('Adding dependencies');
    final dependencies = List<String>.from(commonDependencies);
    if (stateManagement == StateManagement.bloc) {
      dependencies.add('flutter_bloc');
      dependencies.add('bloc');
    } else if (stateManagement == StateManagement.cubit) {
      dependencies.add('flutter_bloc');
      dependencies.add('bloc');
    }
    // Remove riverpod if not used
    if (stateManagement != StateManagement.riverpod) {
      dependencies.remove('flutter_riverpod');
      dependencies.remove('riverpod_annotation');
    }

    if (isNewFlutter && uiArg != null) {
      if (uiArg == 'material') dependencies.add('material_ui');
      if (uiArg == 'cupertino') dependencies.add('cupertino_ui');
    }

    final dependenciesResult = await _processRunner.addPackages(
      workingDirectory: targetDirectory.path,
      packageNames: dependencies,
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
    dependenciesProgress.complete('Added dependencies');

    final devDependenciesProgress = _logger.progress('Adding dev dependencies');
    final devDependencies = List<String>.from(commonDevDependencies);
    if (stateManagement != StateManagement.riverpod) {
      devDependencies.remove('riverpod_generator');
    }

    final devDependenciesResult = await _processRunner.addPackages(
      workingDirectory: targetDirectory.path,
      packageNames: devDependencies,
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
    devDependenciesProgress.complete('Added dev dependencies');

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

    _showStylizedSummary(normalizedProjectName, targetDirectory.path);

    return ExitCode.success.code;
  }

  void _showStylizedSummary(String projectName, String path) {
    _logger
      ..info('')
      ..info(lightCyan.wrap(styleBold.wrap('Created a xdevs project! 🚀')))
      ..info('  • To get started refer to README.md')
      ..info('  • Your project code is in $path')
      ..info('')
      ..info(
        lightGray.wrap(
          '+----------------------------------------------------------------+',
        ),
      )
      ..info(
        '| Visit ${lightCyan.wrap('https://xitodev.indevs.in')} to discover more projects  |',
      )
      ..info(
        '| open source and other interesting things.                      |',
      )
      ..info('|                                                                |')
      ..info(
        '| ${styleItalic.wrap('Thank you for using xdevs_cli! Made with ❤️ by XitoDev')}    |',
      )
      ..info(
        lightGray.wrap(
          '+----------------------------------------------------------------+',
        ),
      )
      ..info('')
      ..info('Next steps:')
      ..info('  ${lightCyan.wrap('cd $path')}')
      ..info('  ${lightCyan.wrap('flutter run')}');
  }

  bool _isVersionGreaterOrEqual(String? current, String target) {
    if (current == null || current.isEmpty) return false;
    try {
      final currentClean = current.split(RegExp(r'[^0-9.]')).first;
      final targetClean = target.split(RegExp(r'[^0-9.]')).first;
      final currentParts = currentClean.split('.').map(int.parse).toList();
      final targetParts = targetClean.split('.').map(int.parse).toList();
      for (var i = 0; i < 3; i++) {
        final currentPart = i < currentParts.length ? currentParts[i] : 0;
        final targetPart = i < targetParts.length ? targetParts[i] : 0;
        if (currentPart > targetPart) return true;
        if (currentPart < targetPart) return false;
      }
      return true;
    } catch (_) {
      return false;
    }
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
