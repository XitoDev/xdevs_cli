## {{project_name.snakeCase()}}

## Dependencies

Dependencias principales instaladas por este proyecto (enlaces a pub.dev):

- [args](https://pub.dev/packages/args)
- [cli_completion](https://pub.dev/packages/cli_completion)
- [mason](https://pub.dev/packages/mason)
- [mason_logger](https://pub.dev/packages/mason_logger)
- [path](https://pub.dev/packages/path)
- [pub_updater](https://pub.dev/packages/pub_updater)

Dependencias de desarrollo:

- [build_runner](https://pub.dev/packages/build_runner)
- [build_verify](https://pub.dev/packages/build_verify)
- [build_version](https://pub.dev/packages/build_version)
- [mocktail](https://pub.dev/packages/mocktail)
- [test](https://pub.dev/packages/test)
- [very_good_analysis](https://pub.dev/packages/very_good_analysis)

## Next steps

Después de crear un proyecto con `xdevs_cli create <project_name>`, puedes ejecutar los siguientes comandos:

```sh
# Entrar al proyecto
cd <project_name>

# Ejecutar la app
flutter run

# Crear una nueva feature dentro del proyecto (desde la raíz del proyecto o pasando --directory):
# Sintaxis: xdevs_cli create feature <feature_name>
# Ejemplo:
xdevs_cli create feature my_new_feature

# Abre el proyecto en tu editor (opcional)
# code .
```

Si prefieres el alias corto para la subcomando de feature, también puedes usar:

```sh
xdevs_cli create f my_new_feature
```