-- Proyecto: Calbuco - Caso B
-- Autor: Felipe Vargas Espinoza
-- Consulta dinámica ejecutada desde n8n.
-- El vector se obtiene del nodo HTTP Request.
-- Esta consulta se ejecuta desde el nodo Postgres de n8n.
-- Para ejecutarla directamente en PostgreSQL, se debe
-- reemplazar la expresión de n8n por el vector numérico
-- de 3072 dimensiones generado para la pregunta.

SELECT
    id,
    titulo,
    texto,
    embedding <-> '{{ JSON.stringify($json.embedding.values) }}'::vector
        AS distancia
FROM politicas_calbuco
ORDER BY distancia ASC
LIMIT 1;

-- Resultado observado en n8n:
-- Pregunta: ¿Cómo se confecciona una torta de chocolate?
-- ID: 4
-- Título: tratamiento errores
-- Distancia: 44.20649399497912
-- Umbral de derivación: 20
-- Resultado: derivado a revisión humana.