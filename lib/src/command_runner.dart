import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:cli_completion/cli_completion.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:pub_updater/pub_updater.dart';
import 'package:xdevs_cli/src/commands/commands.dart';
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/version.dart';

const executableName = 'xdevs_cli';
const packageName = 'xdevs_cli';
const description =
    'A Flutter Command-Line Interface for Flutter projects setup created '
    'by XitoDev.';

/// {@template xdevs_cli_command_runner}
/// A [CommandRunner] for the CLI.
///
/// ```bash
/// $ xdevs_cli --version
/// ```
/// {@endtemplate}
class XdevsCliCommandRunner extends CompletionCommandRunner<int> {
  /// {@macro xdevs_cli_command_runner}
  XdevsCliCommandRunner({Logger? logger, PubUpdater? pubUpdater})
    : _logger = logger ?? Logger(),
      _pubUpdater = pubUpdater ?? PubUpdater(),
      super(executableName, description) {
    // Add root options and flags
    argParser
      ..addFlag(
        'version',
        abbr: 'v',
        negatable: false,
        help: 'Print the current version.',
      )
      ..addFlag(
        'verbose',
        help: 'Noisy logging, including all shell commands executed.',
      );

    // Add sub commands
    addCommand(ConfigCommand(logger: _logger));
    addCommand(CreateCommand(logger: _logger));
    addCommand(CreateFeatureCommand(logger: _logger, commandName: 'feature'));
    addCommand(CreateFeatureCommand(logger: _logger, commandName: 'f'));
    addCommand(UpdateCommand(logger: _logger, pubUpdater: _pubUpdater));
  }

  @override
  void printUsage() => _logger.info(usage);

  final Logger _logger;
  final PubUpdater _pubUpdater;

  @override
  Future<int> run(Iterable<String> args) async {
    try {
      final topLevelResults = parse(args);
      if (topLevelResults['verbose'] == true) {
        _logger.level = Level.verbose;
      }
      return await runCommand(topLevelResults) ?? ExitCode.success.code;
    } on FormatException catch (e, stackTrace) {
      // On format errors, show the commands error message, root usage and
      // exit with an error code
      _logger
        ..err(e.message)
        ..err('$stackTrace')
        ..info('')
        ..info(usage);
      return ExitCode.usage.code;
    } on UsageException catch (e) {
      // On usage errors, show the commands usage message and
      // exit with an error code
      _logger
        ..err(e.message)
        ..info('')
        ..info(e.usage);
      return ExitCode.usage.code;
    }
  }

  @override
  Future<int?> runCommand(ArgResults topLevelResults) async {
    // Fast track completion command
    if (topLevelResults.command?.name == 'completion') {
      await super.runCommand(topLevelResults);
      return ExitCode.success.code;
    }

    // Verbose logs
    _logger
      ..detail('Argument information:')
      ..detail('  Top level options:');
    for (final option in topLevelResults.options) {
      if (topLevelResults.wasParsed(option)) {
        _logger.detail('  - $option: ${topLevelResults[option]}');
      }
    }
    if (topLevelResults.command != null) {
      final commandResult = topLevelResults.command!;
      _logger
        ..detail('  Command: ${commandResult.name}')
        ..detail('    Command options:');
      for (final option in commandResult.options) {
        if (commandResult.wasParsed(option)) {
          _logger.detail('    - $option: ${commandResult[option]}');
        }
      }
    }

    // Run the command or show version
    final int? exitCode;
    if (topLevelResults['version'] == true) {
      _logger.info(packageVersion);
      exitCode = ExitCode.success.code;
    } else {
      final configStore = CliConfigStore();
      final config = await configStore.read() ??
          const CliConfig(
            org: 'com.example',
            platforms: 'android,ios,linux,macos,web,windows',
          );

      if (config.isFirstRun) {
        _showWelcomeMessage();
        await configStore.write(config.copyWith(isFirstRun: false));
      }
      exitCode = await super.runCommand(topLevelResults);
    }

    // Check for updates only on explicit top-level version checks.
    final shouldCheckForUpdates =
        topLevelResults['version'] == true && topLevelResults.command == null;
    if (shouldCheckForUpdates) {
      await _checkForUpdates();
    }

    return exitCode;
  }

  /// Checks if the current version (set by the build runner on the
  /// version.dart file) is the most recent one. If not, show a prompt to the
  /// user.
  Future<void> _checkForUpdates() async {
    try {
      final latestVersion = await _pubUpdater.getLatestVersion(packageName);
      final isUpToDate = packageVersion == latestVersion;
      if (!isUpToDate) {
        _logger
          ..info('')
          ..info('''
${lightYellow.wrap('Update available!')} ${lightCyan.wrap(packageVersion)} \u2192 ${lightCyan.wrap(latestVersion)}
Run ${lightCyan.wrap('$executableName update')} to update''');
      }
    } on Exception catch (_) {
      _logger.err('Failed to check for updates.');
    }
  }

  void _showWelcomeMessage() {
    _logger
      ..info('')
      ..info(lightCyan.wrap(styleBold.wrap('🚀 Welcome to xdevs_cli!')))
      ..info('')
      ..info(
        'Thank you for installing ${lightCyan.wrap('xdevs_cli')}. '
        'This tool will help you set up Flutter projects with a solid architecture.',
      )
      ..info('')
      ..info(
        'Get started by running: '
        '${lightCyan.wrap('xdevs_cli create <project_name>')}',
      )
      ..info('')
      ..info(styleDim.wrap('Made with ❤️ by XitoDev'))
      ..info('');
  }
}
