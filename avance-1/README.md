# Avance 1 — Felipe Vargas Espinoza

## Mi proceso

Propuesta de automatización del seguimiento de aprobaciones pendientes de Calbuco, caso B, para Adquisiciones y Cuentas por Pagar y Jefatura de Finanzas.

El proyecto contempla registrar pendientes, evitar solicitudes duplicadas, enviar recordatorios y conservar evidencia de las decisiones de Finanzas. La autorización de pagos queda fuera del alcance.

## Explicación del proceso y de la mejora propuesta

### Situación actual — AS-IS

El análisis se centra en documentos válidos superiores a $500.000 que requieren aprobación de Finanzas. La analista los registra como Pendiente en una planilla y envía sus antecedentes por correo. Finanzas revisa y comunica su decisión; luego la analista busca el documento y transcribe el resultado, el responsable y la fecha, conservando una referencia al correo.

Mientras espera, la analista revisa los pendientes y consulta a Finanzas si no recibe respuesta. Esto exige cruzar correos con la planilla y puede generar omisiones, registros duplicados o demoras en actualizar el estado. La guía considera 220 casos mensuales y 10 minutos de trabajo activo por caso. La espera de 2 días hábiles de Finanzas se distingue del tiempo trabajado.

El punto de decisión corresponde a Finanzas, que aprueba o rechaza según los antecedentes. Ambas decisiones siguen la misma secuencia de comunicación y registro; por eso se agrupan en la tarea “Revisar antecedentes y decidir aprobación”.

### Situación propuesta — TO-BE

El diseño incorpora controles de entrada para validar los datos, consultar al proveedor y detectar documentos previamente registrados. Los documentos válidos de hasta $500.000 siguen la aprobación por regla; los superiores quedan Pendiente y requieren una decisión humana de Finanzas.

La propuesta se representa en dos diagramas complementarios. El de gestión recibe el documento y registra la decisión verificable de Finanzas. El de seguimiento se ejecuta diariamente sobre los pendientes y propone enviar recordatorios después de 2 días hábiles sin respuesta, evitando repetirlos el mismo día.

La automatización reduce el registro, la búsqueda y el seguimiento manual. No reemplaza el criterio de Finanzas: antes de actualizar una decisión se validan su autor, el documento asociado y la evidencia. Los datos inválidos, las respuestas ambiguas y los fallos técnicos se derivan a revisión manual. El proceso no autoriza pagos.

### Justificación y límites de la propuesta

Se selecciona el seguimiento completo porque cubre tanto los recordatorios como el registro y la trazabilidad de las decisiones. Obtiene 12/20, frente a 11/20 de los recordatorios y 8/20 del registro de decisiones por separado. El riesgo se evalúa aparte y recibe 3/5.

El escenario esperado estima liberar 25,67 horas mensuales de trabajo activo. Al valorar el 80 % de ese tiempo y descontar $55.000 mensuales de operación, el beneficio neto sería de $109.267 al mes. Con una inversión de $1.050.000, el payback sería de 9,6 meses y el ROI a 12 meses de 24,9 %.

La viabilidad depende de validar estos supuestos: con 5 minutos futuros por caso, la recuperación aumenta a 16,8 meses. Por ello se propone un piloto antes de escalar. El workflow entregado demuestra el laboratorio de API y webhook; la persistencia, los recordatorios y el registro de decisiones del caso B corresponden al diseño futuro.

## Contenido de la entrega

### 1. Análisis AS-IS, TO-BE y priorización

Carpeta: `1_analisis`.

- `Felipe_Vargas_Calbuco_B_AS_IS.png`: proceso actual, con registro y seguimiento manual por correo y planilla.
- `Felipe_Vargas_Calbuco_B_TO_BE_Gestion.png`: proceso propuesto de validación, registro y gestión de decisiones.
- `Felipe_Vargas_Calbuco_B_TO_BE_Seguimiento.png`: revisión diaria de pendientes y recordatorios.
- Archivos BPM correspondientes: versiones editables de los diagramas.
- `Felipe_Vargas_Matriz_Priorizacion_ROI.xlsm`: comparación de tres alternativas, puntajes justificados, cálculo económico, sensibilidad y riesgos.

Matriz en Google Sheets:
https://docs.google.com/spreadsheets/d/18XccMqzbm_jDLhwSGuCCEQ3youeaiAE6HCEUecuMQOc/edit?usp=sharing

El enlace fue comprobado en una ventana de incógnito sin iniciar sesión y permite consultar la hoja en modo lector.

| Alternativa | Puntaje / 20 | Riesgo / 5 | ROI a 12 meses | Payback |
|---|---:|---:|---:|---:|
| Seguimiento completo de aprobaciones pendientes | 12 | 3 | 24,9 % | 9,6 meses |
| Recordatorios automáticos de pendientes | 11 | 3 | 21,1 % | 9,9 meses |
| Registro automático de decisiones de Finanzas | 8 | 3 | −66,1 % | 35,4 meses |

