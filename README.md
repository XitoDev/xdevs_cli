## xdevs_cli

[![License: MIT][license_badge]][license_link]

A Flutter Command-Line Interface designed by [XitoDev](https://github.com/XitoDev) to quickly bootstrap scalable Flutter projects and feature modules based on Clean Architecture principles.

---

## What's included? 📦

When you generate a project with `xdevs_cli`, it comes pre-configured with:

- **State Management**: [Riverpod](https://pub.dev/packages/flutter_riverpod)
- **Routing**: [GoRouter](https://pub.dev/packages/go_router)
- **Code Generation & Data Models**: [Dart Mappable](https://pub.dev/packages/dart_mappable)
- **Linter**: Strictly follows Very Good Analysis rules.

## Getting Started 🚀

Activate globally via [pub.dev](https://pub.dev):

```sh
dart pub global activate xdevs_cli
```

## Usage

### Create a new project

This command creates a complete Flutter app configured with Riverpod, GoRouter, and Dart Mappable.

```sh
xdevs_cli create my_app
```

### Create new features

Navigate to your project (or any folder inside it) and create one or multiple features at once. This scaffolds the Domain, Data, and Presentation layers for you.

```sh
# Enter the project
cd my_app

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

To run all unit tests with coverage:

```sh
dart pub global activate coverage
dart test --coverage=coverage
dart pub global run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info
```

---

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT