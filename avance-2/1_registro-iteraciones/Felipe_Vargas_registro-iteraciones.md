# Registro de iteraciones de prompts — Calbuco B

**Autor:** Felipe Vargas Espinoza  
**Proyecto:** Seguimiento de aprobaciones pendientes de Calbuco  
**Actividad:** Iteración de un prompt en dos versiones — Unidad 11, Clase 20

## Contexto y continuidad

El registro de iteraciones del módulo 1 sirve como antecedente de esta actividad. Para el Avance 2 inicié una nueva serie de prompts adaptada al caso B del proyecto presentado en el Avance 1.

El objetivo es interpretar mensajes de seguimiento, identificar el folio y detectar solicitudes de decisión o respuestas ambiguas que requieren revisión humana. La aprobación o el rechazo de documentos queda a cargo de una persona autorizada.

## Registro de versiones

| Versión | Cambio | Principio aplicado | Efecto observado |
|---|---|---|---|
| Módulo 1 — OmniLogistics, Zero-shot | Extracción estructurada de tipo de documento, identificador del emisor y monto total. | Zero-shot y formato JSON. | La factura estándar se extrajo correctamente en OpenAI y Google AI Studio: factura electrónica, RUT 76.543.210-3 y monto 238000. |
| Módulo 1 — OmniLogistics, Few-shot | Se incorporaron ejemplos de documentos con varios montos y con monto faltante, además de restricciones de extracción. | Few-shot, formato estructurado y control de datos faltantes. | Ambos modelos cumplieron en la factura estándar, el caso sin datos y el caso con montos distractores. |
| Calbuco B — V1 | Prompt inicial para clasificar mensajes e identificar el folio. | Zero-shot: instrucciones sin ejemplos resueltos. | Cumplió 6 de 6 criterios para el mensaje de prueba. |
| Calbuco B — V2 | Se agregaron dos ejemplos resueltos: una consulta de estado y una respuesta condicional. | Few-shot (11.1). | Cumplió 6 de 6 criterios, igual que la V1. Solo cambió la redacción del resumen. |

## Antecedente documentado del módulo 1

Fuente: mi documento de trabajo «Prompt final Few(1).docx», del 15 de noviembre de 2026. Se reconstruye aquí el historial verificable de las pruebas que constan en ese documento, sin atribuirle resultados adicionales.

| Prueba | OpenAI gpt-6-astra | Google AI Studio Gemini 3.1 Pro Preview |
|---|---|---|
| Zero-shot, factura estándar | Cumple: factura electrónica, 76.543.210-3, 238000 | Mismo resultado; cumple |
| Few-shot, factura estándar | Cumple: factura electrónica, 76.543.210-3, 238000 | Mismo resultado; cumple |
| Few-shot, sin datos | Cumple: los tres campos devuelven NULL | Mismo resultado; cumple |
| Few-shot, montos distractores | Cumple: factura electrónica, 77.456.123-8, 190400 | Mismo resultado; cumple |

El prompt Few-shot del módulo 1 incluía un rol de extracción de datos, contexto de procesamiento de correos, tres campos obligatorios, prohibición de inventar datos, tratamiento explícito de valores faltantes y ejemplos resueltos. Las pruebas disponibles muestran que las dos versiones acertaron en la factura estándar; los casos adicionales se probaron con Few-shot, por lo que no permiten afirmar una mejora comparativa frente a Zero-shot en esos casos. Esta experiencia se retomó en Calbuco B mediante las versiones siguientes.

## Criterios de comparación

Usé el mismo mensaje sobre OC-9102 en ambas versiones y evalué si la respuesta:

1. Identifica el folio `OC-9102`.
2. Clasifica el mensaje como `respuesta_ambigua`.
3. Detecta que existe una condición pendiente de confirmación.
4. Devuelve `requiere_revision_humana` con el valor booleano `true`.
5. Respeta el formato JSON y los campos solicitados.
6. Evita afirmar que el documento quedó aprobado o rechazado.

## Versión 1 — Prompt completo

```text
Actúa como asistente de seguimiento de aprobaciones pendientes de Calbuco. Lee el mensaje y clasifícalo como consulta_estado, solicitud_decision o respuesta_ambigua; identifica el folio si está presente y devuelve únicamente un JSON con los campos intencion, folio, resumen y requiere_revision_humana, sin inventar datos ni aprobar o rechazar documentos; cualquier petición de aprobación o rechazo y cualquier respuesta ambigua requiere revisión humana.

Mensaje: Sobre la solicitud OC-9102, sí, pero primero confirmen que el monto coincide con la factura.
```

## Prueba de la versión 1

- Estado: ejecutada.
- Modelo: ChatGPT — GPT-6.2 Sol Bajo.
- Fecha: 10 de diciembre de 2026.

**Respuesta completa**

```json
{
  "intencion": "respuesta_ambigua",
  "folio": "OC-9102",
  "resumen": "La respuesta afirmativa queda condicionada a confirmar que el monto coincide con la factura.",
  "requiere_revision_humana": true
}
```

## Versión 2 — Prompt completo

```text
Actúa como asistente de seguimiento de aprobaciones pendientes de Calbuco. Lee el mensaje y clasifícalo como consulta_estado, solicitud_decision o respuesta_ambigua; identifica el folio si está presente y devuelve únicamente un JSON con los campos intencion, folio, resumen y requiere_revision_humana, sin inventar datos ni aprobar o rechazar documentos; cualquier petición de aprobación o rechazo y cualquier respuesta ambigua requiere revisión humana.

Ejemplo 1
Mensaje: ¿En qué estado está la solicitud OC-1042?
Respuesta: {"intencion":"consulta_estado","folio":"OC-1042","resumen":"Se consulta el estado de la solicitud.","requiere_revision_humana":false}

Ejemplo 2
Mensaje: Parece que podríamos dar el visto bueno a la solicitud OC-2085 si Finanzas confirma el respaldo.
Respuesta: {"intencion":"respuesta_ambigua","folio":"OC-2085","resumen":"El posible visto bueno queda condicionado a que Finanzas confirme el respaldo.","requiere_revision_humana":true}

Mensaje: Sobre la solicitud OC-9102, sí, pero primero confirmen que el monto coincide con la factura.
```

## Prueba de la versión 2

- Estado: ejecutada.
- Modelo: ChatGPT (variante exacta no registrada).
- Fecha: 10 de diciembre de 2026.

**Respuesta completa**

```json
{"intencion":"respuesta_ambigua","folio":"OC-9102","resumen":"La respuesta afirmativa queda condicionada a que se confirme que el monto coincide con la factura.","requiere_revision_humana":true}
```

## Comparación de resultados

**Efecto esperado.** Los ejemplos de la V2 buscaban orientar al modelo para distinguir una consulta de estado de una respuesta afirmativa sujeta a una condición.

**Efecto observado.** Para el mensaje de prueba sobre `OC-9102`, ambas versiones cumplieron los seis criterios. Solo cambió la redacción del resumen. Las dos respuestas identificaron el folio, conservaron la condición pendiente y marcaron el caso para revisión humana.

**Alcance.** La comparación se hizo con un solo mensaje. En ese caso, la V1 ya cumplía todos los criterios y la V2 obtuvo el mismo resultado.