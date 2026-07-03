## {{project_name.snakeCase()}}

## Starter Dependencies

- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod)
- [freezed_annotation](https://pub.dev/packages/freezed_annotation)
- [go_router](https://pub.dev/packages/go_router)
- [json_annotation](https://pub.dev/packages/json_annotation)
- [riverpod_annotation](https://pub.dev/packages/riverpod_annotation)
- [build_runner](https://pub.dev/packages/build_runner)
- [flutter_lints](https://pub.dev/packages/flutter_lints)
- [freezed](https://pub.dev/packages/freezed)
- [json_serializable](https://pub.dev/packages/json_serializable)
- [riverpod_generator](https://pub.dev/packages/riverpod_generator)


## Next steps

After creating a project with `xdevs_cli create <project_name>`, run the following commands:

```sh
# Enter the project
cd <project_name>

# Run the app
flutter run

# Create a new feature inside the project (from the project root or by passing --directory):
# Usage: xdevs_cli create feature <feature_name>
# Example:

# Create a single feature
xdevs_cli create feature my_new_feature

# Create multiple features (comma-separated). Existing features will be skipped and reported:
xdevs_cli create feature feature_one,feature_two,feature_three

# Open the project in your editor (optional)
# code .
```

If you prefer the short alias for the feature subcommand, you can also use:

```sh
xdevs_cli create f my_new_feature
```

Happy coding! 🚀