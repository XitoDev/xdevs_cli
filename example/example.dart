// This package is a CLI tool, so you usually run it from the terminal.
// However, if you wanted to trigger it programmatically via Dart,
// you could use `Process.run`:

import 'dart:io';

void main() async {
  print('Running xdevs_cli create my_new_app...');

  final result = await Process.run(
    'xdevs_cli',
    ['create', 'my_new_app'],
    runInShell: true,
  );

  print('Exit code: ${result.exitCode}');
  if (result.exitCode == 0) {
    print('Project created successfully!');
    print(result.stdout);
  } else {
    print('Error creating project:');
    print(result.stderr);
  }
}
