# DAZMA

Marketplace web para el Oriente Antioqueño, enfocado en productos usados de valor (celulares, computadores, consolas, bicicletas, cámaras, instrumentos). Además de la compra directa, permite el trueque con diferencia en dinero, tiene un flujo de oferta, propuesta, aceptación y chat para confirmación de entrega.


**Documentación de arquitectura:** [Osval28/Drivers-Arquitect-nicos](https://github.com/Osval28/Drivers-Arquitect-nicos)

## Lo que hay en este repositorio

Una API REST en Java con Spring Boot organizada como **monolito modular con arquitectura hexagonal**. Cada módulo de negocio tiene sus capas de dominio, casos de uso e infraestructura, y se comunica con los demás mediante eventos.

Esto permite que si luego el negocio quiere cambiar el proveedor de algún servicio externo lo único que habría que hacer es escribir un nuevo adaptador.
| Módulo | Estado | Qué hace |
|---|---|---|
| `security` | Implementado | Inicio de sesión con Firebase Authentication, sesión en cookie HttpOnly y protección CSRF |
| `users` | Implementado | Registro de perfil, verificación de correo y municipio de residencia |
| `publications` | Implementado | Publicar y listar productos por municipio; carga de fotos directa al almacenamiento con verificación previa |
| `chats` | Implementado | Chat en tiempo real entre comprador y vendedor, con ofertas dentro de la conversación |
| `notifications` | Implementado | Envío de correos transaccionales a partir de eventos del sistema |
| `shared` | Implementado | Municipios (códigos DIVIPOLA), errores comunes, observabilidad |
| `negotiations`, `payments` | Diseñado, no implementado | Estructura creada; su diseño está en la documentación de arquitectura |

También incluye el frontend en Next.js y un servicio de worker de Cloudflare que valida el tipo y tamaño de cada foto antes de aceptarla.

## Decisiones técnicas destacadas

- **Límites entre módulos verificados con pruebas.** Se usó Spring Modulith para verificar que un módulo no acceda a las clases internas de otro, y ArchUnit para que se respete la dirección de dependencias en la clean architecture con domain, services e infrastructure que se propuso.
- **Eventos con patrón Outbox.** Los eventos entre módulos se guardan en la misma transacción que el cambio de negocio, para evitar huérfanos.
- **Resiliencia ante proveedores externos.** El envío de correos usa Resilience4j para reintentar solo los fallos transitorios del proveedor.
- **Fotos fuera del servidor.** El navegador sube las imágenes directamente a Cloudflare R2 con una URL firmada; el backend solo autoriza y consulta el estado.
- **Migraciones versionadas** con Flyway y **caché** de publicaciones en Redis.
- **Observabilidad** con OpenTelemetry (trazas, métricas y logs) enviados a Grafana.
- **API documentada** en OpenAPI: [`docs/openapi/`](docs/openapi/).

## Calidad y CI/CD

El pipeline de GitHub Actions compila, ejecuta las pruebas (unitarias y de integración con Testcontainers en PostgreSQL), mide cobertura con JaCoCo, pasa el análisis de SonarCloud con quality gate y escanea dependencias e imagen para vulnerabilidades de seguridad con Trivy. Cuando entra un nuevo cambio a `main`, se construye la imagen de Docker, la publica en GitHub Container Registry y despliega en Render.

Utilizamos GitHub Flow como estrategia de ramificación porque nos permitía meter nuevas features en ramas que no eran producción directamente, y con todo el workflow probar todas las funciones.
## Tecnologías

**Backend:** Java 25, Spring Boot 4, Spring Modulith, Spring Security, Spring Data JPA, PostgreSQL 17, Flyway, Redis, Resilience4j
**Integraciones:** Firebase Authentication, Ably (chat), Cloudflare R2 (fotos), Resend (correo), AWS Secrets Manager y Parameter Store
**Calidad y operación:** JUnit, Testcontainers, ArchUnit, JaCoCo, SonarCloud, Trivy, Docker, GitHub Actions, OpenTelemetry, Grafana
**Frontend:** Next.js, React, TypeScript, Vitest

## Documentación de arquitectura

El repositorio [Drivers-Arquitect-nicos](https://github.com/Osval28/Drivers-Arquitect-nicos) contiene el diseño completo, del que este código es la línea base:

- [Documento de arquitectura](https://github.com/Osval28/Drivers-Arquitect-nicos/blob/main/DocumentoArquitectura.md): propósito, restricciones, atributos de calidad, matriz de tiempos de respuesta y tácticas.
- [Drivers arquitectónicos](https://github.com/Osval28/Drivers-Arquitect-nicos/blob/main/DriversArquitectonicos.md): 47 requisitos funcionales, priorización de atributos de calidad y escenarios de calidad.
- 36 ADRs (Architecture Decision Records), entre ellos el estilo arquitectónico, el proveedor de identidad, la estrategia de pagos y el modelo fiduciario: [`docs/`](https://github.com/Osval28/Drivers-Arquitect-nicos/tree/main/docs).
- Modelo C4, diagramas de componentes, paquetes y secuencia.
- Pruebas de concepto de cada servicio externo evaluado (Firebase, Ably, Cloudflare R2 y WAF, Resend, Redis, Render, Vercel, Grafana Cloud, entre otros): [`PruebasDeConcepto/`](https://github.com/Osval28/Drivers-Arquitect-nicos/tree/main/PruebasDeConcepto).

## Equipo

Proyecto en equipo de tres estudiantes: [Osval Arrieta](https://github.com/Osval28), [Jerónimo Vallejo](https://github.com/Jeronimo521) y [Samuel Garzón](https://github.com/samu13grz).
