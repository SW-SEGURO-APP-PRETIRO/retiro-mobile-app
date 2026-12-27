# retiro-mobile-app

Aplicación móvil operativa de Retiro Escolar Seguro. Este repositorio contiene únicamente el cliente móvil; las reglas de negocio, autenticación, APIs y datos pertenecen a [`retiro-backend-api`](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api).

## Alcance

- Usuarios: Padres y Guardias; las pantallas y acciones disponibles dependen del rol y de las APIs autorizadas por backend.
- Plataforma prevista: Flutter (Dart), con escaneo QR para el flujo de retiro del Guardia.
- Flujos de Padres, autorización y consulta solo deben conectarse cuando sus endpoints estén publicados. No replicar reglas de negocio en el cliente.

## Estado

Al revisar la rama `main` el 10 de diciembre de 2026, este repositorio solo contenía este README: la aplicación Flutter todavía no estaba creada. El issue de implementación es [#1](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-mobile-app/issues/1). Los pasos de desarrollo y build de abajo describen el trabajo previsto, no comandos ya disponibles en este repositorio.

## Preparar el proyecto local

Requisitos: Git, Flutter SDK y Android SDK configurados. Comprueba el entorno:

```powershell
flutter doctor -v
```

Desde la raíz clonada, crea una rama vinculada al issue antes de generar el scaffold:

```powershell
git switch -c feat/1-mobile-shell
```

Como el README ya está en la raíz y Flutter puede generar su propio README, crea el scaffold en una carpeta temporal y copia solo los archivos de proyecto. En PowerShell:

```powershell
$scaffold = Join-Path $env:TEMP 'retiro_mobile_app_scaffold'
if (Test-Path $scaffold) { throw "La carpeta temporal ya existe: $scaffold" }
flutter create --project-name retiro_mobile_app --platforms android,ios $scaffold
Copy-Item "$scaffold\pubspec.yaml" .
Copy-Item "$scaffold\analysis_options.yaml" .
Copy-Item "$scaffold\.gitignore" .
Copy-Item -Recurse "$scaffold\lib" .
Copy-Item -Recurse "$scaffold\test" .
Copy-Item -Recurse "$scaffold\android" .
Copy-Item -Recurse "$scaffold\ios" .
```

Si el alcance acordado es solo Android, cambia `--platforms android,ios` por `--platforms android` y omite la copia de `ios`. iOS requiere macOS/Xcode para compilar y probar. Después valida `pubspec.yaml` y ejecuta:

```powershell
flutter pub get
flutter analyze
flutter test
```

## Estructura inicial sugerida

El repositorio todavía no define carpetas Dart. Para el issue #1, inicia con una organización por funcionalidades:

```text
lib/
  main.dart
  app/          # bootstrap, rutas y configuración global
  core/         # configuración por ambiente, red y errores
  features/
    auth/
    parent/
    guard/
    qr/
    notifications/
  shared/       # elementos reutilizables entre funcionalidades
test/
```

Esta estructura es un punto de partida, no código ni una decisión ya implementada. Acordar gestor de estado y navegación en el issue/PR antes de añadir paquetes. La arquitectura menciona `mobile_scanner` y `web_socket_channel`; incorporarlos cuando los contratos y flujos estén definidos.

## Documentación de producto

- [Requisitos funcionales y de seguridad](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/system-requirements.md): reglas de autorización, retiro, evidencia y notificaciones aplicables al cliente.
- [Arquitectura e integración](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/microservices-architecture.md): stack móvil y responsabilidades (secciones 2 y 6), flujo objetivo de retiro (sección 4.5) e integración (sección 4.1).
- [Contrato JWT](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/contracts/jwt.md): contrato objetivo de autenticación de microservicios; no asumir que ya reemplaza las sesiones del monolito.
- [Plan de épicas e issues móvil](docs/epics-and-issues-roadmap.md): pantallas, entregables, responsable y etiquetas propuestos para este repositorio.
- [Coordinación común de Projects e integración](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/project-coordination.md): tablero y dependencias compartidos por backend, web y móvil.

## Integración con backend

```text
App Flutter ── HTTPS/WSS ──> Caddy / API Gateway
                                  └──> APIs publicadas por retiro-backend-api
```

- Configurar la URL del Gateway por ambiente mediante configuración de build segura y explícita; no fijar URLs locales o productivas en la lógica de negocio.
- Consumir los endpoints y modelos publicados por OpenAPI. No inventar rutas, payloads, códigos de error, roles o eventos. Mocks sirven para desarrollo temprano, no prueban integración.
- El monolito backend existente usa sesiones Django; JWT RS256 corresponde a la arquitectura de microservicios. Usar el flujo disponible y seguir el contrato [`JWT`](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/contracts/jwt.md) cuando `ms-auth` esté implementado.
- Enviar access tokens y renovar sesión solo según el contrato vigente. No guardar tokens de forma insegura, imprimirlos en logs ni incluirlos en URLs. Usar WSS solo en las rutas documentadas.
- La app se conecta al Gateway público/local, nunca directamente a SQL Server, Redis, RabbitMQ ni servicios internos.
- El contrato JWT actual describe token WSS en query string, en conflicto con la regla de no enviar tokens en URLs. Esperar una decisión documentada de backend y clientes antes de implementar ese handshake.

## Responsabilidades del cliente

- Mostrar acciones según rol y respuestas del backend; la autorización real siempre se valida en el servidor.
- Para el Guardia, capturar y enviar el QR conforme al contrato de retiros; manejar QR inválido, expirado, ya consumido, falta de conectividad y respuesta pendiente sin indicar un retiro exitoso antes de confirmación del servidor.
- Para el Padre, mostrar solo información permitida por las APIs y notificaciones generales sin exponer datos sensibles en la pantalla bloqueada.
- Respetar controles móviles definidos por requisitos y plataforma. Las claves de firma de Android/iOS y credenciales de servicios externos no se versionan ni se incluyen en el APK.

## Flujo de trabajo

1. Tomar como alcance el [issue #1](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-mobile-app/issues/1): aplicación Flutter para Padres y Guardias.
2. Coordinar con backend los contratos publicados de autenticación, permisos, autorizaciones, QR y notificaciones.
3. Implementar navegación por rol, estados de red/carga/error y expiración de sesión. El backend sigue siendo quien autoriza las operaciones.
4. Para Guardia, enviar el QR y reflejar éxito solo después de la confirmación del servidor; tratar inválido, expirado, consumido y desconexión. Para Padre, mostrar solo información permitida y evitar datos sensibles en notificaciones visibles en pantalla bloqueada.
5. Añadir pruebas de lógica/pantallas. Mocks no sustituyen las pruebas contra endpoints reales.
6. Abrir PR a `main`, enlazar el issue, reportar análisis/pruebas/build y solicitar revisión. Cambios de contrato se coordinan con backend y web si afectan recursos compartidos.

## Validación y publicación

Antes del PR, ejecutar `flutter analyze` y `flutter test`; compilar la plataforma acordada. Firma y publicación de releases son pasos separados, protegidos por ambientes y secretos; nunca subir keystores, certificados ni tokens.

### Revisión automática (CI)

`.github/workflows/build-apk.yml` corre en cada PR y en cada fusión en `main`.

| Job | Para qué sirve | Qué ejecuta |
|---|---|---|
| `detectar` | Saber si ya hay una app que revisar | Busca `pubspec.yaml` o archivos `.dart` |
| `calidad` | Que el código esté ordenado, sin errores y pase sus pruebas | `dart format`, `flutter analyze` y `flutter test` |
| `apk` | Que la app se pueda empaquetar para Android | `flutter build apk --release`; el APK se descarga durante 7 días |
| `secretos` | Que nadie suba claves ni la firma de la app | `gitleaks` y rechazo de keystores, llaves y `.env` |
| `dependencias` | Que una PR no agregue librerías con fallos graves | `dependency-review`, solo en PR |
| `resultado` | Un solo ✅ o ❌ | Falla si otro job falló, se canceló o se saltó sin motivo |

`calidad` y `apk` se saltan hasta que exista el proyecto Flutter y se activan solos cuando llegue. El proyecto va en la raíz, con `pubspec.lock` incluido. Usa la misma versión de Flutter que el workflow, o cambia allí `FLUTTER_VERSION` y `FLUTTER_SHA256`. Antes de subir, ejecuta `dart format lib test`.

El APK del CI es solo para probar: no usa la firma de publicación. Esa firma, con secretos de GitHub Environments, sigue pendiente en el [#18](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-mobile-app/issues/18).

## Repositorios relacionados

- [Backend API y contratos compartidos](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api)
- [Cliente web administrativo](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-admin-web)
- [Arquitectura e integración de los tres repositorios](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/microservices-architecture.md#7-plan-de-trabajo-en-github-e-integraci%C3%B3n-de-los-tres-repositorios)

No almacenar credenciales, llaves privadas, tokens reales ni datos personales de estudiantes en el repositorio, archivos de configuración versionados, builds ni issues.