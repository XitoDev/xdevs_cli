import 'dart:convert';
import 'dart:io';

import 'package:mason_logger/mason_logger.dart';

/// A utility class for executing shell commands,
/// specifically focused on Flutter and Dart CLI operations.
class ProcessRunner {
  const ProcessRunner();

  /// Returns the Flutter version information.
  Future<Map<String, dynamic>?> getFlutterVersion() async {
    final result = await run(
      'flutter',
      ['--version', '--machine'],
      workingDirectory: Directory.current.path,
    );
    if (result.exitCode != 0) return null;
    try {
      return jsonDecode(result.stdout.toString()) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Runs a process and returns the [ProcessResult].
  Future<ProcessResult> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async {
    try {
      return await Process.run(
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

  /// Adds packages to a Flutter project using `flutter pub add`.
  Future<ProcessResult> addPackages({
    required String workingDirectory,
    required List<String> packageNames,
    bool devDependency = false,
  }) {
    return run(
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

  /// Creates a new Flutter project using `flutter create`.
  Future<ProcessResult> createFlutterProject({
    required String workingDirectory,
    required String projectName,
    required String org,
    required String platforms,
    required String description,
  }) {
    return run(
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
        projectName,
      ],
      workingDirectory: workingDirectory,
    );
  }

  /// Runs `flutter pub run build_runner build --delete-conflicting-outputs`.
  Future<ProcessResult> runBuildRunner({
    required String workingDirectory,
  }) {
    return run(
      'flutter',
      const <String>[
        'pub',
        'run',
        'build_runner',
        'build',
        '--delete-conflicting-outputs',
      ],
      workingDirectory: workingDirectory,
    );
  }
}
