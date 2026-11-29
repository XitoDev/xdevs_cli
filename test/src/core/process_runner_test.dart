import 'dart:io';

import 'package:test/test.dart';
import 'package:xdevs_cli/src/core/process_runner.dart';

void main() {
  group('ProcessRunner', () {
    test('passes arguments without adding shell quotes', () async {
      final result = await const ProcessRunner().run(
        Platform.resolvedExecutable,
        const <String>['--version'],
        workingDirectory: Directory.current.path,
      );

      expect(result.exitCode, equals(0), reason: result.stderr.toString());
      expect(result.stdout.toString(), contains('Dart SDK version'));
    });
  });
}
