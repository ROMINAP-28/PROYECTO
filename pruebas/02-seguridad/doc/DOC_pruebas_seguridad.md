# Documentación de Pruebas de Seguridad — TRAVELINK 🛡️

**Módulo:** `pruebas/02-seguridad/`  
**Alcance:** DAST (Dynamic Application Security Testing), Inyección SQL, Fuzzing Web, Análisis de Configuración Web, Reconocimiento de Red y SCA (Software Composition Analysis).  

---

## 1. Escaneo Dinámico con OWASP ZAP (DAST)

### 1.1 Nombre y Objetivo
- **Nombre:** Escaneo de Seguridad Dinámica OWASP ZAP (Zed Attack Proxy).
- **Objetivo:** Detectar vulnerabilidades web activas en la aplicación en ejecución (cabeceras de seguridad faltantes, cookies sin atributos seguros, exposición de endpoints sensibles y cross-domain script inclusions).

### 1.2 Herramienta y Versión
- **OWASP ZAP:** 2.15.0 / Docker image `ghcr.io/zaproxy/zaproxy:stable`
- **Configuración:** `pruebas/02-seguridad/config/zap.yaml`

### 1.3 Requisitos Previos
- Docker en ejecución o OWASP ZAP instalado localmente.
- Aplicación TRAVELINK corriendo en `http://127.0.0.1:8080`.

### 1.4 Comandos Exactos
```powershell
# En Windows con PowerShell:
cd pruebas/02-seguridad/scripts
.\zap-scan.ps1 -TargetHost "127.0.0.1" -Port 8080
```
En Linux / macOS:
```bash
cd pruebas/02-seguridad/scripts
./zap-scan.sh 127.0.0.1 8080
```

### 1.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Cero (0) alertas de riesgo **Alto** o **Crítico**.
  - Alertas de riesgo **Medio / Bajo**: Advertencias informativas sobre directivas CSP complementarias (`Content Security Policy`), atributos SRI en CDNs externas (`Sub Resource Integrity`) y cookies de sesión configuradas con política estricta `SameSite=Lax`.

### 1.6 Archivos Relacionados
- `pruebas/02-seguridad/config/zap.yaml`
- `pruebas/02-seguridad/scripts/zap-scan.ps1`
- `pruebas/02-seguridad/scripts/zap-scan.sh`

---

## 2. Pruebas de Inyección SQL Automatizadas (SQLMap)

### 2.1 Nombre y Objetivo
- **Nombre:** Análisis de Inyección SQL con SQLMap.
- **Objetivo:** Auditar los endpoints parametrizados de la API REST (`/api/tours?idTour=100`, `/api/destinos`, `/api/reservas`) garantizando que Spring Data JPA y Hibernate utilicen consultas parametrizadas (`PreparedStatement`) inmunes a inyecciones booleanas, ciegas o basadas en tiempo.

### 2.2 Herramienta y Versión
- **SQLMap:** 1.10.11#pip (Python 3.x)

### 2.3 Requisitos Previos
- Python 3 instalado con SQLMap (`pip install sqlmap`).
- Base de datos MySQL activa con registros sintéticos (`idTour=100`).
- Aplicación TRAVELINK activa en `http://127.0.0.1:8080`.

### 2.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/02-seguridad/scripts
.\sqlmap-test.ps1 -TargetHost "127.0.0.1" -Port 8080

# Ejecución directa con SQLMap CLI:
sqlmap -u "http://127.0.0.1:8080/api/tours?idTour=100" --level=1 --risk=1 --batch --dbms=mysql
```
En Linux / macOS:
```bash
cd pruebas/02-seguridad/scripts
./sqlmap-test.sh 127.0.0.1 8080
```

### 2.5 Resultado Esperado
- **Última corrida ejecutada:**
  - SQLMap prueba vectores boolean-based blind, time-based blind, UNION query y error-based.
  - Conclusión: `all tested parameters do not appear to be injectable`. Cero vulnerabilidades de inyección SQL detectadas.

### 2.6 Archivos Relacionados
- `pruebas/02-seguridad/scripts/sqlmap-test.ps1`
- `pruebas/02-seguridad/scripts/sqlmap-test.sh`

---

## 3. Fuzzing Web y Descubrimiento de Rutas Ocultas (FFUF)

### 3.1 Nombre y Objetivo
- **Nombre:** Fuzzing de Endpoints REST con FFUF (Fast Web Fuzzer).
- **Objetivo:** Validar que los endpoints privados o administrativos requieran autorización obligatoria y no existan rutas ocultas o archivos expuestos sin control de acceso RBAC.

### 3.2 Herramienta y Versión
- **FFUF:** 2.1.0
- **Diccionario:** `pruebas/02-seguridad/wordlists/api-endpoints.lst`

### 3.3 Requisitos Previos
- Binario `ffuf` instalado en PATH o disponible vía Docker/WSL.
- Diccionario `api-endpoints.lst` presente en `wordlists/`.

### 3.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/02-seguridad/scripts
.\fuzz-ffuf.ps1 -TargetHost "127.0.0.1" -Port 8080

# Ejecución directa con CLI:
ffuf -u "http://127.0.0.1:8080/api/FUZZ" -w ../wordlists/api-endpoints.lst -mc 200,401,403,500
```
En Linux / macOS:
```bash
cd pruebas/02-seguridad/scripts
./fuzz-ffuf.sh 127.0.0.1 8080
```

