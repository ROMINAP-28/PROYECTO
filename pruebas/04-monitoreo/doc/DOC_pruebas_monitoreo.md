# Documentación de Pruebas de Monitoreo — TRAVELINK 📊

**Módulo:** `pruebas/04-monitoreo/`  
**Alcance:** Pruebas de recolección de métricas numéricas, ingesta de logs centralizados, verificación de alertas automáticas y trazabilidad distribuida de latencia.  

---

## 1. Prueba de Recolección de Métricas Técnicas y de Negocio (Prometheus)

### 1.1 Nombre y Objetivo
- **Nombre:** Verificación del Endpoint de Scrapeo `/actuator/prometheus` y Targets Activos.
- **Objetivo:** Auditar que la aplicación exponga métricas en formato estándar OpenMetrics/Prometheus, y que el servidor Prometheus en el puerto 9090 recolecte periódicamente los datos manteniendo el estado `health="up"` sin errores.

### 1.2 Herramienta y Versión
- **Prometheus:** v2.51.0 (Contenedor Docker `travelink-prometheus`)
- **Micrometer:** 1.13.4 (integrado en Spring Boot Actuator)

### 1.3 Requisitos Previos
- Stack de monitoreo levantado (`monitoreo/docker-compose.monitoring.yml`).
- Aplicación TRAVELINK en ejecución en el puerto 8080 con endpoints de métricas habilitados en `application.properties`.

### 1.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/04-monitoreo/scripts
.\test-metricas.ps1

# Consultar métricas en bruto de la aplicación:
curl.exe -s http://localhost:8080/actuator/prometheus | Select-Object -First 10

# Consultar el estado de los targets directamente en la API de Prometheus:
curl.exe -s http://localhost:9090/api/v1/targets
```
En Linux / macOS:
```bash
cd pruebas/04-monitoreo/scripts
./test-metricas.sh
```

### 1.5 Resultado Esperado
- **Última corrida ejecutada:**
  - `cadvisor:8080`: estado **up** | scrapeInterval: 5s.
  - `node-exporter:9100`: estado **up** | scrapeInterval: 5s.
  - `localhost:9090`: estado **up** | scrapeInterval: 5s.
  - `host.docker.internal:8080` (travelink-app): estado **up** | scrapeInterval: 3s | lastError: `""`.
  - Métricas de negocio expuestas: `travelink_reservas_creadas_total`, `travelink_auth_logins_fallidos_total`.

### 1.6 Archivos Relacionados
- `pruebas/04-monitoreo/scripts/test-metricas.ps1`
- `pruebas/04-monitoreo/scripts/test-metricas.sh`
- `monitoreo/prometheus/prometheus.yml`

---

## 2. Prueba de Ingesta y Consulta de Logs en Tiempo Real (Grafana Loki)

### 2.1 Nombre y Objetivo
- **Nombre:** Auditoría de Motor de Logs Centralizados con LogQL.
- **Objetivo:** Verificar que el colector Promtail extraiga los eventos de log generados por Logback y los transmita al motor Loki en el puerto 3100, permitiendo ejecutar búsquedas indexadas por etiquetas.

### 2.2 Herramienta y Versión
- **Grafana Loki:** v2.9.6
- **Grafana Promtail:** v2.9.6

### 2.3 Requisitos Previos
- Contenedores `travelink-loki` y `travelink-promtail` en estado activo en Docker.

### 2.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/04-monitoreo/scripts
.\test-logs-loki.ps1

# Consulta directa contra la API de Loki:
curl.exe -G -s "http://localhost:3100/loki/api/v1/query" --data-urlencode 'query={filename=~".*travelink.*"}'
```
En Linux / macOS:
```bash
cd pruebas/04-monitoreo/scripts
./test-logs-loki.sh
```

### 2.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Respuesta HTTP con payload JSON: `{"status":"success","data":{"resultType":"streams","result":[],"stats":{"summary":{"execTime":0.26907}}}}`.
  - Certifica que la base de datos de logs responde con latencia inferior a 300 ms.

### 2.6 Archivos Relacionados
- `pruebas/04-monitoreo/scripts/test-logs-loki.ps1`
- `pruebas/04-monitoreo/scripts/test-logs-loki.sh`
- `monitoreo/loki/loki-config.yml`
- `monitoreo/promtail/promtail-config.yml`

---

## 3. Prueba de Verificación de Reglas de Alerta (Alerting Rules)

### 3.1 Nombre y Objetivo
- **Nombre:** Inspección y Evaluación de Alertas Críticas en Prometheus.
- **Objetivo:** Confirmar que Prometheus cargue las reglas de alerta definidas en `alert_rules.yml` y evalúe continuamente condiciones críticas como la caída del servicio (`TravelinkAppDown`), uso elevado de memoria JVM (`JvmHeapUsageHigh`) y errores 5xx.

### 3.2 Herramienta y Versión
- **Prometheus Alert Rules Engine:** v2.51.0
- **Archivo de Reglas:** `monitoreo/prometheus/alert_rules.yml`

### 3.3 Requisitos Previos
- Prometheus en ejecución en el puerto 9090.

### 3.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/04-monitoreo/scripts
.\test-alerta-caida.ps1

# Consultar reglas cargadas en Prometheus:
curl.exe -s http://localhost:9090/api/v1/rules
```
En Linux / macOS:
```bash
cd pruebas/04-monitoreo/scripts
./test-alerta-caida.sh
```

### 3.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Reglas cargadas y evaluadas cada 5 segundos:
    - `TravelinkAppDown`: `up{job="travelink-app"} == 0` (duración: 15s | severidad: critical).
    - `JvmHeapUsageHigh`: uso de memoria heap > 85% (duración: 30s | severidad: warning).
    - `Http5xxErrorRateHigh`: tasa de error 5xx > 5% (duración: 30s | severidad: critical).
    - `HighCpuUsage`: uso de CPU > 85% (duración: 1m | severidad: warning).
  - Estado operacional: `state: "ok"` / `inactive` cuando la aplicación opera normalmente.

### 3.6 Archivos Relacionados
- `pruebas/04-monitoreo/scripts/test-alerta-caida.ps1`
- `pruebas/04-monitoreo/scripts/test-alerta-caida.sh`
- `monitoreo/prometheus/alert_rules.yml`
