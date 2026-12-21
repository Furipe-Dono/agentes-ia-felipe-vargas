# Calbuco CORE 7

Prototipo de recepción y seguimiento de órdenes de compra. n8n consulta el maestro de proveedores del laboratorio, registra el resultado en PostgreSQL y permite consultar por folio el estado guardado.

## Archivos de la entrega

| Recurso | Acceso |
|---|---|
| Diseño técnico | [Documento de diseño](01_diagnostico-diseno/Felipe_Vargas_Diseno_Tecnico_Calbuco_Final.docx) |
| Backlog y registro de pruebas | [Planilla de seguimiento](01_diagnostico-diseno/Felipe_Vargas_Backlog_y_Pruebas_Calbuco_Final.xlsx) |
| Workflows n8n | [Recepción](02_implementacion/01_calbuco_recepcion_documentos.json) · [Seguimiento](02_implementacion/02_calbuco_seguimiento_ordenes.json) · [Pruebas del agente](02_implementacion/03_calbuco_pruebas_agente.json) |
| Evidencias | [Índice de confiabilidad](03_confiabilidad/README.md) · [Carpeta de capturas](04_transferencia/evidencias/) · [HTTP 500 y reintentos (E02)](04_transferencia/evidencias/E02%20%285%29/) · [Control de duplicados (F16)](04_transferencia/evidencias/F16%20%283%29/) · [Autenticación (F17)](04_transferencia/evidencias/F17%20%282%29/) |
| Presentación y guion | [Google Slides](https://docs.google.com/presentation/d/1BqIhhDHWxiqYxgJGZqmBbUETemDdwk6mAyN-fhChjO8/edit) · [PowerPoint](04_transferencia/Felipe_Vargas_Calbuco_Presentacion_Final.pptx) · [Guion](04_transferencia/Calbuco_Plan_Gamma_y_Guion_Final.md) |
| Video de demostración | [Ver grabación en Google Drive](https://drive.google.com/file/d/17qhhICHv-nExOcK3InnYERWNO_0_0te0/view?usp=sharing) |

## Arquitectura implementada

![Arquitectura de Recepción, Seguimiento y pruebas del agente](01_diagnostico-diseno/diagramas/Calbuco_Arquitectura_Implementada.png)

## Archivos de implementación

| Export en `02_implementacion/` | Función |
|---|---|
| `01_calbuco_recepcion_documentos.json` | Recibir una orden, consultar al proveedor, clasificar el resultado y guardar en `public.documentos`. |
| `02_calbuco_seguimiento_ordenes.json` | Consultar el estado de órdenes de compra de P-101 por folio y señalar solicitudes que requieren revisión humana. |
| `03_calbuco_pruebas_agente.json` | Probar recuperación de políticas, enrutamiento por distancia y consulta al maestro en el laboratorio. |

## Instalación y configuración

Para repetir la demo en la instancia ya configurada, comprueba los servicios con `docker ps` y usa n8n en `http://localhost:5690`. Para verificar la instalación desde cero, el Compose de entrega crea una instancia de n8n y un PostgreSQL con pgvector en volúmenes propios. Reutiliza la API oficial del laboratorio a través de la red Docker existente. El puerto local de la copia es `5692`.

### 1. Identificar la imagen y la red del laboratorio

Con Docker Desktop y el laboratorio iniciados, ejecuta en PowerShell desde la raíz de esta carpeta:

```powershell
docker ps
docker inspect --format '{{.Config.Image}}' laboratorio-calbuco-n8n-1
docker inspect --format '{{range $name, $net := .NetworkSettings.Networks}}{{println $name $net.Aliases}}{{end}}' laboratorio-calbuco-api-lab-1
if (-not (Test-Path .env)) { New-Item -ItemType File .env | Out-Null }
notepad .env
```

Completa `.env` con estos campos. Usa la imagen devuelta por el primer `inspect` y la red donde el segundo muestre el alias `api-lab`. Define una contraseña exclusiva para la base local. Guarda ese archivo solo en tu equipo.

```dotenv
CALBUCO_N8N_IMAGE=
CALBUCO_LAB_NETWORK=
CALBUCO_DB_PASSWORD=
```

### 2. Iniciar la copia y comprobar el esquema

```powershell
docker compose config --quiet
docker compose up -d --wait
docker compose ps
docker compose exec -T pgvector psql -U calbuco -d calbuco -v ON_ERROR_STOP=1 -c "SELECT count(*) AS politicas FROM public.politicas_calbuco; SELECT count(*) AS documentos FROM public.documentos;"
```

En una base nueva deben aparecer cuatro políticas y cero documentos antes de la prueba. Docker inicializa el volumen vacío con `schema.sql` y `02_implementacion/carga_politicas.sql`. La carga reutiliza los embeddings de 3072 dimensiones del Avance 2. Si el laboratorio usa otro modelo de embeddings, vuelve a generar los vectores con ese mismo modelo antes de evaluar similitud.

### 3. Importar los flujos y asociar credenciales

1. Abre `http://localhost:5692`, configura la cuenta local e importa los tres JSON de `02_implementacion/`.
2. En las credenciales PostgreSQL de los flujos usa host `pgvector`, puerto `5432`, base `calbuco`, usuario `calbuco` y la contraseña que guardaste en `.env`. En la red local de esta copia, usa SSL desactivado.
3. Configura en n8n las credenciales Header Auth del maestro de proveedores y del simulador con los valores entregados por el laboratorio. Selecciónalas en sus nodos correspondientes. Las URL de los nodos resuelven `api-lab:8080` en la red externa. Configura también la credencial del modelo si vas a ejecutar el workflow del agente.
4. Ejecuta primero la prueba local de Recepción y Seguimiento descrita abajo. Para el enlace público usa el webhook de producción de Seguimiento de la instancia publicada.

## Prueba de punta a punta

Usa un folio nuevo si ya existe `OC-CORE-019` y reutiliza ese mismo folio en ambas solicitudes. Envía los cuerpos como JSON.

**Recepción.** Deja escuchando `recibir documento` y envía un POST a su Test URL, cuya ruta termina en `/webhook-test/calbuco-core-documentos`.

```json
{
  "tipo": "OC",
  "documento": "OC-CORE-019",
  "proveedor": "P-101",
  "monto_total": 500001
}
```

El monto supera 500000. La rama `Estado pendiente` llega a `Guardar documento`, que devuelve la fila insertada con el documento y estado `Pendiente`.

**Seguimiento.** Deja escuchando `Recibir mensaje` y envía un POST a su Test URL, cuya ruta termina en `/webhook-test/calbuco-core-seguimiento`.

```json
{
  "mensaje": "¿En qué estado está la OC-CORE-019?"
}
```

Compara el folio y el estado con el resultado de Recepción. En F15, Postman devolvió HTTP 200 OK, folio `OC-CORE-019`, proveedor `P-101`, monto `500001` y estado `Pendiente`.

## Control de duplicados

Recepción identifica documentos por tipo, proveedor y folio. PostgreSQL aplica un índice único y Recepción usa `ON CONFLICT DO NOTHING` para conservar el registro original. En [F16](04_transferencia/evidencias/F16%20%283%29/), el primer envío de OC-CORE-DUP-001 quedó Aprobado, el segundo devolvió HTTP 200 con estado `Duplicado` y PostgreSQL conservó una sola fila por $500.000.

## Evidencias y limitaciones

Las dos capturas de esta prueba están en `04_transferencia/evidencias/F15 (2)/`. El backlog y el diseño técnico están en `01_diagnostico-diseno/`. El guion y las evidencias están en `04_transferencia/`.

F15 se ejecutó en el laboratorio habilitado. El Compose y el esquema se prepararon para una instancia separada. Queda ejecutar la guía en Docker y verificar el acceso del evaluador. En el agente, se verificó la consulta HTTP directa al maestro. La invocación autónoma de la herramienta queda pendiente de una prueba con un modelo que la ejecute.

## Autenticación de Seguimiento

El nodo `Recibir mensaje` del workflow de Seguimiento usa **Header Auth**. Al importar el workflow, crea o vincula una credencial con la cabecera `X-Calbuco-Key` y un valor secreto, y publica la versión. Para consultar desde Postman, usa la URL pública HTTPS y envía la misma cabecera. Guarda el valor solo en la credencial y en tu cliente de pruebas.

En [F17](04_transferencia/evidencias/F17%20%282%29/), la consulta por OC-CORE-019 devolvió **HTTP 200 y estado Pendiente** con la clave correcta y **HTTP 403** al omitir la cabecera. Habilita el túnel público durante la presentación y ciérralo al terminar.

## Demostración

- [Presentación de Calbuco (Google Slides)](https://docs.google.com/presentation/d/1BqIhhDHWxiqYxgJGZqmBbUETemDdwk6mAyN-fhChjO8/edit?usp=sharing)
- [Webhook público de Seguimiento (POST)](https://simple-coffee-lumpiness.ngrok-free.dev/webhook/calbuco-core-seguimiento)

El 20 de diciembre de 2026 la consulta pública de OC-CORE-019 devolvió HTTP 200 y estado Pendiente. Para repetirla, mantén Docker y ngrok en ejecución y envía la cabecera de autenticación de Seguimiento. Recepción se demuestra con la URL de prueba local. Para ensayar el HTTP 500, envía una OC con folio nuevo, proveedor P-500 y `monto_total: 100000`. Muestra el fallo, los dos reintentos y la respuesta en Contingencia. El caso histórico está en [E02](04_transferencia/evidencias/E02%20%285%29/).

Consulta el [índice de confiabilidad y pruebas](03_confiabilidad/README.md) para ubicar el registro y las capturas.
