import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';

import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/config/cli_options.dart';

/// {@template config_command}
/// Configures default values for the CLI.
/// {@endtemplate}
class ConfigCommand extends Command<int> {
  /// {@macro config_command}
  ConfigCommand({
    required Logger logger,
    CliConfigStore? configStore,
    bool Function()? hasTerminal,
  }) : _logger = logger,
       _configStore = configStore ?? CliConfigStore(),
       _hasTerminal = hasTerminal ?? (() => stdin.hasTerminal) {
    argParser
      ..addOption('org', abbr: 'o', help: 'Default organization to save.')
      ..addOption(
        'platforms',
        abbr: 'p',
        help: 'Default comma-separated platforms to save.',
      )
      ..addOption(
        'state-management',
        abbr: 's',
        help: 'Default state management: riverpod or minimal_mvn.',
        allowed: ['riverpod', 'minimal_mvn'],
      )
      ..addOption(
        'ui',
        help: 'Default UI style: material, cupertino or adaptive.',
        allowed: ['material', 'cupertino', 'adaptive'],
      );
  }

  final Logger _logger;
  final CliConfigStore _configStore;
  final bool Function() _hasTerminal;

  @override
  String get description =>
      'Configure default org, platforms, state management and UI style.';

  @override
  String get name => 'config';

  @override
  Future<int> run() async {
    final currentConfig = await _configStore.read() ?? const CliConfig();
    final stateArg = _stringArg('state-management');
    final uiArg = _stringArg('ui');
    final orgArg = _stringArg('org');
    final platformsArg = _stringArg('platforms');

    if (!_hasTerminal() &&
        orgArg == null &&
        platformsArg == null &&
        stateArg == null &&
        uiArg == null) {
      _logger.err(
        'No terminal detected. Pass at least one option: --org, --platforms, '
        '--state-management or --ui.',
      );
      return ExitCode.usage.code;
    }

    if (stateArg != null && stateManagementFrom(stateArg) == null) {
      _logger.err('Invalid --state-management "$stateArg".');
      return ExitCode.usage.code;
    }
    if (uiArg != null && uiStyleFrom(uiArg) == null) {
      _logger.err('Invalid --ui "$uiArg".');
      return ExitCode.usage.code;
    }

    final config = CliConfig(
      org: _value('org', orgArg, currentConfig.org, 'Default org'),
      platforms: _value(
        'platforms',
        platformsArg,
        currentConfig.platforms,
        'Default platforms',
      ),
      stateManagement:
          stateManagementFrom(stateArg) ?? currentConfig.stateManagement,
      ui: uiStyleFrom(uiArg) ?? currentConfig.ui,
    );
    await _configStore.write(config);

    _logger
      ..success('Defaults saved.')
      ..info('  org: ${config.org}')
      ..info('  platforms: ${config.platforms}')
      ..info('  stateManagement: ${config.stateManagement.value}')
      ..info('  ui: ${config.ui.value}');
    return ExitCode.success.code;
  }

  String _value(String name, String? arg, String defaultValue, String label) {
    if (arg != null) return arg;
    if (!_hasTerminal()) return defaultValue;
    return _logger.prompt(label, defaultValue: defaultValue).trim();
  }

  String? _stringArg(String name) {
    final value = argResults?[name] as String?;
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }
}
