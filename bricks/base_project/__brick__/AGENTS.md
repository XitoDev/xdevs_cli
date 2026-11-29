# {{project_name.snakeCase()}}

Generado con `xdevs_cli`. La configuración exacta está en `.xdevs_cli.json`.

## Comandos

```sh
flutter pub get
{{#is_riverpod}}
dart run build_runner build -d
{{/is_riverpod}}
flutter analyze
flutter test
xdevs_cli feature <feature_name>
xdevs_cli feature auth,home,profile
```

## Arquitectura

- `lib/features/<feature>/domain`: entidades, repositorios abstractos y casos de uso; sin dependencias de UI.
- `lib/features/<feature>/data`: datasources, modelos y repositorios concretos.
- `lib/features/<feature>/presentation`: estado, pantallas y widgets.

Al añadir una feature, usa `xdevs_cli feature <nombre>` en lugar de crear archivos a mano. Lee `.xdevs_cli.json` para saber qué manejo de estado y estilo UI usa este proyecto.
