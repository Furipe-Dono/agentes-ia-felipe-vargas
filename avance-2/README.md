# Avance 2: Felipe Vargas Espinoza

**Proyecto:** Calbuco – Caso B: Seguimiento de aprobaciones pendientes  
**Módulo 2:** Construcción e integración de agentes de inteligencia artificial.

## Mi agente

El agente está diseñado para apoyar a la analista de aprobaciones de Calbuco mediante consultas a fuentes externas, recuperación de información sobre políticas y procedimientos internos, y derivación de casos que requieren intervención humana.

Su finalidad es facilitar el seguimiento de solicitudes pendientes sin sustituir las decisiones que corresponden a personas autorizadas.

## Contenido de la entrega

### 1. Registro de iteraciones de prompts

Carpeta: `1_registro-iteraciones`

Archivo principal: `Felipe_Vargas_registro-iteraciones.md`

Se documentan dos versiones del prompt de clasificación de mensajes relacionados con aprobaciones pendientes:

- V1: estrategia Zero-shot.
- V2: estrategia Few-shot.

Se compararon ambas versiones utilizando una misma entrada de prueba y se registraron los resultados observados. La versión más reciente corresponde a V2. Las pruebas de estas dos versiones se realizaron en ChatGPT; la integración del agente se verificó con el simulador Gemini. El registro incluye el antecedente verificable de OmniLogistics del módulo 1.

### 2. Agente con herramienta externa

Carpeta: `2_agente-herramienta`

Archivo principal: `Felipe_Vargas_AgenteAvance2.json`

El agente utiliza un modelo Gemini conectado al simulador del laboratorio y una herramienta propia denominada `consultar_estado_proveedor`.

La herramienta realiza una consulta HTTP GET al maestro de proveedores de la API del laboratorio. Durante la prueba se consultó el proveedor P-103 y se obtuvo el siguiente resultado:

- Código: P-103.
- Nombre: Insumos Norte.
- Estado: suspendido.

Se adjunta evidencia de la ejecución efectiva de la herramienta y de los datos recuperados.

La invocación se verificó mediante el marcador de prueba del laboratorio, posteriormente retirado del prompt definitivo. La capacidad del modelo para decidir autónomamente cuándo invocar la herramienta queda pendiente de validación con un modelo real.

### 3. Base de conocimiento propia

Carpeta: `3_base-conocimiento`

Se implementó una base de conocimiento vectorial mediante PostgreSQL y pgvector, utilizando cuatro documentos adaptados al Caso B:

1. Política de aprobación.
2. Procedimiento de seguimiento.
3. Validación de proveedores.
4. Tratamiento de errores.

Se generaron embeddings de 3072 dimensiones mediante el endpoint del simulador Gemini y se almacenaron en la tabla `politicas_calbuco`.

La consulta vectorial utiliza distancia euclidiana para recuperar el documento más cercano.

**Pregunta de prueba:** ¿Cómo se confecciona una torta de chocolate?

**Resultado observado:**

- Documento recuperado: tratamiento errores.
- ID: 4.
- Distancia: 44.20649399497912.

Se incluyen los documentos originales, los scripts SQL de creación, carga y consulta, junto con las evidencias de ejecución.

### 4. Derivación humana y límites de autonomía

Carpeta: `4_derivacion-humano`

Archivo principal: `Felipe_Vargas_Registro_RAG.md`

Se implementó una condición mediante un nodo IF:

- Distancia mayor que 20: derivación a revisión humana.
- Distancia menor o igual a 20: continuación hacia el AI Agent.

La condición protege al proceso frente a respuestas basadas en documentos potencialmente irrelevantes.

Se verificaron ambas ramas mediante ejecuciones reales del workflow. Para comprobar la rama del agente se utilizó temporalmente un umbral de 100 y, al finalizar, se restableció el valor experimental de 20.

El agente no está autorizado para aprobar o rechazar solicitudes, autorizar pagos ni modificar el estado de proveedores.

## Workflow integrado

Archivo: `Felipe_Vargas_AgenteAvance2.json`

El workflow integra en un único flujo:

- Disparador manual.
- Preparación de la pregunta.
- Generación dinámica del embedding.
- Consulta de similitud contra PostgreSQL y pgvector.
- Evaluación de la distancia mediante un nodo IF.
- Registro de derivación a revisión humana.
- AI Agent con contexto recuperado.
- Modelo Google Gemini.
- Code Tool de consulta externa de proveedores.

## Configuración del entorno

La implementación utiliza el laboratorio local mediante Docker Compose y n8n.

El workflow integrado fue exportado e importado exitosamente en un nuevo workflow de la instancia local de n8n, verificando que se conservaran los nueve nodos y sus conexiones. No se realizó una prueba en una instalación independiente de n8n.

**Credenciales necesarias:**

| Credencial | Configuración |
|---|---|
| Gemini Lab Calbuco | Simulador Gemini del laboratorio, host `http://api-lab:8080/gemini-sim`. |
| PostgreSQL Vector Calbuco | Host `pgvector`, puerto 5432, base de datos `calbuco`, usuario `calbuco`. |

Las contraseñas necesarias deben configurarse localmente. Las claves del simulador corresponden exclusivamente al entorno de laboratorio.

Para reconstruir la base de conocimiento, ejecutar primero `crear_tabla.sql` y posteriormente `carga_documentos.sql`.

## Qué no pude completar

Las cuatro dimensiones funcionales del Avance 2 fueron implementadas y probadas en el laboratorio.

No se validó la calidad semántica de los embeddings, la selección autónoma de herramientas ni la fidelidad de las respuestas mediante un modelo real, debido al alcance del simulador utilizado.

La derivación humana genera un registro con los datos del caso, pero todavía no incorpora un canal real de notificaciones.

Estas limitaciones corresponden a la transición desde el prototipo de laboratorio hacia una implementación productiva.

## Conclusión

El Avance 2 permite incorporar capacidades de inteligencia artificial al proceso diseñado en el Avance 1, manteniendo las reglas de negocio, los límites de autonomía y la intervención humana en decisiones críticas.

Las pruebas realizadas demuestran el funcionamiento técnico de la integración entre el agente, las herramientas externas, la base de conocimiento vectorial y la derivación humana.