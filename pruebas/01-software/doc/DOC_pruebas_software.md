# Documentación de Pruebas de Software — TRAVELINK 🧪

**Módulo:** `pruebas/01-software/`  
**Alcance:** Pruebas Unitarias, Pruebas de Integración y Pruebas de Carga/Rendimiento  
**Frameworks:** JUnit 5, Mockito, Spring Boot Test, Testcontainers, Apache JMeter 5.6.3, JaCoCo 0.8.12  

---

## 1. Pruebas Unitarias de Lógica de Negocio y Controladores

### 1.1 Nombre y Objetivo
- **Nombre:** Pruebas Unitarias de Servicios y Controladores REST.
- **Objetivo:** Validar de forma aislada las reglas de negocio críticas (autenticación y tokens, cálculo de comisiones de agencias, reglas de negocio de cancelación de reservas, creación de reservas y ponderación de calificaciones) sin depender de infraestructura externa ni de red.

### 1.2 Herramienta y Versión
- **JUnit:** 5.10.3 (Jupiter API / Engine)
- **Mockito:** 5.11.0 (Mockito Core y Mockito JUnit Jupiter)
- **Spring Boot Starter Test:** 3.3.4
- **Java:** OpenJDK 21 (Eclipse Temurin)

### 1.3 Requisitos Previos
- Java 21 configurado en `JAVA_HOME` o en el PATH.
- Maven Wrapper (`mvnw` / `mvnw.cmd`) con permisos de ejecución.
- No se requiere base de datos levantada (los repositorios y llamadas externas se emulan con `@Mock` y `@InjectMocks`).

### 1.4 Comandos Exactos
```bash
# Ejecutar todas las pruebas unitarias
./mvnw clean test

# En Windows PowerShell / CMD:
.\mvnw.cmd clean test

# Ejecutar una clase de prueba específica (ej. ReservaServicioTest):
.\mvnw.cmd test -Dtest=ReservaServicioTest
```

### 1.5 Resultado Esperado
- **Última corrida ejecutada:**
  - `Tests run: 55, Failures: 0, Errors: 0, Skipped: 0` (55 pruebas unitarias automatizadas con JUnit 5 y Mockito).
  - Cobertura incrementada con JaCoCo (`formatDesglose` en 100% verde, servicios `TourServicio`, `UsuarioServicio`, `ReservaServicio` y modelos cubiertos).
  - Tiempo de ejecución promedio: ~12 segundos.
  - Estado: **BUILD SUCCESS**.

### 1.6 Archivos Relacionados
- Clases de prueba en `Springboot/test/com/travelink/`:
  - `controlador/AuthApiControllerTest.java`: Validación de login, registro, manejo de sesiones y respuestas HTTP.
  - `servicio/ReservaServicioTest.java`: Creación de reservas, consulta, cancelación y cálculo de cupos.
  - `servicio/ReservaCancelacionTest.java`: Política de cancelación según plazos límite.
  - `servicio/ComisionServicioTest.java`: Cálculo exacto de comisiones para agencias turísticas.
  - `servicio/CalificacionServicioTest.java`: Ponderación y almacenamiento de valoraciones.
  - `servicio/TourServicioTest.java`: Búsqueda, catálogo y fechas disponibles de tours.
  - `servicio/UsuarioServicioTest.java`: Búsqueda, hashing BCrypt y registro de turistas.
  - `persistencia/ReservaPersistenciaTest.java`: Cobertura exhaustiva de desgloses y tarifas (`formatDesglose`).
  - `entidades/EntidadesModelTest.java`: Integridad de entidades y modelos del dominio.

---

## 2. Pruebas de Integración y Persistencia (Testcontainers)

### 2.1 Nombre y Objetivo
- **Nombre:** Pruebas de Integración de Persistencia JPA / Hibernate.
- **Objetivo:** Verificar la correcta interacción entre la capa de persistencia Spring Data JPA, Hibernate ORM y un motor de base de datos MySQL real efímero gestionado por Testcontainers.

### 2.2 Herramienta y Versión
- **Testcontainers MySQL:** 1.19.8
- **Spring Data JPA / Hibernate:** 6.5.3.Final
- **Motor BD:** MySQL 8.0.36

### 2.3 Requisitos Previos
- Docker Desktop encendido y accesible a través del socket de Docker (`npipe:////./pipe/docker_engine` en Windows o `/var/run/docker.sock` en Linux).
- Memoria asignada al motor Docker: mínimo 2 GB de RAM.

### 2.4 Comandos Exactos
```bash
# Ejecutar prueba de integración con Testcontainers
./mvnw test -Dtest=ReservaPersistenciaIntegracionTest

# En Windows:
.\mvnw.cmd test -Dtest=ReservaPersistenciaIntegracionTest
```

