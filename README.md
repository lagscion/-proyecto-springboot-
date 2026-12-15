# LogiTrack S.A. — Sistema de Gestión y Auditoría de Inventarios

Sistema backend y cliente web ligero desarrollado en **Java 17 + Spring Boot 3** para la gestión integral de bodegas, productos, movimientos de inventario (`ENTRADA`, `SALIDA`, `TRANSFERENCIA`), reportes ejecutivos y trazabilidad completa mediante auditoría automática con JPA EntityListeners y seguridad basada en **JWT (JSON Web Tokens)**.

---

## Tabla de Contenidos

1. [Características Principales](#caracter%C3%ADsticas-principales)
2. [Arquitectura y Tecnologías](#arquitectura-y-tecnolog%C3%ADas)
3. [Estructura del Proyecto](#estructura-del-proyecto)
4. [Requisitos Previos](#requisitos-previos)
5. [Instalación y Ejecución](#instalaci%C3%B3n-y-ejecuci%C3%B3n)
6. [Documentación de Endpoints (REST API)](#documentaci%C3%B3n-de-endpoints-rest-api)
7. [Interfaz Web Integrada](#interfaz-web-integrada)
8. [Evidencias y Capturas de Pantalla](#evidencias-y-capturas-de-pantalla)

---

## Características Principales

* **Autenticación y Autorización Stateless:** Registro e inicio de sesión con contraseñas cifradas mediante `BCrypt`, emisión de tokens **JWT** y control de acceso por roles (`ROLE_ADMIN` y `ROLE_EMPLEADO`), validando además el estado activo (`activo = true`) del usuario.
* **Gestión de Bodegas y Productos (CRUD):** Administración de almacenes y catálogo de productos con validaciones Bean Validation (`@Valid`) y consulta especializada de **stock bajo** (`stock < 10`).
* **Movimientos de Inventario Transaccionales:** Soporte para `ENTRADA`, `SALIDA` y `TRANSFERENCIA` con detalles de múltiples productos, actualización automática de existencias y control de stock insuficiente.
* **Auditoría Automática en Tiempo Real:** Registro transparente de operaciones `INSERT`, `UPDATE` y `DELETE` sobre entidades críticas (`Producto`, `Bodega`, `Movimiento`), almacenando entidad afectada, valores anteriores/nuevos, fecha/hora y el usuario autenticado responsable.
* **Consultas y Reportes Gerenciales:** Filtros por rango de fechas (`BETWEEN`), usuario responsable y tipo de operación, junto con el resumen consolidado de stock global, balance neto por bodega y productos más movidos.
* **Manejo Global de Excepciones:** Respuestas de error estandarizadas (`ErrorResponse`) para estados `400`, `401`, `403`, `404` y `500`.

---

## Arquitectura y Tecnologías

* **Lenguaje:** Java 17
* **Framework Backend:** Spring Boot 3 (Spring Web, Spring Data JPA, Spring Security, Spring Validation)
* **Base de Datos:** MySQL 8 (`logitrack_db`)
* **Seguridad:** JWT (`jjwt`) + BCryptPasswordEncoder
* **Documentación API:** Springdoc OpenAPI / Swagger UI
* **Frontend:** HTML5, CSS3 y JavaScript Vanilla (`src/main/resources/static/index.html`)

---

## Estructura del Proyecto

```text
proyecto-k4/
├── src/
│   └── main/
│       ├── java/com/k4/proyecto_k4/
│       │   ├── config/          # Configuración de seguridad, CORS y OpenAPI
│       │   ├── controller/      # Controladores REST (Auth, Bodegas, Productos, Movimientos, Auditorías, Reportes)
│       │   ├── dto/             # Objetos de transferencia de datos (Request / Response)
│       │   ├── exception/       # GlobalExceptionHandler y excepciones personalizadas
│       │   ├── model/           # Entidades JPA, Enums y EntidadAuditoriaListener
│       │   ├── repository/      # Repositorios Spring Data JPA y consultas JPQL
│       │   ├── security/        # JwtService, JwtAuthenticationFilter y CustomUserDetailsService
│       │   └── service/         # Lógica de negocio y transacciones
│       └── resources/
│           ├── static/
│           │   └── index.html   # Interfaz web operativa
│           └── application.properties
├── database/
│   ├── schema.sql               # Estructura DDL de logitrack_db
│   └── data.sql                 # Datos iniciales de prueba
├── DOCUMENTO_TECNICO.md         # Arquitectura, diagrama de clases, JWT y matriz de pruebas
└── README.md
```

---

## Requisitos Previos

* **JDK 17** o superior.
* **Maven 3.9+** (o Maven Wrapper incluido `./mvnw` / `mvnw.cmd`).
* **MySQL Server 8.0+** ejecutándose localmente en el puerto `3306`.

---

## Instalación y Ejecución

### 1. Clonar el repositorio

```bash
git clone https://github.com/<tu-usuario>/logitrack-sa.git
cd logitrack-sa
```

### 2. Preparar la base de datos MySQL

Ejecuta los scripts SQL en tu instancia local de MySQL:

```bash
mysql -u root -p < database/schema.sql
mysql -u root -p logitrack_db < database/data.sql
```

### 3. Configurar `application.properties`

Verifica las credenciales de conexión y la clave secreta JWT en `src/main/resources/application.properties`:

```properties
spring.application.name=proyecto-k4

spring.datasource.url=jdbc:mysql://localhost:3306/logitrack_db?useSSL=false&serverTimezone=America/Bogota&allowPublicKeyRetrieval=true
spring.datasource.username=root
spring.datasource.password=TU_PASSWORD_MYSQL

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=true

jwt.secret=ClaveSecretaSuperSeguraParaLogiTrackSA2026ConAlMenos256BitsDeLongitud
jwt.expiration=86400000
```

### 4. Compilar y ejecutar la aplicación

```bash
./mvnw spring-boot:run
```

*(En Windows PowerShell / CMD usa `mvnw.cmd spring-boot:run` o ejecuta `ProyectoK4Application` desde IntelliJ IDEA).*

---

## Documentación de Endpoints (REST API)

Una vez iniciada la aplicación, la documentación interactiva está disponible en:

* **Swagger UI:** `http://localhost:8080/swagger-ui/index.html`
* **OpenAPI JSON:** `http://localhost:8080/v3/api-docs`

### Resumen de Rutas Principales

| Módulo | Método | Endpoint | Acceso | Descripción |
| :--- | :---: | :--- | :---: | :--- |
| **Auth** | `POST` | `/auth/register` | Público | Registra un usuario (`ADMIN` o `EMPLEADO`) y devuelve token JWT. |
| **Auth** | `POST` | `/auth/login` | Público | Autentica credenciales y devuelve token JWT + datos de sesión. |
| **Bodegas** | `GET` | `/bodegas` | Autenticado | Lista todas las bodegas registradas. |
| **Bodegas** | `POST` / `PUT` / `DELETE` | `/bodegas` / `/bodegas/{id}` | `ADMIN` | Crea, actualiza o elimina una bodega. |
| **Productos** | `GET` | `/productos` | Autenticado | Lista todos los productos del catálogo. |
| **Productos** | `GET` | `/productos/stock-bajo` | Autenticado | Lista productos con existencias menores a 10 unidades (`stock < 10`). |
| **Productos** | `POST` / `PUT` / `DELETE` | `/productos` / `/productos/{id}` | `ADMIN` | Crea, actualiza o elimina un producto. |
| **Movimientos** | `GET` | `/movimientos` | Autenticado | Lista el historial de movimientos de inventario. |
| **Movimientos** | `GET` | `/movimientos/filtrar` | Autenticado | Filtra movimientos por rango de fechas (`inicio`, `fin`). |
| **Movimientos** | `POST` | `/movimientos` | Autenticado | Registra una `ENTRADA`, `SALIDA` o `TRANSFERENCIA` y actualiza stock. |
| **Auditorías** | `GET` | `/auditorias` | `ADMIN` | Consulta historial de auditoría con filtros opcionales (`usuario`, `operacion`). |
| **Reportes** | `GET` | `/reportes/resumen` | `ADMIN` | Obtiene stock global, balance neto por bodega y productos más movidos. |

### Ejemplo de Uso con `curl`

**1. Iniciar sesión y obtener token:**

```bash
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@logitrack.com",
    "password": "Password123!"
  }'
```

**2. Consultar productos con stock bajo usando el Bearer Token:**

```bash
curl -X GET http://localhost:8080/productos/stock-bajo \
  -H "Authorization: Bearer <TU_TOKEN_JWT>"
```

---

## Interfaz Web Integrada

El proyecto incluye una interfaz web de página única servida estáticamente desde Spring Boot:

* **URL de acceso:** `http://localhost:8080/`

Desde esta interfaz es posible iniciar sesión o registrar usuarios, gestionar bodegas y productos, alertar productos con stock bajo, registrar movimientos con múltiples ítems, consultar el resumen gerencial de reportes y filtrar registros de auditoría en tiempo real.

---

## Evidencias y Capturas de Pantalla

> *Nota: Reemplaza las rutas de imagen en esta sección con tus capturas guardadas en una carpeta `docs/evidencias/` dentro del repositorio.*

* **Interfaz Web — Dashboard e Inventario:** `![Dashboard LogiTrack](docs/evidencias/01-dashboard.png)`
* **Swagger UI — Endpoints Autenticados:** `![Swagger UI](docs/evidencias/02-swagger-endpoints.png)`
* **Reportes Gerenciales (`GET /reportes/resumen`):** `![Reportes Resumen](docs/evidencias/03-reportes-resumen.png)`
* **Auditoría Automática (`GET /auditorias`):** `![Auditoría JPA](docs/evidencias/04-auditorias.png)`
* **Persistencia en MySQL (`logitrack_db`):** `![Base de Datos MySQL](docs/evidencias/05-mysql-tablas.png)`
