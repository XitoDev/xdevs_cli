# Changelog

## 1.0.0 (2026-11-29)


### Features

* add an Agent Skill for using the CLI
* ship compilable Flutter boilerplate and agent manifest ([ccd96e7](https://github.com/XitoDev/xdevs_cli/commit/ccd96e705c7560aca46ec4485359bd3d436963b3))
* ship compilable Flutter boilerplate and agent manifest ([b279c08](https://github.com/XitoDev/xdevs_cli/commit/b279c08c9fa843a579a8be60bd5f0255e03a38b0))


### Bug Fixes

* normalize brick line endings for bundle generation ([6d0b988](https://github.com/XitoDev/xdevs_cli/commit/6d0b98818fc0a497e0e3c056762a6d2c1969b239))

## 0.1.0

- Fixed generated projects so they compile and analyze cleanly with `material_ui`, `cupertino_ui`, Riverpod and `minimal_mvn`.
- Added selectable state management via `--state-management`, `-s` and `--sm`.
- Added selectable UI style via `--ui`, with `adaptive` as the default.
- Added `manifest` for agents and scripts, plus `--json` output on `create` and `feature`.
- Added `.xdevs_cli.json` so `feature` reuses the project configuration.
- Fixed Windows process arguments, feature dependencies, `build_runner`, exit codes and non-interactive `config`.
- Stopped overwriting `pubspec.yaml`, `.gitignore` and `README.md` created by Flutter.

## 0.0.1

- Initial version.
