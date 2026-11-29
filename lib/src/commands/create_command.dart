import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/config/cli_options.dart';
import 'package:xdevs_cli/src/config/project_manifest.dart';
import 'package:xdevs_cli/src/core/mason_service.dart';
import 'package:xdevs_cli/src/core/process_runner.dart';

const commonDependencies = <String>[
  'go_router',
  'material_ui',
  'cupertino_ui',
];

const commonDevDependencies = <String>['build_runner'];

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
    ProjectManifestStore? manifestStore,
  }) : _logger = logger,
       _configStore = configStore ?? CliConfigStore(),
       _processRunner = processRunner ?? const ProcessRunner(),
       _masonService = masonService ?? const MasonService(),
       _manifestStore = manifestStore ?? const ProjectManifestStore() {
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
      )
      ..addOption(
        'state-management',
        abbr: 's',
        help: 'State management: riverpod or minimal_mvn.',
        allowed: ['riverpod', 'minimal_mvn'],
      )
      ..addOption(
        'sm',
        help: 'Alias for --state-management.',
        allowed: ['riverpod', 'minimal_mvn'],
      )
      ..addOption(
        'ui',
        help: 'UI style: material, cupertino or adaptive.',
        allowed: ['material', 'cupertino', 'adaptive'],
      )
      ..addFlag('json', help: 'Emit a single JSON result on stdout.');
  }

  final Logger _logger;
  final CliConfigStore _configStore;
  final ProcessRunner _processRunner;
  final MasonService _masonService;
  final ProjectManifestStore _manifestStore;
  final Map<String, dynamic> _result = <String, dynamic>{};

  @override
  String get description =>
      'Create a new Flutter project from the current Flutter SDK.';

  @override
  String get name => 'create';

  @override
  String get invocation => 'xdevs_cli create <project_name> [options]';

  @override
  String get usage {
    const examples = '''
Examples:
  xdevs_cli create my_app
  xdevs_cli create my_app --state-management minimal_mvn --ui adaptive
  xdevs_cli create my_app -s riverpod --ui material --json
''';
    final base = super.usage;
    return '$base\n$examples';
  }

  @override
  Future<int> run() async {
    final json = argResults?['json'] == true;
    if (json) _logger.level = Level.quiet;
    final exitCode = await _create();
    if (json) {
      stdout.writeln(
        jsonEncode(<String, dynamic>{
          'command': name,
          'exitCode': exitCode,
          ..._result,
        }),
      );
    }
    return exitCode;
  }

  Future<int> _create() async {
    final projectName = argResults?.rest.isNotEmpty == true
        ? argResults!.rest.first
        : null;
    if (projectName == null || projectName.trim().isEmpty) {
      return _fail(
        'Missing required argument: <project_name>.',
        showUsage: true,
      );
    }

    final normalizedProjectName = projectName.trim();
    if (!_isValidProjectName(normalizedProjectName)) {
      return _fail(
        'Invalid project name "$normalizedProjectName". '
        'Use lowercase snake_case.',
      );
    }

    final directoryArg = _stringArg('directory');
    final baseDirectory = directoryArg == null
        ? Directory.current
        : Directory(p.normalize(directoryArg));

    if (!baseDirectory.existsSync()) {
      return _fail('Base directory does not exist: ${baseDirectory.path}');
    }

    final config = await _configStore.read() ?? const CliConfig();
    final org = _stringArg('org') ?? config.org;
    final platforms = _stringArg('platforms') ?? config.platforms;
    final description =
        _stringArg('description') ??
        'A new Flutter project made with xdevs-cli.';

    for (final MapEntry(:key, :value) in <String, String>{
      'org': org,
      'platforms': platforms,
      'description': description,
    }.entries) {
      if (value.contains(RegExp(r'[&|<>^"`$]'))) {
        return _fail('Invalid characters in --$key: $value');
      }
    }

    final stateManagement =
        stateManagementFrom(
          _stringArg('state-management') ?? _stringArg('sm'),
        ) ??
        config.stateManagement;
    final ui = uiStyleFrom(_stringArg('ui')) ?? config.ui;

    final targetDirectory = Directory(
      p.normalize(p.join(baseDirectory.path, normalizedProjectName)),
    );
    if (targetDirectory.existsSync()) {
      return _fail('Target directory already exists: ${targetDirectory.path}');
    }

    _result
      ..['projectName'] = normalizedProjectName
      ..['path'] = targetDirectory.path
      ..['stateManagement'] = stateManagement.value
      ..['ui'] = ui.value;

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
      return _fail(
        _processError(createResult, 'flutter create failed.'),
        code: createResult.exitCode,
      );
    }
    createProgress.complete('Created $normalizedProjectName');

    final templateProgress = _logger.progress('Applying project template');
    try {
      await _masonService.generateBaseProject(
        targetDirectory: targetDirectory,
        projectName: normalizedProjectName,
        stateManagement: stateManagement,
        ui: ui,
      );
      _manifestStore.write(
        targetDirectory,
        ProjectManifest(
          projectName: normalizedProjectName,
          stateManagement: stateManagement,
          ui: ui,
        ),
      );
    } on Exception catch (error) {
      templateProgress.fail();
      return _fail(
        'Failed to apply template: $error',
        code: ExitCode.software.code,
      );
    }
    templateProgress.complete('Applied project template');

    final dependencies = <String>[
      ...commonDependencies,
      if (stateManagement == StateManagement.riverpod) ...<String>[
        'dart_mappable',
        'flutter_riverpod',
        'riverpod_annotation',
      ] else
        'minimal_mvn',
    ];
    final devDependencies = <String>[
      ...commonDevDependencies,
      if (stateManagement == StateManagement.riverpod) ...<String>[
        'dart_mappable_builder',
        'riverpod_generator',
      ],
    ];

    final dependenciesResult = await _addPackages(
      'Adding dependencies',
      targetDirectory,
      dependencies,
      false,
    );
    if (dependenciesResult != ExitCode.success.code) return dependenciesResult;

    final devDependenciesResult = await _addPackages(
      'Adding dev dependencies',
      targetDirectory,
      devDependencies,
      true,
    );
    if (devDependenciesResult != ExitCode.success.code) {
      return devDependenciesResult;
    }

    final buildRunnerProgress = _logger.progress('Running build_runner');
    final buildRunnerResult = await _processRunner.runBuildRunner(
      workingDirectory: targetDirectory.path,
    );
    if (buildRunnerResult.exitCode != ExitCode.success.code) {
      buildRunnerProgress.fail();
      return _fail(
        _processError(buildRunnerResult, 'build_runner failed.'),
        code: buildRunnerResult.exitCode,
      );
    }
    buildRunnerProgress.complete('Generated code');

    _logger
      ..success('Project "$normalizedProjectName" created successfully.')
      ..info('Next steps:')
      ..info('  cd ${targetDirectory.path}')
      ..info('  flutter run')
      ..info('  xdevs_cli feature <feature_name>');
    return ExitCode.success.code;
  }

  Future<int> _addPackages(
    String label,
    Directory directory,
    List<String> packages,
    bool devDependency,
  ) async {
    final progress = _logger.progress(label);
    final result = await _processRunner.addPackages(
      workingDirectory: directory.path,
      packageNames: packages,
      devDependency: devDependency,
    );
    if (result.exitCode != ExitCode.success.code) {
      progress.fail();
      return _fail(
        _processError(result, 'flutter pub add failed for $label.'),
        code: result.exitCode,
      );
    }
    progress.complete(label);
    return ExitCode.success.code;
  }

  int _fail(
    String message, {
    bool showUsage = false,
    int? code,
  }) {
    _result['error'] = message;
    _logger.err(message);
    if (showUsage) _logger.info(usage);
    return code ?? ExitCode.usage.code;
  }

  bool _isValidProjectName(String value) =>
      RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value);

  String? _stringArg(String name) {
    final value = argResults?[name] as String?;
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  String _processError(ProcessResult result, String fallbackMessage) {
    final stderr = result.stderr.toString().trim();
    return stderr.isEmpty ? fallbackMessage : stderr;
  }
}
