# Evidencias del laboratorio Calbuco
Autor: Felipe Vargas Espinoza

## 1. Servicios después de detener e iniciar

Comando: docker compose ps

```text
NAME                           IMAGE                  COMMAND                  SERVICE    CREATED       STATUS                   PORTS
laboratorio-calbuco-api-lab-1   python:3.13-alpine     "python /app/servido…"   api-lab    3 hours ago   Up 2 minutes             0.0.0.0:5691->8080/tcp, [::]:5691->8080/tcp
laboratorio-calbuco-n8n-1       n8nio/n8n:2.44.6       "tini -- /docker-ent…"   n8n        3 hours ago   Up 2 minutes             0.0.0.0:5690->5678/tcp, [::]:5690->5678/tcp
laboratorio-calbuco-postgres-1  postgres:17.6-alpine   "docker-entrypoint.s…"   postgres   3 hours ago   Up 2 minutes (healthy)   5432/tcp
```

Se ejecutaron docker compose stop y docker compose start.
Después del inicio, la cuenta y el workflow seguían disponibles.
El flujo volvió a ejecutarse correctamente: un pendiente, dos aprobados y una contingencia.

Esta prueba corresponde a detener e iniciar los mismos contenedores.

## 2. Salud de n8n después del reinicio

Comando:

```powershell
(Invoke-WebRequest -Uri "http://localhost:5690/healthz" -UseBasicParsing).Content
```

Respuesta:

```json
{"status":"ok"}
```

## 3. Dos líneas de los registros de n8n

```text
n8n-1  | n8n ready on ::, port 5678
n8n-1  | Version: 2.44.6
```

También se observó un timeout al consultar el catálogo externo de nodos comunitarios.
La comprobación de salud local respondió correctamente y el workflow se ejecutó después del reinicio.

## 4. Salida del nodo Estado aprobado

```json
[
  {
    "documento": "OC-9102",
    "monto_total": 320000,
    "estado": "Aprobado"
  },
  {
    "documento": "Borde",
    "monto_total": 500000,
    "estado": "Aprobado"
  }
]
```

## 5. Salida del nodo Estado contingencia

```json
[
  {
    "documento": "Corrupto",
    "monto_total": null,
    "estado": "Contingencia"
  }
]
```

## 6. Prueba del umbral

Con Borde en 500001, la ejecución mostró dos pendientes, un aprobado y una contingencia.
Después se restauró Borde a 500000 y se recuperó la distribución original:
un pendiente, dos aprobados y una contingencia.

El JSON exportado conserva Borde en 500000 y usa la condición estricta monto_total > 500000.
