# Documento Técnico y Arquitectónico — LogiTrack S.A.

**Proyecto:** Sistema de Gestión y Auditoría de Inventarios (LogiTrack S.A.)\
**Stack Tecnológico:** Java 17, Spring Boot 3, Spring Security (JWT), Spring Data JPA / Hibernate, MySQL 8, OpenAPI 3.

---

## 1. Arquitectura General del Sistema

LogiTrack S.A. implementa una **arquitectura en capas (N-Tier)** combinada con seguridad *stateless* basada en **JWT** y un mecanismo transversal de **auditoría orientada a eventos JPA (`@EntityListeners`)**:

```mermaid
flowchart LR
    Client["Cliente Web (index.html) / Swagger UI"]
    Filter["JwtAuthenticationFilter"]
    Sec["Spring Security (RBAC: ADMIN / EMPLEADO)"]
    Ctrl["Controladores REST (@RestController)"]
    Svc["Capa de Servicios (@Service / @Transactional)"]
    Repo["Repositorios JPA (Spring Data)"]
    Listener["EntidadAuditoriaListener (@PostPersist / @PostUpdate / @PostRemove)"]
    DB[("MySQL 8: logitrack_db")]

    Client -->|"HTTP + Bearer JWT"| Filter
    Filter --> Sec
    Sec --> Ctrl
    Ctrl --> Svc
    Svc --> Repo
    Repo --> DB
    Repo -.->|"Eventos Ciclo de Vida"| Listener
    Listener -.->|"Transacción Independiente (REQUIRES_NEW)"| DB
```

### Responsabilidad de cada capa

1. **Capa de Seguridad (`security` / `config`):** Intercepta cada petición HTTP mediante `JwtAuthenticationFilter`, valida firma y expiración del token, verifica que el usuario exista y esté activo (`activo = true`) en `CustomUserDetailsService` y aplica reglas de autorización por rol en `SecurityConfig`.
2. **Capa de Presentación (`controller` / `dto`):** Expone los endpoints RESTful, valida contratos de entrada con `jakarta.validation` (`@NotBlank`, `@Positive`, `@NotEmpty`) y desacopla las entidades JPA mediante DTOs (`Request`/`Response`).
3. **Capa de Negocio (`service`):** Orquesta reglas transaccionales (`@Transactional`), cálculo de actualización de existencias para `ENTRADA`, `SALIDA` y `TRANSFERENCIA`, validaciones de stock disponible y generación de métricas consolidadas en `ReporteService`.
4. **Capa de Persistencia y Auditoría (`repository` / `model`):** Gestiona el acceso a datos en MySQL mediante JPQL tipado y captura automáticamente cambios de estado en `Producto`, `Bodega` y `Movimiento` mediante `EntidadAuditoriaListener`, registrando el usuario responsable extraído del `SecurityContextHolder`.
5. **Manejo Centralizado de Errores (`exception`):** `GlobalExceptionHandler` (`@RestControllerAdvice`) intercepta excepciones de validación, credenciales inválidas (`AuthenticationException`), acceso denegado (`AccessDeniedException`), recursos no encontrados y reglas de negocio, devolviendo un JSON uniforme (`ErrorResponse`).

---

## 2. Diagrama de Clases del Modelo de Dominio

```mermaid
classDiagram
    class Usuario {
        -Long id
        -String nombre
        -String email
        -String passwordHash
        -Rol rol
        -Boolean activo
        -LocalDateTime creadoEn
    }

    class Rol {
        <<enumeration>>
        ADMIN
        EMPLEADO
    }

    class Bodega {
        -Long id
        -String nombre
        -String ubicacion
        -Integer capacidad
        -String encargado
    }

    class Producto {
        -Long id
        -String nombre
        -String categoria
        -Integer stock
        -BigDecimal precio
    }

    class Movimiento {
        -Long id
        -LocalDateTime fecha
        -TipoMovimiento tipo
        -String observacion
    }

    class TipoMovimiento {
        <<enumeration>>
        ENTRADA
        SALIDA
        TRANSFERENCIA
    }

    class MovimientoDetalle {
        -Long id
        -Integer cantidad
    }

    class Auditoria {
        -Long id
        -String entidad
        -Long entidadId
        -TipoOperacion operacion
        -LocalDateTime fechaHora
        -String usuarioEmail
        -String valoresAnteriores
        -String valoresNuevos
    }

    class TipoOperacion {
        <<enumeration>>
        INSERT
        UPDATE
        DELETE
    }

    Usuario --> Rol : tiene
    Usuario "1" --> "0..*" Movimiento : registra
    Bodega "1" --> "0..*" Movimiento : bodegaOrigen
    Bodega "1" --> "0..*" Movimiento : bodegaDestino
    Movimiento --> TipoMovimiento : es de tipo
    Movimiento "1" *-- "1..*" MovimientoDetalle : contiene
    Producto "1" --> "0..*" MovimientoDetalle : referenciado en
    Auditoria --> TipoOperacion : registra
```

### Decisiones de Diseño Relevantes

