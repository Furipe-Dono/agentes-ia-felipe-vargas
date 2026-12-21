# Confiabilidad y pruebas

El [registro de pruebas](../01_diagnostico-diseno/Felipe_Vargas_Backlog_y_Pruebas_Calbuco_Final.xlsx) contiene las entradas, los resultados esperados y obtenidos, y el estado de revalidación. Las capturas están en [evidencias](../04_transferencia/evidencias/).

| Caso | Resultado documentado | Evidencia |
|---|---|---|
| F05 · Límite | Orden en el límite de monto registrada como Aprobada. | [F05](../04_transferencia/evidencias/F05%20%283%29/F05_02_JSON_Aprobado_Guardado.png)
| F06 · Regla de negocio | Proveedor suspendido derivado a contingencia. | [F06](../04_transferencia/evidencias/F06%20%285%29/F06_02_JSON_Contingencia_Guardada.png)
| F07 · Datos | Orden sin monto registrada en Contingencia con monto nulo. | [F07](../04_transferencia/evidencias/F07%20%283%29/F07_02_JSON_Monto_Ausente.png)
| F08 · Integración | Falla en la consulta al proveedor y respuesta de contingencia. | [F08](../04_transferencia/evidencias/F08%20%282%29/F08_02_JSON_Falla_Consulta.png)
| F14 · Umbral | La prueba del caso 02 con umbral 20 activó la rama de revisión humana. | [F14](../04_transferencia/evidencias/F14%20%286%29/F14_07_Caso02_Umbral20_Derivacion_Humana.png)
| F15 · Punta a punta | Recepción persistió la OC-CORE-019 y Seguimiento recuperó el mismo folio como Pendiente. La consulta pública se revalidó con HTTP 200. | [F15](../04_transferencia/evidencias/F15%20%282%29/F15_02_postman_seguimiento_pendiente_OC-CORE-019.png)
| F16 · Duplicados | Primer envío Aprobado, segundo envío HTTP 200 con estado Duplicado y una sola fila original por $500.000. | [F16](../04_transferencia/evidencias/F16%20%283%29/) |
| F17 · Autenticación de Seguimiento | Con X-Calbuco-Key: HTTP 200 y Pendiente. Sin la cabecera: HTTP 403 y sin datos de la orden. | [F17](../04_transferencia/evidencias/F17%20%282%29/) |
| E02 · HTTP 500 simulado | OC-CORE-020 (P-500) quedó en Contingencia tras dos reintentos. Una nueva solicitud, OC-CORE-021 (P-101), se procesó correctamente y quedó en estado Aprobado. | [E02](../04_transferencia/evidencias/E02%20%285%29/E02_03_Logs_API_Tres_Intentos.png) · [n8n P-101](../04_transferencia/evidencias/E02%20%285%29/E02_04_n8n_Proveedor_Vigente_P101.png) · [Postman OC-CORE-021](../04_transferencia/evidencias/E02%20%285%29/E02_05_Postman_OC-CORE-021_Aprobado.png)

Los logs de la OC-CORE-020 muestran tres consultas a P-500 con aproximadamente un segundo entre ellas: un intento inicial y dos reintentos. La API devolvió HTTP 500 y Recepción respondió HTTP 200 con estado `Contingencia`.

En una ejecución posterior, n8n consultó a P-101 por la rama `Success` y obtuvo `vigente`. Postman recibió HTTP 200 OK para la OC-CORE-021 por $100.000, con estado `Aprobado`. Quedó verificado el procesamiento de una nueva solicitud con la API respondiendo correctamente. La recuperación automática durante un reintento de la misma ejecución queda por verificar.
