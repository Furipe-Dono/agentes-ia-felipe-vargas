# agentes-ia-felipe-vargas
Laboratorio del caso Calbuco: n8n en Docker con PostgreSQL y workflow de validación y clasificación de documentos.
# Laboratorio Calbuco

Laboratorio local de n8n con Docker Compose, PostgreSQL y una API ficticia de Calbuco. Incluye el workflow `Lab Calbuco.json`, que clasifica cuatro documentos de prueba.

## Iniciar el laboratorio

Con Docker Desktop en ejecución, abrir PowerShell en la carpeta que contiene `compose.yaml` y ejecutar:

```powershell
Copy-Item .env.ejemplo .env
docker compose up -d
```

La copia del archivo `.env` se realiza solo durante la configuración inicial. Este archivo no se incluye en el repositorio.

- Editor de n8n: http://localhost:5690
- Salud de n8n: http://localhost:5690/healthz
- Salud de la API: http://localhost:5691/salud

Importar `Lab Calbuco.json` desde el editor de n8n y ejecutar el flujo manualmente.

## Clasificación esperada

| Documento | Monto total | Estado |
|---|---:|---|
| OC-9102 | 320000 | Aprobado |
| Factura 4521 | 1250000 | Pendiente |
| Corrupto | null | Contingencia |
| Borde | 500000 | Aprobado |

Los documentos sin monto van a Contingencia. Los montos mayores que 500000 quedan Pendientes; los montos menores o iguales quedan Aprobados.

Se probó Borde con 500001 y pasó a Pendiente. Después se restauró su monto a 500000.

## Almacenamiento y reinicio

`postgres_data` conserva la base de datos y `n8n_data` conserva la configuración de n8n, incluida su clave de cifrado.

Se comprobó que la cuenta y el workflow seguían disponibles y funcionando después de ejecutar:

```powershell
docker compose stop
docker compose start
```

Esta prueba verifica detener e iniciar los mismos contenedores; no comprueba su eliminación y recreación.

## Proyecto integrador — Calbuco, Caso B

Automatización inteligente del seguimiento de aprobaciones pendientes, incorporando reglas de negocio, integración de sistemas, agentes de IA y supervisión humana.

### Avances del proyecto

| Hito | Contenido | Estado |
|---|---|---|
| [Avance 1](./avance-1/) | Diseño del proceso, AS-IS, TO-BE, evaluación de viabilidad e implementación del workflow de automatización. | Evaluado: 20/20 puntos |
| [Avance 2](./avance-2/) | Ingeniería de prompts, agente con herramienta externa, base de conocimiento vectorial, RAG y derivación humana. | Evaluado: 35/35 puntos |
| [Proyecto final (tercer hito)](./proyecto-final/) | Proyecto integrador CORE 7 con documentación, workflows, pruebas y presentación. | Disponible para revisión |

### Tecnologías utilizadas

- n8n
- Docker y Docker Compose
- PostgreSQL y pgvector
- Google Gemini (simulador del laboratorio)
- Python y JavaScript
- REST API
- Retrieval-Augmented Generation (RAG)
- Human-in-the-loop
- Git y GitHub

### Autor

Felipe Vargas Espinoza