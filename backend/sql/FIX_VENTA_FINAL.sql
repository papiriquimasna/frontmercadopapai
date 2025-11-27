-- FIX DEFINITIVO: Arreglar función de venta
-- Ejecuta esto en Supabase SQL Editor

DROP FUNCTION IF EXISTS fn_registrar_venta CASCADE;

CREATE OR REPLACE FUNCTION fn_registrar_venta(
    p_user_id INTEGER,
    p_payment_method TEXT,
    p_tender_amount NUMERIC,
    p_items JSONB
)
RETURNS TABLE(sale_id INTEGER, total NUMERIC, change_amount NUMERIC, correlativo TEXT, status TEXT, message TEXT) AS $$
DECLARE
    v_sale_id INTEGER;
    v_total NUMERIC := 0;
    v_change NUMERIC := 0;
    v_correlativo TEXT;
    v_item JSONB;
    v_product_name TEXT;
BEGIN
    -- Calcular total
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_total := v_total + (v_item->>'subtotal')::NUMERIC;
    END LOOP;

    -- Calcular cambio
    IF p_tender_amount IS NOT NULL THEN
        v_change := p_tender_amount - v_total;
    END IF;

    -- Insertar venta
    INSERT INTO sales_header (user_id, total, payment_method, tender_amount, change_amount, status)
    VALUES (p_user_id, v_total, p_payment_method, p_tender_amount, v_change, 'completed')
    RETURNING id, sales_header.correlativo INTO v_sale_id, v_correlativo;

    -- Insertar detalles
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        -- Obtener nombre del producto
        SELECT name INTO v_product_name FROM products WHERE id = (v_item->>'product_id')::INTEGER;
        
        INSERT INTO sales_detail (sale_id, product_id, product_name, quantity, unit_price, subtotal)
        VALUES (
            v_sale_id,
            (v_item->>'product_id')::INTEGER,
            v_product_name,
            (v_item->>'quantity')::NUMERIC,
            (v_item->>'unit_price')::NUMERIC,
            (v_item->>'subtotal')::NUMERIC
        );
        
        -- Actualizar stock
        UPDATE products SET stock = stock - (v_item->>'quantity')::NUMERIC
        WHERE id = (v_item->>'product_id')::INTEGER;
    END LOOP;

    -- Registrar movimiento de caja
    INSERT INTO cash_movements (user_id, type, amount, note)
    VALUES (p_user_id, 'ingreso', v_total, 'Venta ' || v_correlativo);

    RETURN QUERY SELECT v_sale_id, v_total, v_change, v_correlativo, 'success'::TEXT, 'Venta registrada'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- Verificar
SELECT 'Función creada correctamente' as status;
