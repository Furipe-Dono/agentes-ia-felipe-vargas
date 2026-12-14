CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS politicas_calbuco (
    id INT PRIMARY KEY,
    titulo TEXT NOT NULL,
    texto TEXT NOT NULL,
    embedding VECTOR(3072) NOT NULL
);