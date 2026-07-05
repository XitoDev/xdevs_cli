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

    final config = CliConfig(org: org, platforms: platforms);
    await _configStore.write(config);

    _logger
      ..success('Defaults saved.')
      ..info('  org: ${config.org}')
      ..info('  platforms: ${config.platforms}');
    return ExitCode.success.code;
  }
}
