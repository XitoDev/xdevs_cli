## xdevs_cli 🚀

[![License: MIT][license_badge]][license_link]

A Flutter Command-Line Interface designed by [XitoDev](https://github.com/XitoDev) to quickly bootstrap scalable Flutter projects and feature modules based on Clean Architecture principles.

---

## What's included? 📦

When you generate a project with `xdevs_cli`, it comes pre-configured with:

- **State Management**: [Riverpod](https://pub.dev/packages/flutter_riverpod), [Bloc](https://pub.dev/packages/flutter_bloc) or [Cubit](https://pub.dev/packages/flutter_bloc).
- **Routing**: [GoRouter](https://pub.dev/packages/go_router).
- **Code Generation & Data Models**: [Dart Mappable](https://pub.dev/packages/dart_mappable).
- **Linter**: Strictly follows Very Good Analysis rules.
- **Flutter 3.47+ Support**: Native support for standalone `material_ui` and `cupertino_ui` packages.

## Getting Started 🚀

Activate globally via [pub.dev](https://pub.dev):

```sh
dart pub global activate xdevs_cli
```

## Usage

### Create a new project

This command creates a complete Flutter app with your preferred configuration.

```sh
xdevs_cli create my_app
```

**Options:**
- `--directory`: Base directory where the project will be created.
- `--wd`: Create the project in the current working directory (ignores configuration).
- `--state-management` / `-s`: Choose between `riverpod` (default), `bloc`, or `cubit`.
- `--ui`: For Flutter 3.47+, choose between `material` or `cupertino` to use the new standalone UI packages.
- `--platforms` / `-p`: Comma-separated list of platforms.
- `--org` / `-o`: Reverse-domain organization name.

### Configuration

Set default values for your projects to speed up your workflow.

```sh
xdevs_cli config
```

### Create new features

Scaffold the Domain, Data, and Presentation layers for a new feature.

```sh
# Create a single feature
xdevs_cli feature settings

# Create multiple features at once (comma-separated)
xdevs_cli feature auth,home,profile
```

**Tip:** You can use the short alias `f` instead of `feature`:
```sh
xdevs_cli f orders
```

## Running Tests 🧪

To run all unit tests:

```sh
dart test
```

---

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
