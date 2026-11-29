import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:xdevs_cli/src/commands/config_command.dart';
import 'package:xdevs_cli/src/config/cli_config.dart';
import 'package:xdevs_cli/src/config/cli_config_store.dart';
import 'package:xdevs_cli/src/config/cli_options.dart';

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
        ..addCommand(
          ConfigCommand(
            logger: logger,
            configStore: configStore,
            hasTerminal: () => false,
          ),
        );
    });

    setUpAll(() {
      registerFallbackValue(const CliConfig(org: 'org', platforms: 'p'));
    });

    test('can be instantiated without explicit store', () {
      final command = ConfigCommand(logger: logger);
      expect(command, isNotNull);
    });

    test(
      'returns usage when no terminal and no arguments are provided',
      () async {
        final result = await commandRunner.run(['config']);

        expect(result, equals(ExitCode.usage.code));
        verify(
          () => logger.err(any(that: contains('No terminal detected'))),
        ).called(1);
        verifyNever(() => configStore.write(any()));
      },
    );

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

    test(
      'keeps existing defaults when only new options are provided',
      () async {
        when(() => configStore.read()).thenAnswer(
          (_) async => const CliConfig(org: 'com.old', platforms: 'web'),
        );

        final result = await commandRunner.run([
          'config',
          '--state-management',
          'minimal_mvn',
          '--ui',
          'material',
        ]);

        expect(result, equals(ExitCode.success.code));
        verify(
          () => configStore.write(
            any(
              that: isA<CliConfig>()
                  .having((c) => c.org, 'org', 'com.old')
                  .having((c) => c.platforms, 'platforms', 'web')
                  .having(
                    (c) => c.stateManagement.value,
                    'stateManagement',
                    'minimal_mvn',
                  )
                  .having((c) => c.ui.value, 'ui', 'material'),
            ),
          ),
        ).called(1);
      },
    );
  });
}
