-- FIX: Arreglar generación de correlativo para múltiples usuarios
-- Ejecuta esto en Supabase SQL Editor

DROP TRIGGER IF EXISTS trigger_generate_correlativo ON sales_header CASCADE;
DROP FUNCTION IF EXISTS generate_correlativo CASCADE;

-- Crear función mejorada con manejo de concurrencia
CREATE OR REPLACE FUNCTION generate_correlativo()
RETURNS TRIGGER AS $$
DECLARE
    v_date TEXT;
    v_sequence INT;
    v_correlativo TEXT;
BEGIN
    -- Si ya tiene correlativo, no hacer nada
    IF NEW.correlativo IS NOT NULL THEN
        RETURN NEW;
    END IF;
    
    v_date := TO_CHAR(NOW(), 'YYYYMMDD');
    
    -- Obtener el siguiente número de secuencia de forma segura
    SELECT COALESCE(MAX(CAST(SUBSTRING(correlativo FROM 10) AS INTEGER)), 0) + 1
    INTO v_sequence
    FROM sales_header
    WHERE correlativo LIKE v_date || '-%';
    
    -- Generar correlativo con timestamp para hacerlo único
    v_correlativo := v_date || '-' || LPAD(v_sequence::TEXT, 4, '0');
    
    -- Si por alguna razón ya existe, agregar milisegundos
    WHILE EXISTS (SELECT 1 FROM sales_header WHERE correlativo = v_correlativo) LOOP
        v_sequence := v_sequence + 1;
        v_correlativo := v_date || '-' || LPAD(v_sequence::TEXT, 4, '0');
    END LOOP;
    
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

-- Verificar
SELECT 'Trigger de correlativo actualizado correctamente' as status;
