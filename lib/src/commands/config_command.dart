import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';

import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';

/// {@template config_command}
/// Configures default values for the CLI.
/// {@endtemplate}
class ConfigCommand extends Command<int> {
  /// {@macro config_command}
  ConfigCommand({required Logger logger, CliConfigStore? configStore})
    : _logger = logger,
      _configStore = configStore ?? CliConfigStore() {
    argParser
      ..addOption('org', abbr: 'o', help: 'Default organization to save.')
      ..addOption(
        'platforms',
        abbr: 'p',
        help: 'Default comma-separated platforms to save.',
      )
      ..addOption(
        'directory',
        abbr: 'd',
        help: 'Default directory where projects will be created.',
      )
      ..addOption(
        'state-management',
        abbr: 's',
        help: 'Default state management (riverpod, bloc, cubit).',
        allowed: ['riverpod', 'bloc', 'cubit'],
      );
  }

  final Logger _logger;
  final CliConfigStore _configStore;

  @override
  String get description => 'Configure default org and platforms.';

  @override
  String get name => 'config';

  @override
  Future<int> run() async {
    final currentConfig =
        await _configStore.read() ??
        const CliConfig(
          org: 'com.example',
          platforms: 'android,ios,linux,macos,web,windows',
        );

    final orgArg = argResults?['org'] as String?;
    final platformsArg = argResults?['platforms'] as String?;
    final directoryArg = argResults?['directory'] as String?;
    final smArg = argResults?['state-management'] as String?;

    final org = orgArg != null && orgArg.trim().isNotEmpty
        ? orgArg.trim()
        : _logger.prompt('Default org', defaultValue: currentConfig.org).trim();

    final platforms = platformsArg != null && platformsArg.trim().isNotEmpty
        ? platformsArg.trim()
        : _logger
              .prompt(
                'Default platforms',
                defaultValue: currentConfig.platforms,
              )
              .trim();

    final directory = directoryArg != null && directoryArg.trim().isNotEmpty
        ? directoryArg.trim()
        : _logger
              .prompt(
                'Default project directory',
                defaultValue: currentConfig.defaultDirectory ?? '',
              )
              .trim();

    final smString = smArg != null && smArg.trim().isNotEmpty
        ? smArg.trim()
        : _logger
              .prompt(
                'Default state management (riverpod, bloc, cubit)',
                defaultValue: currentConfig.stateManagement.name,
              )
              .trim();

    final config = CliConfig(
      org: org,
      platforms: platforms,
      defaultDirectory: directory.isEmpty ? null : directory,
      stateManagement: StateManagement.fromString(smString),
      isFirstRun: false,
    );
    await _configStore.write(config);

    _logger
      ..success('Defaults saved.')
      ..info('  org: ${config.org}')
      ..info('  platforms: ${config.platforms}')
      ..info('  default directory: ${config.defaultDirectory ?? '(not set)'}')
      ..info('  state management: ${config.stateManagement.name}');
    return ExitCode.success.code;
  }
}
