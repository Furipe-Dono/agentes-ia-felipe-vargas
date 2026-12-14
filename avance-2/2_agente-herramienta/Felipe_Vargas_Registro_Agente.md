
# Registro de ejecución del agente — Calbuco B

**Autor:** Felipe Vargas Espinoza
**Actividad:** 11.6 — Agente con herramienta externa
**Fecha:** 12 de diciembre de 2026

## Objetivo

Verificar la vigencia de proveedores durante el seguimiento de aprobaciones pendientes de Calbuco.

## Configuración

- Plataforma: n8n.
- Modelo: Gemini Lab (simulador).
- Herramienta: consultar_estado_proveedor.
- Método HTTP: GET.
- Servicio externo: API del laboratorio Calbuco.
- Proveedor consultado: P-103.

## Resultado obtenido

La ejecución del workflow fue exitosa. El agente invocó la herramienta, que realizó una consulta HTTP a la API del laboratorio y recuperó los siguientes datos:

- Código: P-103.
- Nombre: Insumos Norte.
- Estado: suspendido.

## Interpretación y límites

El estado suspendido del proveedor requiere derivación a revisión humana conforme a las reglas del proyecto Calbuco B.

Mediante el marcador de prueba del laboratorio confirmé que la conexión entre agente, modelo, herramienta y API funciona de punta a punta.

La capacidad de un modelo real para decidir autónomamente cuándo invocar la herramienta queda pendiente de validación.

## Evidencias

- 01_Ejecucion_Agente.png
- 02_Resultado_Herramienta.png
