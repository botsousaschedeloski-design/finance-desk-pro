-- Inicialização do banco Finance Desk Pro
-- Execute este script após criar o banco

-- Habilitar extensões
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Comentário: As tabelas são gerenciadas pelo Drizzle ORM
-- Este script pode conter funções, views ou dados iniciais

-- Exemplo: função para calcular idade operacional
CREATE OR REPLACE FUNCTION dias_uteis(data_inicio DATE, data_fim DATE)
RETURNS INTEGER AS $$
DECLARE
  dias INTEGER := 0;
  data_atual DATE := data_inicio;
BEGIN
  WHILE data_atual <= data_fim LOOP
    -- Considera apenas dias úteis (Seg-Sex)
    IF EXTRACT(ISODOW FROM data_atual) BETWEEN 1 AND 5 THEN
      dias := dias + 1;
    END IF;
    data_atual := data_atual + 1;
  END LOOP;
  RETURN dias;
END;
$$ LANGUAGE plpgsql IMMUTABLE;