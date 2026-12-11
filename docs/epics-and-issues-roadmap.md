# Plan de épicas e issues — Aplicación móvil

## Alcance

Este plan contiene solo entregables del cliente Flutter `retiro-mobile-app`. El backend es propietario de las reglas de negocio, autorizaciones, cuentas, emisión/validación del QR y datos. Los códigos `APP-*` identifican issues propuestos, no números de GitHub.

El issue padre existente [#1 aplicación Flutter](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-mobile-app/issues/1) se conserva como épica general. Las subtareas enumeradas todavía no están creadas. **Responsable/assignee sugerido para estos issues:** Esteban (`@estebanda2k1`), según la matriz de arquitectura.

La coordinación común de GitHub Projects, contratos entre repositorios, dependencias y release está en el [plan compartido](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/project-coordination.md). No crear una organización GitHub nueva: el Project propuesto pertenece a `SW-SEGURO-APP-PRETIRO`.

El móvil contempla Padre, Guardia y Cuidador Fijo, que son roles con cuenta. El Cuidador Temporal no tiene cuenta, perfil ni correo: el Padre comparte su QR estático por un canal externo. No crearle login ni flujo de cuenta móvil.

## Etiquetas propuestas para este repositorio

| Etiqueta | Uso |
|---|---|
| `type:epic` | Issue padre/épica |
| `type:feature` | Función o pantalla |
| `type:integration` | Integración REST/WSS/FCM |
| `type:test` | Pruebas |
| `type:infra` | CI, build y distribución |
| `area:mobile` | Aplicación Flutter |
| `security` | Control o requisito de seguridad |

Se pueden añadir las etiquetas genéricas existentes `enhancement` y `documentation`. No etiquetar entregables exclusivos de la app como `area:backend`.

## Épica APP-1 — Base de aplicación y sesión segura

**Issue padre:** #1. **Responsable sugerido:** `@estebanda2k1`. **Etiquetas:** `type:epic`, `area:mobile`.

- **APP-1.1 — Crear estructura Flutter y navegación según rol.** Etiquetas: `type:feature`, `area:mobile`. Criterios: módulos/rutas separadas para Padre, Guardia y Cuidador Fijo; configuración local, pruebas y producción.
- **APP-1.2 — Implementar inicio de sesión y 2FA.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: credenciales; código TOTP; error genérico/bloqueo; sesión expirada. Consumir solo endpoints publicados.
- **APP-1.3 — Recuperación de cuenta y cambio de contraseña temporal.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: solicitud de recuperación, token/código, nueva contraseña y cambio forzoso al primer ingreso de Cuidador Fijo.
- **APP-1.4 — Proteger sesión y datos locales.** Etiquetas: `type:feature`, `area:mobile`, `security`. Criterios: almacenamiento seguro de sesión, cierre/expiración, no registrar tokens/datos infantiles en logs y bloquear capturas en las pantallas sensibles del Guardia.
- **APP-1.5 — Crear componentes comunes y estados de conectividad.** Etiquetas: `type:feature`, `area:mobile`. Criterios: carga, vacío, error, reintento, offline y permisos denegados sin presentar operaciones fallidas como exitosas.

## Épica APP-2 — Flujos del Padre

**Issue padre:** #1. **Responsable sugerido:** `@estebanda2k1`. **Etiquetas:** `type:epic`, `area:mobile`.

- **APP-2.1 — Inicio y resumen familiar.** Etiquetas: `type:feature`, `area:mobile`. Pantallas: inicio con hijos vinculados, estado de autorizaciones y últimos retiros/notificaciones. Solo mostrar hijos del padre autenticado.
- **APP-2.2 — Lista y detalle de hijos.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: listado y detalle autorizado (curso/estado/horario/datos permitidos); fotos se cargan solo para una finalidad autorizada, sin caché persistente innecesaria.
- **APP-2.3 — Gestionar autorizaciones de cuidadores.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: lista por estudiante/estado; solicitud de autorización fija o temporal; formulario temporal con nombres, apellidos, documento y foto de documento, sin teléfono/correo; detalle/estado. Al aprobarse la autorización temporal, mostrar su QR estático y opción para compartir por canal externo (por ejemplo, WhatsApp). El temporal no inicia sesión ni obtiene cuenta en la app.
- **APP-2.4 — Revocar autorizaciones y reautenticarse.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: confirmación de revocación y reautenticación contraseña+TOTP; indicar el estudiante afectado y las consecuencias para un QR grupal.
- **APP-2.5 — Mostrar QR del Cuidador Fijo.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: seleccionar estudiante(s) elegibles, QR dinámico y cuenta regresiva/expiración. Backend emite/valida QR; no implementar HMAC en el cliente.
- **APP-2.6 — Consultar historial de retiros y evidencia autorizada.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: lista/detalle de retiros de hijos propios y visualización autorizada de evidencia. Respetar retención/permisos y no guardar archivos de forma persistente.
- **APP-2.7 — Notificaciones y chat del Padre.** Etiquetas: `type:integration`, `area:mobile`. Pantallas: bandeja/detalle de alertas sanitizadas y salas institucionales disponibles. WSS/FCM usan contratos del backend.
- **APP-2.8 — Perfil y seguridad del Padre.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: perfil, membresía/institución, cambio de contraseña, cierre de sesión y recuperación.

## Épica APP-3 — Flujos del Guardia

**Issue padre:** #1. **Responsable sugerido:** `@estebanda2k1`. **Etiquetas:** `type:epic`, `area:mobile`, `security`.

- **APP-3.1 — Inicio operativo y contexto de puerta.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: resumen de turno, puerta asignada, conectividad y acceso al escáner. No permitir cambiar la puerta mediante datos no autorizados.
- **APP-3.2 — Escáner QR y manejo de cámara.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: permiso/denegación de cámara; escáner; QR inválido, expirado o reutilizado; estado de validación. Bloquear capturas en todo el flujo.
- **APP-3.3 — Resultado de validación y personas autorizadas.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: cuidador verificado, hijos incluidos y datos/fotos mínimos descifrados al vuelo solo tras validación exitosa en puerta y horario.
- **APP-3.4 — Confirmar entrega total o parcial.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: seleccionar cada estudiante efectivamente entregado y confirmar individualmente; los no entregados quedan pendientes y requieren QR nuevo, sin reactivar el consumido.
- **APP-3.5 — Capturar evidencia fotográfica de entrega.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: captura, vista previa en memoria, confirmar o repetir, estado de carga y resultado. No persistir fotos/datos en galería, caché ni almacenamiento local.
- **APP-3.6 — Confirmación y resultado de operación.** Etiquetas: `type:feature`, `area:mobile`. Pantallas: recibo/resumen por estudiante entregado; fallo recuperable; retiro ya registrado ese día. Evitar doble envío y comunicar errores del backend.
- **APP-3.7 — Limpiar datos temporales al salir/cambiar contexto.** Etiquetas: `type:feature`, `area:mobile`, `security`. Criterios: liberar fotos/identidades de memoria al cerrar resultado, expirar sesión o cambiar pantalla; mantener protección de capturas en pantallas sensibles.

## Épica APP-4 — Flujos del Cuidador Fijo

**Issue padre:** #1. **Responsable sugerido:** `@estebanda2k1`. **Etiquetas:** `type:epic`, `area:mobile`.

- **APP-4.1 — Inicio y perfil del Cuidador Fijo.** Etiquetas: `type:feature`, `area:mobile`. Pantallas: bienvenida, perfil/membresía y estudiantes para los que tiene autorización vigente; nunca enumerar otros estudiantes.
- **APP-4.2 — Generar/mostrar QR dinámico autorizado.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: selección de pase disponible, QR rotativo/contador, expiración y estado de uso. Emisión backend; agrupar solo estudiantes con la misma hora de salida.
- **APP-4.3 — Consultar autorizaciones y notificaciones.** Etiquetas: `type:feature`, `area:mobile`. Pantallas: autorizaciones vigentes/revocadas y avisos permitidos; no permitir acciones reservadas al Padre o al Administrador Escolar.
- **APP-4.4 — Perfil y cambio de contraseña temporal.** Etiquetas: `type:feature`, `area:mobile`, `security`. Pantallas: cambio obligatorio, perfil básico, cierre y recuperación según contrato.

## Épica APP-5 — Integración, pruebas y distribución móvil

**Issue padre:** #1. **Responsable sugerido:** `@estebanda2k1`. **Etiquetas:** `type:epic`, `area:mobile`.

- **APP-5.1 — Integrar REST/WSS/FCM con contratos publicados.** Etiquetas: `type:integration`, `area:mobile`. Criterios: Gateway por ambiente, JWT conforme al contrato, manejo de desconexión WSS y push sanitizado; no conectarse directo a microservicios.
- **APP-5.2 — Probar flujos completos y protección de datos.** Etiquetas: `type:test`, `area:mobile`, `security`. Criterios: Padre, Guardia y Cuidador Fijo; QR vencido/reutilizado, entrega parcial, permisos denegados, offline y ausencia de persistencia/capturas.
- **APP-5.3 — Configurar analyze, tests y build Android.** Etiquetas: `type:infra`, `type:test`, `area:mobile`. Criterios: `flutter analyze`, pruebas y build reproducible; firma/publicación protegida por ambiente y secretos de release.
- **APP-5.4 — Verificar dispositivos, cámara y ciclo de app.** Etiquetas: `type:test`, `area:mobile`. Criterios: permisos, suspensión/reanudación, cámara, capturas bloqueadas y limpieza de datos en dispositivos objetivo.

## Definición de terminado móvil

- La app muestra acciones según rol y respuestas backend; la autorización real siempre se valida en el servidor.
- Para Guardia, el QR no se consume ni se presenta como retiro exitoso hasta confirmación del backend; manejar QR inválido, expirado, reutilizado, offline y fallo recuperable.
- Datos/fotos infantiles solo en memoria y para el flujo autorizado; no guardar en galería, caché persistente, logs ni respaldos del cliente.
- Los clientes consumen únicamente contratos publicados detrás del Gateway. Mocks tempranos no equivalen a integración.
- Los issues móviles se enlazan con dependencias backend y con el [plan compartido de Projects e integración](https://github.com/SW-SEGURO-APP-PRETIRO/retiro-backend-api/blob/main/docs/project-coordination.md).