Se selecciona el seguimiento completo por su cobertura y mayor beneficio neto mensual estimado: $109.267. Las alternativas parciales se evalúan por separado; sus beneficios no se suman.

Las cifras corresponden al caso ficticio y a estimaciones identificadas en la matriz. El escenario esperado supone 220 casos mensuales, reducción de 10 a 3 minutos de trabajo activo por caso y aprovechamiento del 80 % del tiempo liberado. Los 2 días hábiles de espera de Finanzas no se contabilizan como trabajo ahorrado.

### 2. Arquitectura lógica

Carpeta: `2_arquitectura`.

- `Felipe_Vargas_Calbuco_B_Arquitectura.pdf`: componentes, intercambios de información, reglas y tratamiento de fallos.
- `Felipe_Vargas_Calbuco_B_Arquitectura.drawio`: archivo editable.

La arquitectura propuesta conecta el webhook, n8n, la API de proveedores, un registro en PostgreSQL, Finanzas y la analista. Incluye un disparador diario para el seguimiento.

### 3. Comparación Make y n8n

Carpeta: `3_comparacion`.

- `Felipe_Vargas_Comparacion_Make_n8n.docx`.

Compara alojamiento y datos, perfil del equipo, y operación y soporte. Recomienda un piloto en n8n, condicionado a que TI pueda administrar la instancia, sus respaldos, actualizaciones y monitoreo.

### 4. Workflow de Calbuco y evidencias

Carpeta: `4_workflow`.

- `Felipe_Vargas_WorkflowCalbuco.json`: workflow del laboratorio con API y webhook.
- `Felipe_Vargas_Registro_Pruebas_Calbuco.docx`: capturas de las cinco pruebas, sus respuestas y evidencia del manejo de errores y reintentos.

El laboratorio fue publicado y probado en el entorno local. El JSON utiliza una referencia a credenciales; su valor debe configurarse en la instancia donde se importe.

## Cómo probar el workflow

Se requiere tener en funcionamiento el entorno Docker del laboratorio, con n8n y la API de Calbuco accesibles entre sí.

1. Importar `4_workflow/Felipe_Vargas_WorkflowCalbuco.json` en n8n.
2. Configurar y asociar la credencial Header Auth de la API del laboratorio, revisar la dirección de la API en el nodo de consulta y publicar o activar el workflow.
3. Enviar desde Postman una solicitud POST a la URL de producción del webhook, con cuerpo JSON y encabezado `Content-Type: application/json`.

En el entorno utilizado, el endpoint fue:

`http://localhost:5690/webhook/calbuco-documento`

Ejemplo de cuerpo:

{
  "documento": "OC-9102",
  "proveedor": "P-101",
  "monto_total": 320000
}

El resultado esperado para este ejemplo es HTTP 200 y estado `Aprobado`.

Las direcciones y puertos deben ajustarse si se utiliza otro entorno. La URL local no es un servicio público.

Se comprobó la importación del JSON entregado en un workflow nuevo de n8n. Los 10 nodos y sus conexiones se cargaron sin errores de importación. La copia se mantuvo sin publicar; las pruebas de ejecución están documentadas en el registro de pruebas.

### Pruebas documentadas

| Prueba | Resultado esperado |
|---|---|
| Documento válido de $320.000 con proveedor vigente | Aprobado |
| Documento válido de $1.250.000 con proveedor vigente | Pendiente |
| Documento con monto nulo | Contingencia |
| Documento válido de exactamente $500.000 | Aprobado |
| Consulta al proveedor P-429 con error de límite de solicitudes | Contingencia |

Las cinco pruebas devolvieron HTTP 200 y superaron las comprobaciones de estado documentadas en Postman. También se registró una prueba de error 500 con tres intentos de consulta antes de responder Contingencia.

## Adaptación a mi proyecto

Para Calbuco B, adaptaría el workflow para recibir por webhook el folio, proveedor y monto total del documento.
Mantendría la consulta a la API de proveedores y la validación de datos completos y proveedor vigente.
Conservaría la regla de aprobar hasta $500.000 y dejar pendientes los montos superiores para decisión de Finanzas.
Añadiría un registro persistente, control de duplicados y recordatorios diarios para los pendientes sin respuesta.
Ante errores 401 o 404, derivaría a Contingencia; ante 429 o 500, aplicaría esperas y reintentos limitados antes de derivar si el fallo persiste.
Finanzas aprobaría o rechazaría los documentos superiores al umbral; n8n validaría autor y evidencia antes de registrar la decisión, sin autorizar pagos.
Esta adaptación es un diseño propuesto; el JSON entregado corresponde al laboratorio probado y aún no incorpora el seguimiento del caso B.

## Qué no pude completar

La implementación del seguimiento específico del caso B y la validación de los ahorros mediante un piloto quedan para una etapa posterior. En este avance se presentan su diseño y evaluación económica, junto con el workflow funcional del laboratorio.

Los resultados económicos son estimaciones y no representan ahorros medidos en producción.