BEGIN;

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS public.documentos (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tipo text NOT NULL,
    proveedor text NOT NULL,
    folio text NOT NULL,
    monto_total numeric,
    proveedor_estado text,
    estado text NOT NULL,
    motivo text,
    fecha_recepcion timestamptz NOT NULL DEFAULT now(),
    fecha_aviso timestamptz,
    fecha_respuesta timestamptz
);

CREATE UNIQUE INDEX IF NOT EXISTS documentos_tipo_proveedor_folio_ux
    ON public.documentos (tipo, proveedor, folio);

CREATE TABLE IF NOT EXISTS public.politicas_calbuco (
    id integer PRIMARY KEY,
    titulo text NOT NULL,
    texto text NOT NULL,
    embedding vector(3072) NOT NULL
);

COMMIT;
