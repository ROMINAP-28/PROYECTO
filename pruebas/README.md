# Suite Central de Pruebas — TRAVELINK 🧪

**Sistema:** TRAVELINK — Plataforma de Gestión y Reserva Turística  
**Institución:** UTP — Proyecto Integrador I  
**Rúbrica de Evaluación:** Pruebas de Software, Pruebas de Seguridad, Despliegue, Monitoreo y Mantenimiento  

---

## 📌 Tabla Resumen Maestra de Pruebas

| Tipo de Prueba | Herramienta | Comando Principal | Ruta de Documentación y Scripts |
| :--- | :--- | :--- | :--- |
| **Pruebas Unitarias** | JUnit 5 + Mockito 5 | `.\mvnw.cmd clean test` | [`01-software/doc/DOC_pruebas_software.md`](01-software/doc/DOC_pruebas_software.md) |
| **Pruebas de Integración** | Spring Boot Test + Testcontainers | `.\mvnw.cmd test -Dtest=ReservaPersistenciaIntegracionTest` | [`01-software/doc/DOC_pruebas_software.md`](01-software/doc/DOC_pruebas_software.md) |
| **Cobertura de Código** | JaCoCo 0.8.12 | `.\mvnw.cmd clean verify` | [`01-software/doc/DOC_pruebas_software.md`](01-software/doc/DOC_pruebas_software.md) |
| **Pruebas de Carga** | Apache JMeter 5.6.3 | `.\jmeter-load.ps1 -Tier 100` | [`01-software/doc/DOC_pruebas_software.md`](01-software/doc/DOC_pruebas_software.md) |
| **Seguridad Dinámica (DAST)** | OWASP ZAP 2.15.0 | `.\zap-scan.ps1 -Port 8080` | [`02-seguridad/doc/DOC_pruebas_seguridad.md`](02-seguridad/doc/DOC_pruebas_seguridad.md) |
| **Inyección SQL** | SQLMap 1.10.11 | `.\sqlmap-test.ps1 -Port 8080` | [`02-seguridad/doc/DOC_pruebas_seguridad.md`](02-seguridad/doc/DOC_pruebas_seguridad.md) |
| **Fuzzing Web / Rutas** | FFUF 2.1.0 | `.\fuzz-ffuf.ps1 -Port 8080` | [`02-seguridad/doc/DOC_pruebas_seguridad.md`](02-seguridad/doc/DOC_pruebas_seguridad.md) |
| **Escaneo de Servidor Web** | Nikto 2.1.6 | `.\recon-nikto.ps1 -Port 8080` | [`02-seguridad/doc/DOC_pruebas_seguridad.md`](02-seguridad/doc/DOC_pruebas_seguridad.md) |
| **Reconocimiento de Red** | Nmap 7.80 | `.\recon-nmap.ps1 -Ports 8080,3307` | [`02-seguridad/doc/DOC_pruebas_seguridad.md`](02-seguridad/doc/DOC_pruebas_seguridad.md) |
| **Análisis SCA (CVEs)** | OWASP Dependency-Check | `.\sca-dependency-check.ps1` | [`02-seguridad/doc/DOC_pruebas_seguridad.md`](02-seguridad/doc/DOC_pruebas_seguridad.md) |
| **Verificación de Build** | Maven Package | `.\verificar-build.ps1` | [`03-despliegue/doc/DOC_pruebas_despliegue.md`](03-despliegue/doc/DOC_pruebas_despliegue.md) |
| **Validación de Despliegue** | Docker Compose + cURL | `.\verificar-despliegue.ps1` | [`03-despliegue/doc/DOC_pruebas_despliegue.md`](03-despliegue/doc/DOC_pruebas_despliegue.md) |
| **Prueba de Rollback** | Git Rollback Verifier | `.\verificar-rollback.ps1` | [`03-despliegue/doc/DOC_pruebas_despliegue.md`](03-despliegue/doc/DOC_pruebas_despliegue.md) |
| **Recolección de Métricas** | Prometheus + Actuator | `.\test-metricas.ps1` | [`04-monitoreo/doc/DOC_pruebas_monitoreo.md`](04-monitoreo/doc/DOC_pruebas_monitoreo.md) |
| **Auditoría de Logs** | Grafana Loki + LogQL | `.\test-logs-loki.ps1` | [`04-monitoreo/doc/DOC_pruebas_monitoreo.md`](04-monitoreo/doc/DOC_pruebas_monitoreo.md) |
| **Evaluación de Alertas** | Prometheus Alert Rules | `.\test-alerta-caida.ps1` | [`04-monitoreo/doc/DOC_pruebas_monitoreo.md`](04-monitoreo/doc/DOC_pruebas_monitoreo.md) |
| **Prueba de Restauración** | Restore-Test en Docker | `.\restore-test.ps1 -Puerto 3307` | [`05-mantenimiento/doc/DOC_pruebas_mantenimiento.md`](05-mantenimiento/doc/DOC_pruebas_mantenimiento.md) |
| **Integridad de Backups** | SHA-256 Checksum | `.\test-integridad-sha256.ps1` | [`05-mantenimiento/doc/DOC_pruebas_mantenimiento.md`](05-mantenimiento/doc/DOC_pruebas_mantenimiento.md) |
| **Automatización Preventiva** | Linux Cron / Task Scheduler | `crontab crontab.cron` | [`05-mantenimiento/doc/DOC_pruebas_mantenimiento.md`](05-mantenimiento/doc/DOC_pruebas_mantenimiento.md) |

