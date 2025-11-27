-- =====================================================
-- SCRIPT 004: TRIGGERS
-- Automatización de procesos
-- =====================================================

-- ========================================
-- TRIGGER 1: Generar Correlativo de Venta
-- ========================================
CREATE OR REPLACE FUNCTION fn_generar_correlativo()
RETURNS TRIGGER AS $$
DECLARE
    v_year TEXT;
    v_month TEXT;
    v_sequence INT;
    v_correlativo TEXT;
BEGIN
    -- Obtener año y mes actual
    v_year := TO_CHAR(NOW(), 'YYYY');
    v_month := TO_CHAR(NOW(), 'MM');
    
    -- Obtener el siguiente número de secuencia para este mes
    SELECT COALESCE(MAX(
        CASE 
            WHEN correlativo ~ '^V-[0-9]{4}-[0-9]{2}-[0-9]+$' 
            THEN CAST(SPLIT_PART(correlativo, '-', 4) AS INTEGER)
            ELSE 0
        END
    ), 0) + 1
    INTO v_sequence
    FROM public.sales_header
    WHERE TO_CHAR(created_at, 'YYYY-MM') = v_year || '-' || v_month;
    
    -- Generar correlativo: V-YYYY-MM-NNNN
    v_correlativo := 'V-' || v_year || '-' || v_month || '-' || LPAD(v_sequence::TEXT, 4, '0');
    
    NEW.correlativo := v_correlativo;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger
DROP TRIGGER IF EXISTS trigger_generar_correlativo ON public.sales_header;
CREATE TRIGGER trigger_generar_correlativo
    BEFORE INSERT ON public.sales_header
    FOR EACH ROW
    WHEN (NEW.correlativo IS NULL)
    EXECUTE FUNCTION fn_generar_correlativo();

-- ========================================
-- TRIGGER 2: Validar Stock Antes de Venta
-- ========================================
CREATE OR REPLACE FUNCTION fn_validar_stock_venta()
RETURNS TRIGGER AS $$
DECLARE
    v_stock_actual NUMERIC;
    v_product_name TEXT;
BEGIN
    -- Obtener stock actual del producto
    SELECT stock, name INTO v_stock_actual, v_product_name
    FROM public.products
    WHERE id = NEW.product_id;
    
    -- Validar que hay stock suficiente
    IF v_stock_actual < NEW.quantity THEN
        RAISE EXCEPTION 'Stock insuficiente para producto "%" (Disponible: %, Solicitado: %)', 
            v_product_name, v_stock_actual, NEW.quantity;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger
DROP TRIGGER IF EXISTS trigger_validar_stock ON public.sales_detail;
CREATE TRIGGER trigger_validar_stock
    BEFORE INSERT ON public.sales_detail
    FOR EACH ROW
    EXECUTE FUNCTION fn_validar_stock_venta();

-- ========================================
-- TRIGGER 3: Actualizar Stock Automáticamente
-- ========================================
CREATE OR REPLACE FUNCTION fn_actualizar_stock()
RETURNS TRIGGER AS $$
BEGIN
    -- Reducir stock del producto
    UPDATE public.products
    SET stock = stock - NEW.quantity,
        updated_at = NOW()
    WHERE id = NEW.product_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger (se ejecuta después de validar stock)
DROP TRIGGER IF EXISTS trigger_actualizar_stock ON public.sales_detail;
CREATE TRIGGER trigger_actualizar_stock
    AFTER INSERT ON public.sales_detail
    FOR EACH ROW
    EXECUTE FUNCTION fn_actualizar_stock();

-- ========================================
-- TRIGGER 4: Alertas de Stock Bajo
-- ========================================
CREATE TABLE IF NOT EXISTS public.stock_alerts (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT REFERENCES public.products(id) ON DELETE CASCADE,
    product_name TEXT NOT NULL,
    current_stock NUMERIC(10,3),
    min_stock NUMERIC(10,3),
    alert_date TIMESTAMPTZ DEFAULT NOW(),
    is_resolved BOOLEAN DEFAULT false
);

CREATE OR REPLACE FUNCTION fn_alerta_stock_bajo()
RETURNS TRIGGER AS $$
BEGIN
    -- Si el stock nuevo es menor o igual al mínimo, crear alerta
    IF NEW.stock <= NEW.min_stock AND NEW.is_active = true THEN
        -- Verificar si ya existe una alerta no resuelta
        IF NOT EXISTS (
            SELECT 1 FROM public.stock_alerts 
            WHERE product_id = NEW.id AND is_resolved = false
        ) THEN
            INSERT INTO public.stock_alerts (product_id, product_name, current_stock, min_stock)
            VALUES (NEW.id, NEW.name, NEW.stock, NEW.min_stock);
        ELSE
            -- Actualizar la alerta existente
            UPDATE public.stock_alerts
            SET current_stock = NEW.stock,
                alert_date = NOW()
            WHERE product_id = NEW.id AND is_resolved = false;
        END IF;
    ELSIF NEW.stock > NEW.min_stock THEN
        -- Si el stock se recupera, marcar alertas como resueltas
        UPDATE public.stock_alerts
        SET is_resolved = true
        WHERE product_id = NEW.id AND is_resolved = false;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger
DROP TRIGGER IF EXISTS trigger_alerta_stock ON public.products;
CREATE TRIGGER trigger_alerta_stock
    AFTER UPDATE OF stock ON public.products
    FOR EACH ROW
    EXECUTE FUNCTION fn_alerta_stock_bajo();

-- ========================================
-- TRIGGER 5: Auditoría de Cambios en Productos
-- ========================================
CREATE TABLE IF NOT EXISTS public.product_audit (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT,
    action TEXT NOT NULL,
    old_data JSONB,
    new_data JSONB,
    changed_by UUID,
    changed_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION fn_auditar_productos()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO public.product_audit (product_id, action, old_data, new_data)
        VALUES (
            NEW.id,
            'UPDATE',
            row_to_json(OLD)::JSONB,
            row_to_json(NEW)::JSONB
        );
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO public.product_audit (product_id, action, old_data)
        VALUES (
            OLD.id,
            'DELETE',
            row_to_json(OLD)::JSONB
        );
        RETURN OLD;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger
DROP TRIGGER IF EXISTS trigger_audit_products ON public.products;
CREATE TRIGGER trigger_audit_products
    AFTER UPDATE OR DELETE ON public.products
    FOR EACH ROW
    EXECUTE FUNCTION fn_auditar_productos();

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE 'Triggers creados exitosamente';
END $$;
