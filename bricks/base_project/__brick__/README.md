## {{project_name.snakeCase()}}

## Starter Dependencies

- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod)
- [dart_mappable](https://pub.dev/packages/dart_mappable)
- [go_router](https://pub.dev/packages/go_router)
- [riverpod_annotation](https://pub.dev/packages/riverpod_annotation)
- [build_runner](https://pub.dev/packages/build_runner)
- [flutter_lints](https://pub.dev/packages/flutter_lints)
- [dart_mappable_builder](https://pub.dev/packages/dart_mappable_builder)
- [riverpod_generator](https://pub.dev/packages/riverpod_generator)


## Architecture & Folder Structure 🏗️

This project follows **Clean Architecture** principles and implements the **MVVM (Model-View-ViewModel)** pattern for the presentation layer.

Inside the `lib/` directory, the code is structured by features (`lib/features/`). Each feature contains three main layers:

- **Domain Layer (`domain/`)**: Contains your core business rules (Entities) and Interfaces (Repositories). It is independent of any external packages.
- **Data Layer (`data/`)**: Implements the repositories defined in the domain layer. Handles data sources (APIs, Local DBs) and mapping to Data Models using `dart_mappable`.
- **Presentation Layer (`presentation/`)**: Contains the UI widgets, screens, and ViewModels (using Riverpod) that manage the state of the views.

### Generating Features

To quickly scaffold a new feature with this exact architecture, run:

```sh
xdevs_cli feature <feature_name>
# OR
xdevs_cli f <feature_name>
```

Example: `xdevs_cli feature auth` will generate `lib/features/auth` with the domain, data, and presentation folders ready to go!

## Getting Started 🚀

1. Install dependencies: `flutter pub get`
2. Run code generation for Data Models and Riverpod Providers:
   ```sh
   dart run build_runner build -d
   ```
3. Run the app: `flutter run`
Happy coding! 🚀