* **Modelo de Inventario Global y Balance por Bodega:** La tabla `productos` mantiene el `stock` consolidado de la compañía para operaciones ágiles y alertas de reposición (`stock < 10`), mientras que `ReporteService` calcula el **balance neto por bodega** agregando entradas, salidas y transferencias registradas en `movimientos` y `movimiento_detalles`.
* **Auditoría Desacoplada en Transacción Independiente:** Para garantizar que la auditoría persista sin provocar recursividad en el `EntityManager` actual, `AuditoriaService` ejecuta el guardado en una transacción independiente (`Propagation.REQUIRES_NEW`), capturando el correo electrónico del usuario autenticado desde `SecurityContextHolder`.

---

## 3. Flujo de Autenticación y Ejemplo Real de Token JWT

### Flujo de Seguridad

1. El cliente envía credenciales a `POST /auth/login`.
2. `AuthenticationManager` verifica el hash `BCrypt` y el estado activo del usuario mediante `CustomUserDetailsService`.
3. `JwtService` firma un token **HS256** que incluye el `sub` (correo electrónico), el claim `rol` (`ADMIN` o `EMPLEADO`), fecha de emisión (`iat`) y expiración (`exp`).
4. En cada petición posterior, el cliente envía la cabecera `Authorization: Bearer <token>`.

### Ejemplo Real de Petición y Token JWT

**Petición HTTP:**

```http
GET /reportes/resumen HTTP/1.1
Host: localhost:8080
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJyb2wiOiJBRE1JTiIsInN1YiI6ImFkbWluQGxvZ2l0cmFjay5jb20iLCJpYXQiOjE3NDIwNjQwMDAsImV4cCI6MTc0MjE1MDQwMH0.8kX9vP2mQ7nL4wR1tY6zB3cF5hJ8sD0gA9eK2uM4pW8
Accept: application/json
```

**Payload Decodificado (Claims):**

```json
{
  "rol": "ADMIN",
  "sub": "admin@logitrack.com",
  "iat": 1742064000,
  "exp": 1742150400
}
```

---

## 4. Matriz de Pruebas Funcionales y Seguridad (Evidencias)

| ID | Caso de Prueba | Endpoint y Método | Rol / Token | Código Esperado | Estado | Evidencia / Observación |
| :---: | :--- | :--- | :---: | :---: | :---: | :--- |
| **CP-01** | Registro de usuario administrador | `POST /auth/register` | Público | `201 Created` | Aprobado | Devuelve token JWT y datos del usuario creado. |
| **CP-02** | Inicio de sesión con credenciales válidas | `POST /auth/login` | Público | `200 OK` | Aprobado | Retorna JWT válido con claim `rol`. |
| **CP-03** | Inicio de sesión con clave incorrecta | `POST /auth/login` | Público | `401 Unauthorized` | Aprobado | Interceptado por `AuthenticationException` en `GlobalExceptionHandler`. |
| **CP-04** | Acceso sin token a ruta protegida | `GET /productos` | Sin token | `401 Unauthorized` | Aprobado | Rechazado por `JwtAuthenticationEntryPoint`. |
| **CP-05** | Control de acceso por rol (`EMPLEADO` en ruta `ADMIN`) | `POST /bodegas` | `EMPLEADO` | `403 Forbidden` | Aprobado | Bloqueado por `SecurityConfig` (`hasRole("ADMIN")`). |
| **CP-06** | Creación y consulta de bodegas | `POST /bodegas` / `GET /bodegas` | `ADMIN` | `201` / `200` | Aprobado | Persiste en MySQL y genera auditoría `INSERT`. |
| **CP-07** | Creación de producto con validación de campos | `POST /productos` | `ADMIN` | `400 Bad Request` | Aprobado | Validación de stock negativo o nombre vacío retorna detalle de campos. |
| **CP-08** | Consulta de productos con stock bajo (`< 10`) | `GET /productos/stock-bajo` | `EMPLEADO` | `200 OK` | Aprobado | Filtra correctamente productos por debajo del umbral. |
| **CP-09** | Movimiento `ENTRADA` y actualización de stock | `POST /movimientos` | `EMPLEADO` | `201 Created` | Aprobado | Incrementa `productos.stock` y registra detalle en `movimiento_detalles`. |
| **CP-10** | Movimiento `SALIDA` con stock insuficiente | `POST /movimientos` | `EMPLEADO` | `400 Bad Request` | Aprobado | Lanza excepción de negocio y revierte la transacción (`@Transactional`). |
| **CP-11** | Movimiento `TRANSFERENCIA` entre bodegas | `POST /movimientos` | `ADMIN` | `201 Created` | Aprobado | Conserva stock global y actualiza balances por bodega. |
| **CP-12** | Consulta de recurso inexistente | `GET /productos/99999` | `ADMIN` | `404 Not Found` | Aprobado | Devuelve `ErrorResponse` estándar con estado `404`. |
| **CP-13** | Filtro de movimientos por rango de fechas | `GET /movimientos/filtrar` | `ADMIN` | `200 OK` | Aprobado | Consulta `BETWEEN` devuelve movimientos del periodo. |
| **CP-14** | Auditoría automática y filtro por usuario/operación | `GET /auditorias` | `ADMIN` | `200 OK` | Aprobado | Muestra registros `INSERT`/`UPDATE`/`DELETE` con `usuarioEmail`. |
| **CP-15** | Resumen ejecutivo de reportes | `GET /reportes/resumen` | `ADMIN` | `200 OK` | Aprobado | Devuelve stock global, balance neto por bodega y top productos movidos. |
