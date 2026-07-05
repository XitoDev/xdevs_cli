import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:xdevs_cli/src/commands/config_command.dart';
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';

class _MockLogger extends Mock implements Logger {}

class _MockCliConfigStore extends Mock implements CliConfigStore {}

void main() {
  group('ConfigCommand', () {
    late Logger logger;
    late CliConfigStore configStore;
    late CommandRunner<int> commandRunner;

    setUp(() {
      logger = _MockLogger();
      configStore = _MockCliConfigStore();

      when(() => configStore.read()).thenAnswer((_) async => null);
      when(() => configStore.write(any())).thenAnswer((_) async {});

      when(
        () => logger.prompt(any(), defaultValue: any(named: 'defaultValue')),
      ).thenAnswer((invocation) {
        return invocation.namedArguments[#defaultValue] as String;
      });

      commandRunner = CommandRunner<int>('xdevs_cli', 'Test runner')
        ..addCommand(ConfigCommand(logger: logger, configStore: configStore));
    });

    setUpAll(() {
      registerFallbackValue(const CliConfig(org: 'org', platforms: 'p'));
    });

    test('can be instantiated without explicit store', () {
      final command = ConfigCommand(logger: logger);
      expect(command, isNotNull);
    });

    test('prompts for defaults when no arguments provided', () async {
      when(
        () => logger.prompt('Default org', defaultValue: 'com.example'),
      ).thenReturn('com.test');
      when(
        () => logger.prompt(
          'Default platforms',
          defaultValue: 'android,ios,linux,macos,web,windows',
        ),
      ).thenReturn('ios');

      final result = await commandRunner.run(['config']);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => configStore.write(
          any(
            that: isA<CliConfig>()
                .having((c) => c.org, 'org', 'com.test')
                .having((c) => c.platforms, 'platforms', 'ios'),
          ),
        ),
      ).called(1);
      verify(() => logger.success('Defaults saved.')).called(1);
    });

    test('uses provided arguments and skips prompts', () async {
      final result = await commandRunner.run([
        'config',
        '--org',
        'com.new',
        '--platforms',
        'android',
      ]);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => configStore.write(
          any(
            that: isA<CliConfig>()
                .having((c) => c.org, 'org', 'com.new')
                .having((c) => c.platforms, 'platforms', 'android'),
          ),
        ),
      ).called(1);
      verifyNever(
        () => logger.prompt(any(), defaultValue: any(named: 'defaultValue')),
      );
    });

    test('reads existing config for prompt defaults', () async {
      when(() => configStore.read()).thenAnswer(
        (_) async => const CliConfig(org: 'com.old', platforms: 'web'),
      );

      when(
        () => logger.prompt('Default org', defaultValue: 'com.old'),
      ).thenReturn('com.old');
      when(
        () => logger.prompt('Default platforms', defaultValue: 'web'),
      ).thenReturn('web');

      final result = await commandRunner.run(['config']);

      expect(result, equals(ExitCode.success.code));
      verify(
        () => configStore.write(
          any(
            that: isA<CliConfig>()
                .having((c) => c.org, 'org', 'com.old')
                .having((c) => c.platforms, 'platforms', 'web'),
          ),
        ),
      ).called(1);
    });
  });
}