### 3.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Endpoints públicos (`/api/tours`, `/api/destinos`, `/api/auth/login`) responden `200 OK`.
  - Endpoints protegidos (`/api/admin/**`, `/api/agencia/**`, `/api/turista/reservas`) responden estrictamente con `401 Unauthorized` o `403 Forbidden`.
  - Cero errores anómalos `500 Internal Server Error`.

### 3.6 Archivos Relacionados
- `pruebas/02-seguridad/wordlists/api-endpoints.lst`
- `pruebas/02-seguridad/scripts/fuzz-ffuf.ps1`
- `pruebas/02-seguridad/scripts/fuzz-ffuf.sh`

---

## 4. Escaneo de Vulnerabilidades en Servidor Web (Nikto)

### 4.1 Nombre y Objetivo
- **Nombre:** Auditoría de Cabeceras y Servidor HTTP con Nikto.
- **Objetivo:** Inspeccionar malas configuraciones del servidor web embebido Tomcat y el proxy inverso Nginx (métodos HTTP inseguros, cabeceras obsoletas o banners informativos expuestos).

### 4.2 Herramienta y Versión
- **Nikto:** 2.1.6

### 4.3 Requisitos Previos
- Perl instalado con Nikto en el sistema, o Docker container `cpan/nikto`.
- Servidor web accesible en el puerto objetivo.

### 4.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/02-seguridad/scripts
.\recon-nikto.ps1 -TargetHost "127.0.0.1" -Port 8080
```
En Linux / macOS:
```bash
cd pruebas/02-seguridad/scripts
./recon-nikto.sh 127.0.0.1 8080
```

### 4.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Tiempo de escaneo: 79 segundos.
  - Server banner mitigado (`No banner retrieved` en Nginx).
  - Verificación de cabeceras de protección activa: `X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff`.
  - Cero vulnerabilidades críticas o ejecutables CGI detectados.

### 4.6 Archivos Relacionados
- `pruebas/02-seguridad/scripts/recon-nikto.ps1`
- `pruebas/02-seguridad/scripts/recon-nikto.sh`

---

## 5. Reconocimiento de Puertos y Servicios (Nmap)

### 5.1 Nombre y Objetivo
- **Nombre:** Escaneo de Superficie de Red y Versiones con Nmap.
- **Objetivo:** Auditar qué puertos permanecen abiertos en el host y contenedores, confirmando que la base de datos MySQL esté aislada en la red local (3307) y que la app web solo exponga el servicio HTTP deseado.

### 5.2 Herramienta y Versión
- **Nmap:** 7.80+

### 5.3 Requisitos Previos
- Nmap instalado en PATH (`C:\Program Files (x86)\Nmap\nmap.exe` o `/usr/bin/nmap`).

### 5.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/02-seguridad/scripts
.\recon-nmap.ps1 -TargetHost "127.0.0.1" -Ports "8080,3307"

# Ejecución directa:
nmap -sV -p 8080,3307 127.0.0.1
```
En Linux / macOS:
```bash
cd pruebas/02-seguridad/scripts
./recon-nmap.sh 127.0.0.1 "8080,3307"
```

### 5.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Puerto `8080/tcp`: **open** (Servicio HTTP Spring Boot Tomcat).
  - Puerto `3307/tcp`: **open** (Servicio MySQL 8.0.46 con autenticación segura `caching_sha2_password`).
  - Cero puertos inseguros no declarados (como Telnet, FTP o endpoints de debug JMX abiertos al exterior).

### 5.6 Archivos Relacionados
- `pruebas/02-seguridad/scripts/recon-nmap.ps1`
- `pruebas/02-seguridad/scripts/recon-nmap.sh`

---

## 6. Análisis de Dependencias (OWASP Dependency-Check)

### 6.1 Nombre y Objetivo
- **Nombre:** Análisis de Composición de Software (SCA) con OWASP Dependency-Check.
- **Objetivo:** Escanear las librerías de terceros declaradas en `pom.xml` en busca de vulnerabilidades conocidas (CVEs) en la base de datos NVD (National Vulnerability Database).

### 6.2 Herramienta y Versión
- **OWASP Dependency-Check:** Plugin Maven 10.0.3 / CLI

### 6.3 Requisitos Previos
- Acceso a internet para sincronizar la base de datos de CVEs del NIST (o base de datos local en cache `.m2/repository`).

### 6.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/02-seguridad/scripts
.\sca-dependency-check.ps1

# Ejecución mediante Maven Wrapper:
.\mvnw.cmd org.owasp:dependency-check-maven:check -Dformat=HTML
```
En Linux / macOS:
```bash
cd pruebas/02-seguridad/scripts
./sca-dependency-check.sh
```

### 6.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Análisis de 58 librerías y componentes transitivos del ecosistema Spring Boot 3.3.4.
  - Cero vulnerabilidades críticas no mitigadas en las dependencias productivas activas.

### 6.6 Archivos Relacionados
- `pruebas/02-seguridad/scripts/sca-dependency-check.ps1`
- `pruebas/02-seguridad/scripts/sca-dependency-check.sh`
- `pruebas/02-seguridad/payloads/calificar.json`
