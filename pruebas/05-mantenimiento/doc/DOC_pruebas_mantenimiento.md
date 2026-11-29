# Documentación de Pruebas de Mantenimiento — TRAVELINK 🔧

**Módulo:** `pruebas/05-mantenimiento/`  
**Alcance:** Pruebas de respaldo de base de datos, prueba de contingencia y restauración real honesta, verificación criptográfica de integridad SHA-256, purga automatizada de logs y programación de tareas con Cron y Task Scheduler.  

---

## 1. Prueba de Respaldo Automatizado de Base de Datos

### 1.1 Nombre y Objetivo
- **Nombre:** Generación de Backup Comprimido con Checksum SHA-256.
- **Objetivo:** Ejecutar un volcado lógico completo y no bloqueante (`--single-transaction`) de la base de datos MySQL, comprimirlo con gzip (`.sql.gz`) y calcular su huella digital criptográfica SHA-256 para prevenir corrupción de datos.

### 1.2 Herramienta y Versión
- **mysqldump / MySQL Client:** 8.0.x
- **Compresión:** Gzip (algoritmo DEFLATE) / PowerShell .NET `GZipStream`
- **Algoritmo Hash:** SHA-256

### 1.3 Requisitos Previos
- Contenedor de base de datos MySQL en ejecución en el puerto 3307 (`travelink-db-prod` o `travelink-db`).
- Directorio `pruebas/05-mantenimiento/backups/` disponible con permisos de escritura.

### 1.4 Comandos Exactos
```powershell
# En Windows (usando script que conecta automáticamente a Docker en puerto 3307):
cd pruebas/05-mantenimiento/scripts
.\backup.ps1 -Puerto 3307 -DbName "DBTravelink" -Usuario "root"

# En Linux:
cd pruebas/05-mantenimiento/scripts
./backup.sh
```

### 1.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Archivo generado: `travelink_backup_20261122_164625.sql.gz` (~4.8 KB comprimido).
  - Archivo de hash: `travelink_backup_20261122_164625.sql.gz.sha256`.
  - Hash calculado: `8468fa2eaf56dd5bc9c1ef20db3db1cf208042b210fe8d6ef56291506cd56ca5`.

### 1.6 Archivos Relacionados
- `pruebas/05-mantenimiento/scripts/backup.ps1`
- `pruebas/05-mantenimiento/scripts/backup.sh`
- `pruebas/05-mantenimiento/backups/`

---

## 2. Prueba Real de Restauración Honesta (Restore-Test)

### 2.1 Nombre y Objetivo
- **Nombre:** Prueba de Restauración y Auditoría de Integridad de Entidades.
- **Objetivo:** Realizar una prueba de contingencia real: tomar el último respaldo generado, descomprimirlo, crear una base de datos temporal aislada (`travelink_restore_test`) en el contenedor de MySQL, cargar las tablas, auditar los conteos reales de filas por entidad y destruir la base temporal al finalizar.

### 2.2 Herramienta y Versión
- **MySQL Server:** 8.0.46 (en contenedor Docker `travelink-db-prod`)
- **Docker Engine:** 26.x

### 2.3 Requisitos Previos
- Contenedor de MySQL activo en el puerto 3307.
- Al menos un respaldo `.sql.gz` y su `.sha256` en `pruebas/05-mantenimiento/backups/`.

### 2.4 Comandos Exactos
```powershell
# En Windows (ejecución automatizada):
cd pruebas/05-mantenimiento/scripts
.\restore-test.ps1 -Puerto 3307 -TestDb "travelink_restore_test" -Usuario "root"
```
En Linux / macOS:
```bash
cd pruebas/05-mantenimiento/scripts
./restore-test.sh
```

### 2.5 Resultado Esperado
- **Última corrida ejecutada:**
  - Verificación de Checksum SHA-256: **[OK] Coincidente**.
  - Creación de base de datos efímera `travelink_restore_test`.
  - Auditoría de filas por tabla en la base de datos restaurada:
    - `Persona`: **4 filas**
    - `Usuario`: **4 filas**
    - `Agencia`: **1 fila**
    - `Tour`: **2 filas**
    - `Reserva`: **2 filas**
  - Eliminación automática de `travelink_restore_test`.
  - Conclusión: **[ÉXITO] Prueba de restauración finalizada con éxito. Integridad garantizada.**

### 2.6 Archivos Relacionados
- `pruebas/05-mantenimiento/scripts/restore-test.ps1`
- `pruebas/05-mantenimiento/scripts/restore-test.sh`

---

## 3. Prueba de Verificación de Integridad Criptográfica (SHA-256)

### 3.1 Nombre y Objetivo
- **Nombre:** Verificación de Checksum Criptográfico de Archivos de Backup.
- **Objetivo:** Confirmar que ninguno de los respaldos históricos haya sufrido alteración por fallos de disco o corrupción de almacenamiento.

### 3.2 Herramienta y Versión
- **PowerShell:** `Get-FileHash` / Linux `sha256sum`

### 3.3 Requisitos Previos
- Archivos `.sql.gz` y `.sha256` presentes en `backups/`.

### 3.4 Comandos Exactos
```powershell
# En Windows:
cd pruebas/05-mantenimiento/scripts
.\test-integridad-sha256.ps1
```
En Linux / macOS:
```bash
cd pruebas/05-mantenimiento/scripts
./test-integridad-sha256.sh
```

### 3.5 Resultado Esperado
- Salida exitosa: `[OK] travelink_backup_20261122_164625.sql.gz: Checksum coincidente (8468fa2eaf56dd5bc9c1ef20db3db1cf208042b210fe8d6ef56291506cd56ca5)`. Cero archivos corruptos.

### 3.6 Archivos Relacionados
- `pruebas/05-mantenimiento/scripts/test-integridad-sha256.ps1`
- `pruebas/05-mantenimiento/scripts/test-integridad-sha256.sh`

---

## 4. Automatización de Tareas Periódicas (Cron y Task Scheduler)

### 4.1 Nombre y Objetivo
- **Nombre:** Verificación de Políticas de Programación de Mantenimiento Preventivo.
- **Objetivo:** Garantizar la ejecución desatendida del backup diario (02:00 AM), la prueba de restauración semanal (Domingos 02:30 AM), la limpieza de logs (Domingos 03:00 AM) y el healthcheck cada 5 minutos.

### 4.2 Herramienta y Versión
- **Linux:** Cron (daemon crond) / Systemd Timers
- **Windows:** Programador de Tareas (Task Scheduler)

### 4.3 Requisitos Previos
- Sistema operativo Linux con cron o Windows con permisos de administración.

### 4.4 Comandos Exactos
```bash
# Instalar cron en Linux:
crontab pruebas/05-mantenimiento/cron/crontab.cron

# Inspeccionar tareas activas de cron:
crontab -l
```
En Windows (PowerShell Administrador):
```powershell
# Registrar tarea programada de backup diario:
cd pruebas/05-mantenimiento/windows
.\registrar-tarea.ps1 -Hora "02:00"
```

### 4.5 Resultado Esperado
- Las 4 directivas quedan activas en el daemon:
  - `0 2 * * *`: Backup diario.
  - `30 2 * * 0`: Restore-test semanal.
  - `0 3 * * 0`: Limpieza de logs mayores a 14 días.
  - `*/5 * * * *`: Sondeo continuo de salud.

### 4.6 Archivos Relacionados
- `pruebas/05-mantenimiento/cron/crontab.cron`
- `pruebas/05-mantenimiento/windows/registrar-tarea.ps1`
- `pruebas/05-mantenimiento/systemd/`
