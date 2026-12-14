# Registro de implementación RAG y derivación humana

**Autor:** Felipe Vargas Espinoza  
**Proyecto:** Calbuco – Caso B: Seguimiento de aprobaciones pendientes  
**Actividad:** 11.9 – Conexión del agente a la base de conocimiento y derivación a humano.

## 1. Base de conocimiento

Se implementó una base de conocimiento propia mediante PostgreSQL y la extensión pgvector, utilizando cuatro documentos adaptados al proceso de seguimiento de aprobaciones pendientes:

1. Política de aprobación.
2. Procedimiento de seguimiento.
3. Validación de proveedores.
4. Tratamiento de errores.

Los cuatro documentos fueron vectorizados mediante el endpoint de embeddings del simulador Gemini del laboratorio y almacenados en la tabla `politicas_calbuco`, con 3072 dimensiones por vector.

## 2. Resultados de las pruebas

Se utilizó la consulta fuera de dominio: «¿Cómo se confecciona una torta de chocolate?».

| Parámetro | Resultado |
|---|---|
| Documento recuperado | tratamiento errores |
| ID del documento | 4 |
| Distancia euclidiana | 44.20649399497912 |
| Umbral experimental definitivo | 20 |

**Prueba 1 — Derivación humana:** con el umbral de 20, la distancia superó el límite y el workflow ejecutó correctamente la rama TRUE. El nodo de derivación registró el estado, la distancia real, el motivo, la pregunta original y el responsable de revisión.

**Prueba 2 — Ejecución del agente:** se elevó temporalmente el umbral a 100, permitiendo verificar la ejecución de la rama FALSE y del AI Agent conectado al modelo Gemini.

Finalizadas las pruebas, se restableció el umbral a 20 y se ejecutó nuevamente el workflow completo, verificando la derivación humana.

## 3. Límites de autonomía

El agente está autorizado para:

- Consultar información de la base de conocimiento.
- Consultar información externa mediante herramientas de solo lectura.
- Apoyar el seguimiento de solicitudes pendientes.
- Informar sobre procedimientos y políticas documentadas.

El agente no está autorizado para:

- Aprobar o rechazar documentos por sí mismo.
- Autorizar pagos.
- Modificar el estado de los proveedores.
- Interpretar respuestas ambiguas como decisiones definitivas.
- Inventar información que no se encuentre respaldada por las fuentes disponibles.

## 4. Reglas de derivación humana

| Condición | Responsable | Justificación |
|---|---|---|
| Distancia vectorial superior a 20 | Analista de aprobaciones | Evitar respuestas basadas en documentos potencialmente irrelevantes. |
| Proveedor suspendido o no verificable | Analista de aprobaciones | Evitar el procesamiento de documentos asociados a proveedores no habilitados. |
| Solicitud de aprobación o rechazo | Responsable autorizado de Finanzas | Mantener la responsabilidad de las decisiones en una persona autorizada. |
| Respuesta ambigua o condicionada | Analista de aprobaciones | Evitar interpretaciones incorrectas de las decisiones. |

La primera regla se implementó mediante un nodo IF y un nodo Edit Fields. Las demás corresponden a límites de negocio definidos para el agente.

La derivación del laboratorio genera un registro de revisión humana; todavía no se encuentra conectada a un canal real de notificaciones.

## 5. Alcance de la validación y limitaciones

Se verificó experimentalmente el funcionamiento de la generación de embeddings, el almacenamiento vectorial, la consulta de similitud, el enrutamiento condicional y la ejecución de ambas ramas del workflow.

El simulador del laboratorio genera vectores deterministas que no representan necesariamente el significado semántico de los documentos. Por lo tanto, las pruebas demuestran el funcionamiento técnico del mecanismo RAG y de la derivación humana, pero no garantizan la pertinencia semántica del documento recuperado ni la fidelidad de la respuesta generada por el agente.

Para una implementación productiva será necesario utilizar un modelo real de embeddings, validar la calidad de las respuestas y calibrar el umbral de distancia mediante un conjunto representativo de consultas.

El valor de 20 corresponde a un umbral experimental del laboratorio y no a un estándar universal de confianza.