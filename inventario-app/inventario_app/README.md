# Inventario · Meseta

Aplicación Flutter para Android y web. La pantalla inicial funciona sin el backend.

Desde `inventario-app/inventario_app/`, ejecuta `flutter pub get`. Para abrir la aplicación en Chrome usa `flutter run -d chrome`. Para Android, consulta `flutter devices` y ejecuta `flutter run -d <id>` con el identificador del dispositivo o emulador.

## Organización de lib

- `models/` — modelos de datos.
- `services/` — comunicación con la API.
- `providers/` — estado compartido.
- `screens/` — pantallas.
- `widgets/` — componentes reutilizables.

## Comprobaciones

Ejecuta `flutter analyze` y `flutter test` antes de abrir una Pull Request.
