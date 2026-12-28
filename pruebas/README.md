# Pruebas e informes · Inventario (Grupo 2)

Índice de lo entregado del cuaderno *Pruebas e informes automatizados* y
declaración de uso de asistentes de IA. El trabajo es individual: cada paquete
tiene su propia carpeta y su propio apartado en este archivo.

## Paquete A · Categorías y productos (@maanu-7)

### Entregas

| Ejercicio | Contenido | Archivos |
|---|---|---|
| 1 | Plan de pruebas, casos, umbrales y trazabilidad | [`plan.md`](paquete-a/plan.md) · [`umbrales.json`](../rendimiento/paquete-a/umbrales.json) |
| 2 | Pruebas unitarias y de componentes, informes y cobertura | [`lib/modelo/`](../inventario-app/inventario_app/lib/modelo) · [`test/modelo/`](../inventario-app/inventario_app/test/modelo) · [`formulario_producto_test.dart`](../inventario-app/inventario_app/test/formulario_producto_test.dart) · [`tool/pruebas.dart`](../inventario-app/inventario_app/tool/pruebas.dart) |

Para pasar las pruebas de la app y generar los informes (JUnit y cobertura en
`informes/flutter/`), desde `inventario-app/inventario_app/`:

```
flutter pub get
dart run tool/pruebas.dart
```

### Uso de asistentes de IA

| Ejercicio | Herramienta | Para qué |
|---|---|---|
| 1 | Claude | Redacción del plan de pruebas: riesgos, diseño de casos, umbrales con su justificación y matriz de trazabilidad. |
| 1 | Claude Code | Comprobación de los cálculos de IVA, corrección del ejemplo de redondeo con `double` y subida de los archivos al repositorio. |
| 2 | Claude | Código de `lib/modelo/` y su uso en el formulario, pruebas unitarias y de componentes, y script de informes. |
| 2 | Claude Code | Revisión y ejecución de las pruebas, corrección de la instalación de `junitreport`, actualización del plan y subida al repositorio. |
