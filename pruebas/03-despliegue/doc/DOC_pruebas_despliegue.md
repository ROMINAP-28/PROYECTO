# Documentación de Pruebas de Despliegue — TRAVELINK 🚀

**Módulo:** `pruebas/03-despliegue/`  
**Alcance:** Verificación de empaquetado Maven, validación de orquestación Docker Compose de producción, auditoría de certificados y cabeceras TLS/Nginx y comprobación de rollback seguro.  

---

## 1. Verificación de Compilación y Empaquetado Limpio (Maven Build)

### 1.1 Nombre y Objetivo
- **Nombre:** Verificación del Ciclo de Empaquetado `package`.
- **Objetivo:** Certificar que el código fuente compila limpiamente sin dependencias rotas y genera el archivo ejecutable `target/travelink-1.0.0.jar` listo para su inclusión en la imagen Docker.

### 1.2 Herramienta y Versión
- **Apache Maven:** 3.9.x (vía Maven Wrapper 3.3.1)
- **Java:** OpenJDK 21

### 1.3 Requisitos Previos
- Variables de entorno o `.env` cargado.
- `JAVA_HOME` configurado a Java 21.

### 1.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/03-despliegue/scripts
.\verificar-build.ps1

# Ejecución directa:
.\mvnw.cmd clean package -DskipTests
```
En Linux / macOS:
```bash
cd pruebas/03-despliegue/scripts
./verificar-build.sh
```

### 1.5 Resultado Esperado
- Salida terminal: `[INFO] BUILD SUCCESS`.
- Generación de artefacto JAR en `target/travelink-1.0.0.jar` con tamaño de ~91.2 MB conteniendo todas las dependencias embebidas (Spring Boot fat jar) y recursos estáticos (`html`, `css`, `js`).

### 1.6 Archivos Relacionados
- `pruebas/03-despliegue/scripts/verificar-build.ps1`
- `pruebas/03-despliegue/scripts/verificar-build.sh`

---

## 2. Validación de Orquestación Docker Compose de Producción

### 2.1 Nombre y Objetivo
- **Nombre:** Verificación de Sintaxis y Redes de `docker-compose.prod.yml`.
- **Objetivo:** Validar que el archivo de composición de producción cumpla con el estándar de Docker Compose v2, no tenga errores de indentación YAML, defina variables de entorno con fallbacks seguros y configure healthchecks para cada contenedor (`travelink-app-prod`, `travelink-db-prod`, `travelink-nginx-prod`).

### 2.2 Herramienta y Versión
- **Docker Compose:** v2.24+ / Docker Engine 26.x

### 2.3 Requisitos Previos
- Docker Desktop en ejecución.

### 2.4 Comandos Exactos
```powershell
# Validar sintaxis y resolución de variables sin levantar contenedores:
docker compose -f despliegue/docker/docker-compose.prod.yml config

# Levantar entorno productivo local:
docker compose -f despliegue/docker/docker-compose.prod.yml up -d

# Inspeccionar estado de salud de los servicios:
docker compose -f despliegue/docker/docker-compose.prod.yml ps
```

### 2.5 Resultado Esperado
- El comando `docker compose config` retorna código de salida `0` sin advertencias de sintaxis.
- Todos los servicios inician con estado `(healthy)`:
  - `travelink-db-prod`: puerto 3307->3306 (healthy).
  - `travelink-app-prod`: red interna puerto 8080 (healthy).
  - `travelink-nginx-prod`: puertos 80, 443 (healthy).

### 2.6 Archivos Relacionados
- `despliegue/docker/docker-compose.prod.yml`
- `despliegue/servidor/nginx/travelink.conf`

---

## 3. Verificación de Salud del Servicio y Cabeceras TLS

### 3.1 Nombre y Objetivo
- **Nombre:** Verificación de Healthcheck HTTP y Cabeceras de Seguridad TLS.
- **Objetivo:** Auditar que el reverse proxy Nginx responda en HTTPS en el puerto 443, redirija el tráfico HTTP inseguro del puerto 80 a 443, y exponga las cabeceras defensivas requeridas (HSTS, X-Content-Type-Options, X-Frame-Options, CSP).

### 3.2 Herramienta y Versión
- **cURL:** 8.x / PowerShell `Invoke-RestMethod`
- **Nginx:** 1.31 (Alpine)

### 3.3 Requisitos Previos
- Contenedores de producción o aplicación local encendida.

### 3.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/03-despliegue/scripts
.\verificar-despliegue.ps1 -Url "http://127.0.0.1:8080/actuator/health"

# Comprobación de cabeceras HTTPS Nginx:
curl.exe -k -I https://localhost/actuator/health
```
En Linux / macOS:
```bash
cd pruebas/03-despliegue/scripts
./verificar-despliegue.sh http://127.0.0.1:8080/actuator/health
```

### 3.5 Resultado Esperado
- El endpoint de salud responde `HTTP 200 OK` con JSON: `{"status":"UP"}`.
- La inspección de cabeceras en el puerto 443 confirma:
  - `Strict-Transport-Security: max-age=31536000; includeSubDomains`
  - `X-Frame-Options: SAMEORIGIN`
  - `X-Content-Type-Options: nosniff`
  - `Server: nginx` (versión oculta para mitigar fingerprinting).

### 3.6 Archivos Relacionados
- `pruebas/03-despliegue/scripts/verificar-despliegue.ps1`
- `pruebas/03-despliegue/scripts/verificar-despliegue.sh`

---

## 4. Prueba del Procedimiento de Rollback de Despliegue

### 4.1 Nombre y Objetivo
- **Nombre:** Verificación de Trazabilidad y Capacidad de Rollback Git.
- **Objetivo:** Comprobar que el repositorio posea puntos de restauración etiquetados (tags o commits atómicos) para volver a la versión inmediatamente anterior en caso de fallos críticos en producción con tiempo de inactividad menor a 5 minutos.

### 4.2 Herramienta y Versión
- **Git:** 2.40+

### 4.3 Requisitos Previos
- Repositorio git con historial limpio.

### 4.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/03-despliegue/scripts
.\verificar-rollback.ps1

# Ejecutar rollback a commit anterior (en caso de contingencia):
git log --oneline -n 3
# git checkout <commit-anterior> o git revert HEAD
```
En Linux / macOS:
```bash
cd pruebas/03-despliegue/scripts
./verificar-rollback.sh
```

### 4.5 Resultado Esperado
- El script audita los últimos commits del historial, identifica el commit anterior estable y valida que el árbol de trabajo no tenga colisiones ni modificaciones sucias antes de un despliegue.

### 4.6 Archivos Relacionados
- `pruebas/03-despliegue/scripts/verificar-rollback.ps1`
- `pruebas/03-despliegue/scripts/verificar-rollback.sh`
- `despliegue/scripts/rollback.ps1` / `rollback.sh`
