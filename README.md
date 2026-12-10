# retiro-mobile-app

Aplicación móvil operativa de Retiro Escolar Seguro. Este repositorio contiene únicamente el cliente móvil; las reglas de negocio, autenticación, APIs y datos pertenecen a [`retiro-backend-api`](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api).

## Alcance

- Usuarios: Padres y Guardias; las pantallas y acciones disponibles dependen del rol y de las APIs autorizadas por backend.
- Plataforma prevista: Flutter (Dart), con escaneo QR para el flujo de retiro del Guardia.
- Flujos de Padres, autorización y consulta solo deben conectarse cuando sus endpoints estén publicados. No replicar reglas de negocio en el cliente.

## Estado

Al revisar la rama `main` el 9 de diciembre de 2026, este repositorio solo contenía este README: la aplicación Flutter todavía no estaba creada. El issue de implementación es [#1](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-mobile-app/issues/1). Los pasos de desarrollo y build de abajo describen el trabajo previsto, no comandos ya disponibles en este repositorio.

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

## Responsabilidades del cliente

- Mostrar acciones según rol y respuestas del backend; la autorización real siempre se valida en el servidor.
- Para el Guardia, capturar y enviar el QR conforme al contrato de retiros; manejar QR inválido, expirado, ya consumido, falta de conectividad y respuesta pendiente sin indicar un retiro exitoso antes de confirmación del servidor.
- Para el Padre, mostrar solo información permitida por las APIs y notificaciones generales sin exponer datos sensibles en la pantalla bloqueada.
- Respetar controles móviles definidos por requisitos y plataforma. Las claves de firma de Android/iOS y credenciales de servicios externos no se versionan ni se incluyen en el APK.

## Flujo de trabajo

1. Revisar el issue y coordinar con backend los contratos de autenticación, permisos, QR y notificaciones.
2. Crear una rama corta, por ejemplo `feat/1-guardian-qr-flow`.
3. Implementar estados de carga/error y manejo de red, sesión expirada y respuestas idempotentes del servidor.
4. Añadir pruebas de lógica/pantallas y validar contra contratos publicados; las pruebas con mocks no sustituyen integración real.
5. Abrir PR hacia `main`, enlazar el issue, informar análisis/pruebas/build y pedir revisión. Cambios de contrato se coordinan con backend y web cuando afecten recursos comunes.

## Desarrollo y CI previstos

Una vez creado el proyecto Flutter, documentar aquí los comandos reales de instalación, análisis, pruebas y build. El CI pendiente debe ejecutar `flutter analyze`, pruebas y un build de verificación. La firma y publicación de releases son pasos separados, protegidos por secretos y ambientes de GitHub; nunca subir keystores, certificados ni tokens.

## Repositorios relacionados

- [Backend API y contratos compartidos](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api)
- [Cliente web administrativo](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-admin-web)
- [Arquitectura e integración de los tres repositorios](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/microservices-architecture.md#7-plan-de-trabajo-en-github-e-integraci%C3%B3n-de-los-tres-repositorios)

No almacenar credenciales, llaves privadas, tokens reales ni datos personales de estudiantes en el repositorio, archivos de configuración versionados, builds ni issues.