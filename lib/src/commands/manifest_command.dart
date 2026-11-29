import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_options.dart';

/// Prints a machine-readable description of the CLI for agents and scripts.
class ManifestCommand extends Command<int> {
  @override
  String get description =>
      'Print the CLI manifest as JSON (commands, flags, defaults, examples).';

  @override
  String get name => 'manifest';

  @override
  Future<int> run() async {
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
        'schemaVersion': 1,
        'usage': 'xdevs_cli <command> [options]',
        'exitCodes': <String, dynamic>{
          'success': 0,
          'usage': 64,
          'data': 65,
          'software': 70,
        },
        'defaults': <String, dynamic>{
          'stateManagement': defaultStateManagement.value,
          'ui': defaultUiStyle.value,
          'org': defaultOrg,
          'platforms': defaultPlatforms,
        },
        'commands': <Object>[
          <String, dynamic>{
            'name': 'create',
            'usage': 'xdevs_cli create <project_name> [options]',
            'examples': <String>[
              'xdevs_cli create my_app',
              'xdevs_cli create my_app -s minimal_mvn --ui adaptive --json',
            ],
            'options': <Object>[
              _option('directory', description: 'Base output directory.'),
              _option(
                'description',
                short: 'd',
                description: 'App description.',
              ),
              _option('org', short: 'o', description: 'Reverse-domain org.'),
              _option('platforms', short: 'p', description: 'CSV platforms.'),
              _option(
                'state-management',
                short: 's',
                aliases: <String>['--sm'],
                values: StateManagement.values.map((e) => e.value).toList(),
                defaultValue: defaultStateManagement.value,
                description: 'State management to scaffold.',
              ),
              _option(
                'ui',
                values: UiStyle.values.map((e) => e.value).toList(),
                defaultValue: defaultUiStyle.value,
                description: 'UI style to scaffold.',
              ),
              _flag('json', description: 'Emit one JSON result on stdout.'),
            ],
          },
          <String, dynamic>{
            'name': 'feature',
            'aliases': <String>['f'],
            'usage': 'xdevs_cli feature <name[,name2,...]>',
            'reads': '.xdevs_cli.json from the project root',
            'examples': <String>[
              'xdevs_cli feature settings',
              'xdevs_cli f auth,home,profile --json',
            ],
            'options': <Object>[
              _option('directory', description: 'Path inside the project.'),
              _flag('json', description: 'Emit one JSON result on stdout.'),
            ],
          },
          <String, dynamic>{
            'name': 'config',
            'usage': 'xdevs_cli config [options]',
            'description': 'Never prompts when there is no terminal.',
            'examples': <String>[
              'xdevs_cli config --org com.acme -s minimal_mvn --ui adaptive',
            ],
          },
          <String, dynamic>{
            'name': 'update',
            'usage': 'xdevs_cli update',
          },
          <String, dynamic>{
            'name': 'manifest',
            'usage': 'xdevs_cli manifest',
            'description': 'This output.',
          },
        ],
      }),
    );
    return 0;
  }
}

Map<String, dynamic> _option(
  String name, {
  required String description,
  String? short,
  List<String> aliases = const <String>[],
  List<String> values = const <String>[],
  String? defaultValue,
}) {
  return <String, dynamic>{
    'name': name,
    if (short != null) 'short': '-$short',
    'aliases': aliases,
    if (values.isNotEmpty) 'values': values,
    'default': ?defaultValue,
    'description': description,
  };
}

Map<String, dynamic> _flag(String name, {required String description}) {
  return <String, dynamic>{
    'name': name,
    'type': 'bool',
    'description': description,
  };
}
