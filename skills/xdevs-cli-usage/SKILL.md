---
name: xdevs-cli-usage
description: "Use xdevs_cli to scaffold adaptive Flutter apps, add features, and discover commands via the agent manifest."
---

# xdevs-cli-usage

Use this skill when a task requires creating or extending a Flutter project with `xdevs_cli`.

## Discover commands first

Run `xdevs_cli manifest` before choosing flags. It returns JSON with commands, aliases, defaults, examples and exit codes. Treat it as the source of truth; never guess a flag or alias.

```sh
xdevs_cli manifest
```

## Install or update the CLI

```sh
dart pub global activate xdevs_cli
xdevs_cli update
```

## Create a project

```sh
xdevs_cli create my_app
xdevs_cli create my_app -s minimal_mvn --ui adaptive
xdevs_cli create my_app --sm riverpod --ui cupertino --json
```

Key options:

| Option | Values | Default |
| --- | --- | --- |
| `--state-management`, `-s`, `--sm` | `riverpod`, `minimal_mvn` | `riverpod` |
| `--ui` | `material`, `cupertino`, `adaptive` | `adaptive` |
| `--org`, `-o` | reverse-domain org | `com.example` |
| `--platforms`, `-p` | comma-separated platforms | all Flutter platforms |
| `--description`, `-d` | project description | generated description |
| `--directory` | existing base directory | current directory |
| `--json` | one JSON result line on stdout | off |

`-s` means state management only; there is no short flag for `--ui`.

After creation, verify the project:

```sh
cd my_app
flutter analyze --fatal-infos
flutter test
```

## Add features

Run inside the project or pass `--directory`. Feature generation reads `.xdevs_cli.json`, so state management and UI match the original project.

```sh
xdevs_cli feature auth
xdevs_cli feature auth,home,profile
xdevs_cli f orders --json
```

Existing features are skipped. With `--json`, expect `created`, `skipped`, `invalid` and `failed` arrays.

## Configure defaults

```sh
xdevs_cli config --state-management minimal_mvn --ui material
xdevs_cli config --org com.mycompany --platforms android,ios,web
```

Without a terminal, pass at least one option; `config` will not prompt.

## Generated project contract

- `flutter create` owns `pubspec.yaml`, `.gitignore` and `README.md`.
- The brick adds `lib/`, `test/widget_test.dart`, `AGENTS.md` and `.xdevs_cli.json`.
- Read `AGENTS.md` in the generated project before editing its architecture.
- `build_runner` runs automatically for Riverpod projects.

## Exit codes and automation

`0` success, `64` usage error, `65` data error, `70` software error. Use `--json` on `create` and `feature` for machine-readable results and check the `exitCode` field.

## Guidelines

- Prefer the canonical long flags in scripts; use `-s` or `--sm` only when brevity matters.
- Validate every generated project with `flutter analyze --fatal-infos` and `flutter test`.
- Do not invent flags that are absent from `xdevs_cli manifest`.