### 2.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Testcontainers descarga o reutiliza la imagen `mysql:8.0.36`.
  - Levanta contenedor efímero, ejecuta `travelink_schema.sql` y `datos_minimos.sql`.
  - Ejecuta aserciones de inserción, consulta y relación entre `Usuario`, `Tour` y `Reserva`.
  - Concluye con `Tests run: 1, Failures: 0, Errors: 0, Skipped: 0` y destruye el contenedor automáticamente.

### 2.6 Archivos Relacionados
- `Springboot/test/com/travelink/integracion/ReservaPersistenciaIntegracionTest.java`
- `pruebas/01-software/entorno/reset-db.ps1` / `reset-db.sh`
- `pruebas/01-software/entorno/seed.ps1` / `seed.sh`

---

## 3. Cobertura de Código (JaCoCo)

### 3.1 Nombre y Objetivo
- **Nombre:** Análisis de Cobertura de Código con JaCoCo.
- **Objetivo:** Medir el porcentaje de líneas, ramas y métodos evaluados por la suite de pruebas automatizadas para garantizar la calidad del software.

### 3.2 Herramienta y Versión
- **JaCoCo Maven Plugin:** 0.8.12

### 3.3 Requisitos Previos
- Código fuente y pruebas compilables.

### 3.4 Comandos Exactos para Regenerar la Cobertura
```bash
# Ejecutar ciclo completo y compilar reporte JaCoCo
./mvnw clean verify

# En Windows:
.\mvnw.cmd clean verify
```
- **Ruta del reporte generado:**  
  `target/site/jacoco/index.html` (abrir en cualquier navegador web).

### 3.5 Resultado Esperado
- Generación exitosa de archivos `jacoco.exec`, `jacoco.xml`, `jacoco.csv` y el portal HTML navegable en `target/site/jacoco/index.html` con cobertura auditada en controladores, servicios y utilitarios.

---

## 4. Pruebas de Carga y Rendimiento (Apache JMeter)

### 4.1 Nombre y Objetivo
- **Nombre:** Prueba de Rendimiento de Capacidad de Concurrencia (Tiers 100, 300, 500 usuarios).
- **Objetivo:** Evaluar el comportamiento del servidor web Tomcat y la base de datos bajo estrés progresivo, midiendo tiempos de respuesta (promedio, p95, p99) y tasa de error HTTP.

### 4.2 Herramienta y Versión
- **Apache JMeter:** 5.6.3
- **Scripting:** PowerShell 5.1 / Bash

### 4.3 Requisitos Previos
- Aplicación TRAVELINK en ejecución en `http://127.0.0.1:8080`.
- Base de datos MySQL con datos sembrados (`seed_pruebas.sql`).
- JMeter instalado en el sistema (comando `jmeter` disponible en PATH) o ruta especificada en variable `$env:JMETER_HOME`.

### 4.4 Comandos Exactos
```powershell
# Ejecutar prueba de carga con script automatizado (Windows)
cd pruebas/01-software/rendimiento
.\jmeter-load.ps1 -TargetHost "127.0.0.1" -Port 8080 -Tier "100"

# Ejecutar manualmente con CLI de JMeter en modo no-GUI (headless):
jmeter -n -t travelink.jmx -Jhost=127.0.0.1 -Jport=8080 -Jusers=100 -Jrampup=10 -Jduration=60 -l target/results.jtl -e -o target/jmeter-report
```
En Linux / macOS:
```bash
cd pruebas/01-software/rendimiento
./jmeter-load.sh 127.0.0.1 8080 100
```

### 4.5 Resultado Esperado
- **Resultados de la última corrida real auditada:**
  - **Tier 100 usuarios concurrentes:** 800 peticiones | Tasa de error: **0.00%** | Latencia promedio: **178.36 ms** | p95: **834 ms** | p99: **1122 ms**.
  - **Tier 300 usuarios concurrentes:** 2,400 peticiones | Tasa de error: **0.00%** | Latencia promedio: **40.96 ms** | p95: **151 ms** | p99: **239 ms**.
  - **Tier 500 usuarios concurrentes:** 4,000 peticiones | Tasa de error: **0.00%** | Latencia promedio: **42.00 ms** | p95: **145 ms** | p99: **332 ms**.

### 4.6 Archivos Relacionados
- `pruebas/01-software/rendimiento/travelink.jmx`: Plan de pruebas JMeter parametrizado.
- `pruebas/01-software/rendimiento/jmeter-load.ps1`: Automatizador para Windows.
- `pruebas/01-software/rendimiento/jmeter-load.sh`: Automatizador para Linux/macOS.
