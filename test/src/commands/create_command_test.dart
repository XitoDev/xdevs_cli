import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:xdevs_cli/src/commands/create_command.dart';
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/config/cli_options.dart';
import 'package:xdevs_cli/src/config/project_manifest.dart';
import 'package:xdevs_cli/src/core/mason_service.dart';
import 'package:xdevs_cli/src/core/process_runner.dart';

class _MockLogger extends Mock implements Logger {}

class _MockProgress extends Mock implements Progress {}

class _MockCliConfigStore extends Mock implements CliConfigStore {}

class _MockProcessRunner extends Mock implements ProcessRunner {}

class _MockMasonService extends Mock implements MasonService {}

class _MockProjectManifestStore extends Mock implements ProjectManifestStore {}

void main() {
  group('CreateCommand', () {
    late Logger logger;
    late Progress progress;
    late CliConfigStore configStore;
    late ProcessRunner processRunner;
    late MasonService masonService;
    late ProjectManifestStore manifestStore;
    late CommandRunner<int> commandRunner;

    setUp(() {
      logger = _MockLogger();
      progress = _MockProgress();
      configStore = _MockCliConfigStore();
      processRunner = _MockProcessRunner();
      masonService = _MockMasonService();
      manifestStore = _MockProjectManifestStore();

      when(() => logger.progress(any())).thenReturn(progress);
      when(
        () => manifestStore.write(any(), any()),
      ).thenAnswer((_) {});

      when(() => configStore.read()).thenAnswer(
        (_) async => const CliConfig(platforms: 'android,ios'),
      );

      when(
        () => processRunner.createFlutterProject(
          workingDirectory: any(named: 'workingDirectory'),
          projectName: any(named: 'projectName'),
          org: any(named: 'org'),
          platforms: any(named: 'platforms'),
          description: any(named: 'description'),
        ),
      ).thenAnswer((_) async => ProcessResult(0, 0, '', ''));

      when(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: any(named: 'projectName'),
          stateManagement: StateManagement.riverpod,
          ui: UiStyle.adaptive,
        ),
      ).thenAnswer((_) async {});

      when(
        () => processRunner.addPackages(
          workingDirectory: any(named: 'workingDirectory'),
          packageNames: any(named: 'packageNames'),
          devDependency: any(named: 'devDependency'),
        ),
      ).thenAnswer((_) async => ProcessResult(0, 0, '', ''));

      when(
        () => processRunner.runBuildRunner(
          workingDirectory: any(named: 'workingDirectory'),
        ),
      ).thenAnswer((_) async => ProcessResult(0, 0, '', ''));

      final command = CreateCommand(
        logger: logger,
        configStore: configStore,
        processRunner: processRunner,
        masonService: masonService,
        manifestStore: manifestStore,
      );

      commandRunner = CommandRunner<int>('xdevs_cli', 'Test runner')
        ..addCommand(command);
    });

    setUpAll(() {
      registerFallbackValue(Directory.current);
      registerFallbackValue(
        const ProjectManifest(
          projectName: 'project',
          stateManagement: StateManagement.riverpod,
          ui: UiStyle.adaptive,
        ),
      );
    });

    test('can be instantiated without explicit injected deps', () {
      final command = CreateCommand(logger: logger);
      expect(command, isNotNull);
    });

    test('returns usage code when project name is missing', () async {
      final result = await commandRunner.run(['create']);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () => logger.err('Missing required argument: <project_name>.'),
      ).called(1);
    });

    test('returns usage code when project name is invalid', () async {
      final result = await commandRunner.run(['create', 'Invalid-Name']);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () => logger.err(any(that: contains('Invalid project name'))),
      ).called(1);
    });

    test('returns usage code when base directory does not exist', () async {
      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        'non/existent/path/that/hopefully/does/not/exist',
      ]);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () => logger.err(any(that: contains('Base directory does not exist'))),
      ).called(1);
    });

    test('returns usage code when target directory already exists', () async {
      final tempDir = Directory.systemTemp.createTempSync();
      final targetDir = Directory(p.join(tempDir.path, 'valid_name'))
        ..createSync();

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () =>
            logger.err(any(that: contains('Target directory already exists'))),
      ).called(1);

      targetDir.deleteSync();
      tempDir.deleteSync();
    });

    test('creates project successfully', () async {
      final tempDir = Directory.systemTemp.createTempSync();

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => processRunner.createFlutterProject(
          workingDirectory: any(named: 'workingDirectory'),
          projectName: 'valid_name',
          org: 'com.example',
          platforms: 'android,ios',
          description: 'A new Flutter project made with xdevs-cli.',
        ),
      ).called(1);
      verify(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_name',
          stateManagement: StateManagement.riverpod,
          ui: UiStyle.adaptive,
        ),
      ).called(1);
      verify(
        () => processRunner.addPackages(
          workingDirectory: any(named: 'workingDirectory'),
          packageNames: any(named: 'packageNames'),
        ),
      ).called(1);
      verify(
        () => processRunner.addPackages(
          workingDirectory: any(named: 'workingDirectory'),
          packageNames: any(named: 'packageNames'),
          devDependency: true,
        ),
      ).called(1);
      verify(
        () => processRunner.runBuildRunner(
          workingDirectory: any(named: 'workingDirectory'),
        ),
      ).called(1);
      verify(
        () => logger.success(any(that: contains('created successfully'))),
      ).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('accepts -s and --ui', () async {
      final tempDir = Directory.systemTemp.createTempSync();
      when(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_name',
          stateManagement: StateManagement.minimalMvn,
          ui: UiStyle.cupertino,
        ),
      ).thenAnswer((_) async {});

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
        '-s',
        'minimal_mvn',
        '--ui',
        'cupertino',
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_name',
          stateManagement: StateManagement.minimalMvn,
          ui: UiStyle.cupertino,
        ),
      ).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('accepts --sm alias', () async {
      final tempDir = Directory.systemTemp.createTempSync();
      when(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_name',
          stateManagement: StateManagement.minimalMvn,
          ui: UiStyle.adaptive,
        ),
      ).thenAnswer((_) async {});

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
        '--sm',
        'minimal_mvn',
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_name',
          stateManagement: StateManagement.minimalMvn,
          ui: UiStyle.adaptive,
        ),
      ).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('handles create process failure', () async {
      final tempDir = Directory.systemTemp.createTempSync();

      when(
        () => processRunner.createFlutterProject(
          workingDirectory: any(named: 'workingDirectory'),
          projectName: any(named: 'projectName'),
          org: any(named: 'org'),
          platforms: any(named: 'platforms'),
          description: any(named: 'description'),
        ),
      ).thenAnswer(
        (_) async => ProcessResult(0, 1, '', 'flutter create error'),
      );

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(1));
      verify(() => logger.err('flutter create error')).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('handles mason generate failure', () async {
      final tempDir = Directory.systemTemp.createTempSync();

      when(
        () => masonService.generateBaseProject(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: any(named: 'projectName'),
          stateManagement: StateManagement.riverpod,
          ui: UiStyle.adaptive,
        ),
      ).thenThrow(Exception('mason error'));

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(ExitCode.software.code));
      verify(
        () => logger.err(any(that: contains('Failed to apply template'))),
      ).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('handles add packages failure', () async {
      final tempDir = Directory.systemTemp.createTempSync();

      when(
        () => processRunner.addPackages(
          workingDirectory: any(named: 'workingDirectory'),
          packageNames: any(named: 'packageNames'),
        ),
      ).thenAnswer((_) async => ProcessResult(0, 1, '', 'pub add error'));

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(1));
      verify(() => logger.err('pub add error')).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('handles dev packages failure', () async {
      final tempDir = Directory.systemTemp.createTempSync();

      when(
        () => processRunner.addPackages(
          workingDirectory: any(named: 'workingDirectory'),
          packageNames: any(named: 'packageNames'),
          devDependency: true,
        ),
      ).thenAnswer((_) async => ProcessResult(0, 1, '', 'pub add dev error'));

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(1));
      verify(() => logger.err('pub add dev error')).called(1);

      tempDir.deleteSync(recursive: true);
    });

    test('handles build_runner failure', () async {
      final tempDir = Directory.systemTemp.createTempSync();

      when(
        () => processRunner.runBuildRunner(
          workingDirectory: any(named: 'workingDirectory'),
        ),
      ).thenAnswer((_) async => ProcessResult(0, 1, '', 'build runner error'));

      final result = await commandRunner.run([
        'create',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(1));
      verify(() => logger.err('build runner error')).called(1);

      tempDir.deleteSync(recursive: true);
    });
  });
}