---

## 📁 Estructura del Directorio `pruebas/`

```text
pruebas/
├── README.md                          <-- Esta guía maestra
├── 01-software/                       <-- Pruebas de software (Unitarias, Integración, Cobertura y Carga)
│   ├── doc/
│   │   └── DOC_pruebas_software.md
│   ├── entorno/                       <-- Scripts para resetear y sembrar datos en BD de pruebas
│   │   ├── reset-db.ps1 / .sh
│   │   └── seed.ps1 / .sh
│   └── rendimiento/                   <-- Plan JMeter y automatizadores
│       ├── travelink.jmx
│       ├── jmeter-load.ps1
│       └── jmeter-load.sh
├── 02-seguridad/                      <-- Pruebas de seguridad (ZAP, SQLMap, FFUF, Nikto, Nmap, SCA)
│   ├── doc/
│   │   └── DOC_pruebas_seguridad.md
│   ├── config/
│   │   └── zap.yaml
│   ├── payloads/
│   │   └── calificar.json
│   ├── wordlists/
│   │   └── api-endpoints.lst
│   └── scripts/
│       ├── zap-scan.ps1 / .sh
│       ├── sqlmap-test.ps1 / .sh
│       ├── fuzz-ffuf.ps1 / .sh
│       ├── recon-nikto.ps1 / .sh
│       ├── recon-nmap.ps1 / .sh
│       └── sca-dependency-check.ps1 / .sh
├── 03-despliegue/                     <-- Despliegue de Producción y Verificación
│   ├── doc/
│   │   └── DOC_pruebas_despliegue.md
│   ├── docker/                        <-- Orquestación Docker Compose productiva
│   │   └── docker-compose.prod.yml
│   ├── maven/                         <-- Automatizadores de compilación Maven
│   │   ├── build.ps1 / .sh
│   │   └── settings.xml.example
│   ├── servidor/                      <-- Nginx, certificados SSL/TLS y servicio systemd
│   │   ├── nginx/ (travelink.conf, ssl/)
│   │   ├── setup-servidor.sh
│   │   └── travelink.service
│   └── scripts/                       <-- Scripts de deploy, empaquetado, rollback y verificación
│       ├── deploy.ps1 / .sh
│       ├── ejecutar-local.bat
│       ├── empaquetar-entrega.ps1
│       ├── rollback.ps1 / .sh
│       ├── verificar-build.ps1 / .sh
│       ├── verificar-despliegue.ps1 / .sh
│       └── verificar-rollback.ps1 / .sh
├── 04-monitoreo/                      <-- Monitoreo y Observabilidad 360°
│   ├── doc/
│   │   └── DOC_pruebas_monitoreo.md
│   ├── docker-compose.monitoring.yml  <-- Orquestador de los 7 microservicios de monitoreo
│   ├── grafana/                       <-- Dashboards y aprovisionamiento de Grafana
│   ├── loki/                          <-- Configuración del motor de logs Grafana Loki
│   ├── prometheus/                    <-- Reglas de alerta y scraping de Prometheus
│   ├── promtail/                      <-- Configuración de ingesta de logs Promtail
│   └── scripts/                       <-- Verificación de métricas, Loki y alertas
│       ├── test-alerta-caida.ps1 / .sh
│       ├── test-logs-loki.ps1 / .sh
│       └── test-metricas.ps1 / .sh
└── 05-mantenimiento/                  <-- Pruebas de mantenimiento (Backups, Restore-test, Checksum y Cron)
    ├── doc/
    │   └── DOC_pruebas_mantenimiento.md
    ├── cron/
    │   └── crontab.cron
    ├── backups/                       <-- Respaldos comprimidos e indexados por sha256
    │   ├── travelink_backup_20261122_164625.sql.gz
    │   └── travelink_backup_20261122_164625.sql.gz.sha256
    ├── systemd/                       <-- Servicios y timers para servidores Linux
    ├── windows/                       <-- Automatizador para Task Scheduler de Windows
    ├── logrotate/                     <-- Política de rotación y compresión de logs
    └── scripts/
        ├── backup.ps1 / .sh
        ├── restore.ps1 / .sh
        ├── restore-test.ps1 / .sh
        ├── test-integridad-sha256.ps1 / .sh
        ├── healthcheck.ps1 / .sh
        ├── limpiar-logs.ps1 / .sh
        ├── reset-datos-prueba.ps1 / .sh
        └── imagenes-en-uso.sql
```
