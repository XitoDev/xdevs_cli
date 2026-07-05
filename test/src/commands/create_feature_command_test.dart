import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:xdevs_cli/src/commands/create_feature_command.dart';
import 'package:xdevs_cli/src/core/mason_service.dart';

class _MockLogger extends Mock implements Logger {}

class _MockProgress extends Mock implements Progress {}

class _MockMasonService extends Mock implements MasonService {}

void main() {
  group('CreateFeatureCommand', () {
    late Logger logger;
    late Progress progress;
    late MasonService masonService;
    late CommandRunner<int> commandRunner;
    late Directory tempDir;

    setUp(() {
      logger = _MockLogger();
      progress = _MockProgress();
      masonService = _MockMasonService();

      when(() => logger.progress(any())).thenReturn(progress);

      when(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: any(named: 'projectName'),
          featureName: any(named: 'featureName'),
        ),
      ).thenAnswer((_) async {});

      final command = CreateFeatureCommand(
        logger: logger,
        commandName: 'feature',
        masonService: masonService,
      );

      commandRunner = CommandRunner<int>('xdevs_cli', 'Test runner')
        ..addCommand(command);

      tempDir = Directory.systemTemp.createTempSync();
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    setUpAll(() {
      registerFallbackValue(Directory.current);
    });

    void createValidProjectRoot(Directory dir) {
      File(
        p.join(dir.path, 'pubspec.yaml'),
      ).writeAsStringSync('name: valid_project\n');
      Directory(p.join(dir.path, 'lib')).createSync();
    }

    test('can be instantiated without explicit injected deps', () {
      final command = CreateFeatureCommand(
        logger: logger,
        commandName: 'feature',
      );
      expect(command, isNotNull);
    });

    test('returns usage code when feature name is missing', () async {
      final result = await commandRunner.run(['feature']);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () => logger.err('Missing required argument: <feature_name>.'),
      ).called(1);
    });

    test('returns usage code when base directory does not exist', () async {
      final result = await commandRunner.run([
        'feature',
        'valid_name',
        '--directory',
        'non/existent/path',
      ]);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () => logger.err(any(that: contains('Base directory does not exist'))),
      ).called(1);
    });

    test('returns usage code when no flutter project found', () async {
      final result = await commandRunner.run([
        'feature',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);
      expect(result, equals(ExitCode.usage.code));
      verify(
        () => logger.err(any(that: contains('No Flutter project found'))),
      ).called(1);
    });

    test('returns data error when pubspec is missing project name', () async {
      File(p.join(tempDir.path, 'pubspec.yaml')).writeAsStringSync('');
      Directory(p.join(tempDir.path, 'lib')).createSync();

      final result = await commandRunner.run([
        'feature',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);
      expect(result, equals(ExitCode.data.code));
      verify(
        () => logger.err(
          any(that: contains('Could not read the Flutter package name')),
        ),
      ).called(1);
    });

    test('creates single feature successfully', () async {
      createValidProjectRoot(tempDir);

      final result = await commandRunner.run([
        'feature',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_project',
          featureName: 'valid_name',
        ),
      ).called(1);
      verify(
        () => logger.success(any(that: contains('created successfully'))),
      ).called(1);
    });

    test('creates multiple features successfully', () async {
      createValidProjectRoot(tempDir);

      final result = await commandRunner.run([
        'feature',
        'feature_one,feature_two',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_project',
          featureName: 'feature_one',
        ),
      ).called(1);
      verify(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_project',
          featureName: 'feature_two',
        ),
      ).called(1);
      verify(() => logger.info('Created 2 feature(s).')).called(1);
    });

    test('handles invalid feature names', () async {
      createValidProjectRoot(tempDir);

      final result = await commandRunner.run([
        'feature',
        'Invalid-Name,valid_name',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: 'valid_project',
          featureName: 'valid_name',
        ),
      ).called(1);
      verify(
        () => logger.err(
          any(that: contains('Invalid feature name "Invalid-Name"')),
        ),
      ).called(1);
      verify(
        () => logger.info(
          any(that: contains('Invalid feature names skipped: Invalid-Name')),
        ),
      ).called(1);
    });

    test('handles existing features', () async {
      createValidProjectRoot(tempDir);
      Directory(
        p.join(tempDir.path, 'lib', 'features', 'existing_feature'),
      ).createSync(recursive: true);

      final result = await commandRunner.run([
        'feature',
        'existing_feature',
        '--directory',
        tempDir.path,
      ]);

      expect(result, equals(ExitCode.success.code));
      verifyNever(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: any(named: 'projectName'),
          featureName: any(named: 'featureName'),
        ),
      );
      verify(
        () => logger.info(
          any(that: contains('Skipped existing features: existing_feature')),
        ),
      ).called(1);
    });

    test('handles mason generate failure', () async {
      createValidProjectRoot(tempDir);

      when(
        () => masonService.generateFeatureModule(
          targetDirectory: any(named: 'targetDirectory'),
          projectName: any(named: 'projectName'),
          featureName: any(named: 'featureName'),
        ),
      ).thenThrow(Exception('mason error'));

      final result = await commandRunner.run([
        'feature',
        'valid_name',
        '--directory',
        tempDir.path,
      ]);

      // The command continues even on individual feature failure and returns success
      expect(result, equals(ExitCode.success.code));
      verify(
        () => logger.err(
          any(that: contains('Failed to generate feature valid_name')),
        ),
      ).called(1);
    });
  });
}
