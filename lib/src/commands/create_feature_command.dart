import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;
import 'package:xdevs_cli/src/config/cli_options.dart';
import 'package:xdevs_cli/src/config/project_manifest.dart';
import 'package:xdevs_cli/src/core/mason_service.dart';
import 'package:xdevs_cli/src/core/process_runner.dart';

/// {@template create_feature_command}
/// Creates a feature module inside an existing Flutter project.
/// {@endtemplate}
class CreateFeatureCommand extends Command<int> {
  /// {@macro create_feature_command}
  CreateFeatureCommand({
    required Logger logger,
    required String commandName,
    MasonService? masonService,
    ProcessRunner? processRunner,
    ProjectManifestStore? manifestStore,
  }) : _logger = logger,
       _commandName = commandName,
       _masonService = masonService ?? const MasonService(),
       _processRunner = processRunner ?? const ProcessRunner(),
       _manifestStore = manifestStore ?? const ProjectManifestStore() {
    argParser
      ..addOption(
        'directory',
        help: 'Base directory used to locate an existing Flutter project.',
      )
      ..addFlag('json', help: 'Emit a single JSON result on stdout.');
  }

  final Logger _logger;
  final String _commandName;
  final MasonService _masonService;
  final ProcessRunner _processRunner;
  final ProjectManifestStore _manifestStore;
  final Map<String, dynamic> _result = <String, dynamic>{};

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
    final examples =
        '''
Examples:
  xdevs_cli $_commandName my_feature
  xdevs_cli $_commandName feature_one,feature_two,feature_three
  xdevs_cli $_commandName orders --json
''';
    final base = super.usage;
    return '$base\n$examples';
  }

  @override
  Future<int> run() async {
    final results = argResults;
    if (results == null) {
      throw StateError('Feature command arguments were not initialized.');
    }
    final json = results['json'] == true;
    if (json) _logger.level = Level.quiet;
    final exitCode = await runWithResults(results);
    if (json) {
      stdout.writeln(
        jsonEncode(<String, dynamic>{
          'command': 'feature',
          'exitCode': exitCode,
          ..._result,
        }),
      );
    }
    return exitCode;
  }

  Future<int> runWithResults(ArgResults featureResults) async {
    final raw = featureResults.rest.isNotEmpty
        ? featureResults.rest.join(' ')
        : null;
    if (raw == null || raw.trim().isEmpty) {
      return _fail(
        'Missing required argument: <feature_name>.',
        showUsage: true,
      );
    }

    final names = raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (names.isEmpty) {
      return _fail(
        'Missing required argument: <feature_name>.',
        showUsage: true,
      );
    }

    final directoryArg = _stringArgFrom(featureResults, 'directory');
    final baseDirectory = directoryArg == null
        ? Directory.current
        : Directory(p.normalize(directoryArg));

    if (!baseDirectory.existsSync()) {
      return _fail('Base directory does not exist: ${baseDirectory.path}');
    }

    final projectRoot = await _resolveFlutterProjectRoot(baseDirectory);
    if (projectRoot == null) {
      return _fail(
        'No Flutter project found. Run this command inside a Flutter project '
        'or pass --directory pointing inside the project.',
      );
    }

    final projectName = _readProjectName(projectRoot);
    if (projectName == null || projectName.isEmpty) {
      return _fail(
        'Could not read the Flutter package name from '
        '${p.join(projectRoot.path, 'pubspec.yaml')}.',
        code: ExitCode.data.code,
      );
    }

    final manifest = _manifestStore.read(projectRoot);
    final stateManagement =
        manifest?.stateManagement ?? StateManagement.riverpod;
    final ui = manifest?.ui ?? UiStyle.adaptive;
    _result
      ..['projectName'] = projectName
      ..['stateManagement'] = stateManagement.value
      ..['ui'] = ui.value;

    final created = <String>[];
    final skipped = <String>[];
    final invalid = <String>[];
    final failed = <String>[];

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
          ui: ui,
        );
      } on Exception catch (error) {
        generateProgress.fail();
        failed.add(featureName);
        _logger.err('Failed to generate feature $featureName: $error');
        continue;
      }
      generateProgress.complete('Generated $featureName feature');
      _logger.success('Feature "$featureName" created successfully.');
      created.add(featureName);
    }

    _result
      ..['created'] = created
      ..['skipped'] = skipped
      ..['invalid'] = invalid
      ..['failed'] = failed;

    _logSummary(created, skipped, invalid);
    if (created.isEmpty) {
      return failed.isEmpty ? ExitCode.success.code : ExitCode.software.code;
    }

    final missing = _missingPackages(projectRoot, stateManagement);
    if (missing.isNotEmpty) {
      final result = await _processRunner.addPackages(
        workingDirectory: projectRoot.path,
        packageNames: missing,
      );
      if (result.exitCode != ExitCode.success.code) {
        return _fail(
          result.stderr.toString().trim().isEmpty
              ? 'flutter pub add failed.'
              : result.stderr.toString().trim(),
          code: result.exitCode,
        );
      }
    }

    if (stateManagement == StateManagement.riverpod) {
      final result = await _processRunner.runBuildRunner(
        workingDirectory: projectRoot.path,
      );
      if (result.exitCode != ExitCode.success.code) {
        return _fail(
          result.stderr.toString().trim().isEmpty
              ? 'build_runner failed.'
              : result.stderr.toString().trim(),
          code: result.exitCode,
        );
      }
    }

    return failed.isEmpty ? ExitCode.success.code : ExitCode.software.code;
  }

  void _logSummary(
    List<String> created,
    List<String> skipped,
    List<String> invalid,
  ) {
    if (created.length == 1) {
      _logger.info('Created ${created.first} feature.');
    } else if (created.isNotEmpty) {
      _logger.info('Created ${created.length} features.');
    }
    if (skipped.isNotEmpty) {
      _logger.info('Skipped existing features: ${skipped.join(', ')}');
    }
    if (invalid.isNotEmpty) {
      _logger.info('Invalid feature names skipped: ${invalid.join(', ')}');
    }
  }

  List<String> _missingPackages(
    Directory projectRoot,
    StateManagement stateManagement,
  ) {
    final pubspec = File(p.join(projectRoot.path, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return const <String>[];
    final content = pubspec.readAsStringSync();
    final required = <String>[
      'material_ui',
      'cupertino_ui',
      'go_router',
      if (stateManagement == StateManagement.riverpod) ...<String>[
        'dart_mappable',
        'flutter_riverpod',
        'riverpod_annotation',
      ] else
        'minimal_mvn',
    ];
    return required
        .where(
          (name) => !RegExp('^\\s*$name:', multiLine: true).hasMatch(content),
        )
        .toList();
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

  bool _isValidName(String value) =>
      RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value);

  String? _stringArgFrom(ArgResults? results, String name) {
    final value = results?[name] as String?;
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  Future<Directory?> _resolveFlutterProjectRoot(
    Directory startDirectory,
  ) async {
    var currentDirectory = startDirectory;
    while (true) {
      if (_isFlutterProjectRoot(currentDirectory)) return currentDirectory;
      final parentDirectory = currentDirectory.parent;
      if (parentDirectory.path == currentDirectory.path) return null;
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
    if (!pubspec.existsSync()) return null;
    final match = RegExp(r'^name:\s*(.+)$', multiLine: true).firstMatch(
      pubspec.readAsStringSync(),
    );
    return match?.group(1)?.trim();
  }
}
