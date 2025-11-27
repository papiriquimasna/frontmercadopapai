-- FIX V2: Usar secuencia de PostgreSQL para garantizar correlativos únicos
-- Ejecuta esto en Supabase SQL Editor

-- Eliminar trigger y función anterior
DROP TRIGGER IF EXISTS trigger_generate_correlativo ON sales_header CASCADE;
DROP FUNCTION IF EXISTS generate_correlativo CASCADE;

-- Crear secuencia para correlativos
DROP SEQUENCE IF EXISTS sales_correlativo_seq CASCADE;
CREATE SEQUENCE sales_correlativo_seq START 1;

-- Crear función que usa la secuencia
CREATE OR REPLACE FUNCTION generate_correlativo()
RETURNS TRIGGER AS $$
DECLARE
    v_date TEXT;
    v_sequence BIGINT;
    v_correlativo TEXT;
BEGIN
    -- Si ya tiene correlativo, no hacer nada
    IF NEW.correlativo IS NOT NULL THEN
        RETURN NEW;
    END IF;
    
    -- Obtener fecha actual
    v_date := TO_CHAR(NOW(), 'YYYYMMDD');
    
    -- Obtener siguiente número de la secuencia (garantiza unicidad)
    v_sequence := nextval('sales_correlativo_seq');
    
    -- Generar correlativo único
    v_correlativo := v_date || '-' || LPAD(v_sequence::TEXT, 6, '0');
    
    NEW.correlativo := v_correlativo;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Crear trigger
CREATE TRIGGER trigger_generate_correlativo
    BEFORE INSERT ON sales_header
    FOR EACH ROW
    WHEN (NEW.correlativo IS NULL)
    EXECUTE FUNCTION generate_correlativo();

-- Ajustar la secuencia al último correlativo existente
DO $$
DECLARE
    v_max_seq BIGINT;
BEGIN
    SELECT COALESCE(MAX(CAST(SUBSTRING(correlativo FROM 10) AS BIGINT)), 0)
    INTO v_max_seq
    FROM sales_header
    WHERE correlativo ~ '^\d{8}-\d+$';
    
    IF v_max_seq > 0 THEN
        PERFORM setval('sales_correlativo_seq', v_max_seq);
    END IF;
END $$;

-- Verificar
SELECT 'Correlativo con secuencia creado correctamente' as status;
SELECT 'Próximo correlativo será: ' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD(currval('sales_correlativo_seq')::TEXT, 6, '0') as ejemplo;
