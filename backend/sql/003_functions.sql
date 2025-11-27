-- =====================================================
-- SCRIPT 003: FUNCIONES POSTGRESQL
-- Lógica de negocio centralizada
-- =====================================================

-- ========================================
-- FUNCIÓN 1: Registrar Venta Completa
-- ========================================
CREATE OR REPLACE FUNCTION fn_registrar_venta(
    p_user_id UUID,
    p_payment_method TEXT,
    p_tender_amount NUMERIC,
    p_items JSONB
)
RETURNS TABLE(
    sale_id BIGINT,
    total NUMERIC,
    change_amount NUMERIC,
    correlativo TEXT,
    status TEXT,
    message TEXT
) AS $$
DECLARE
    v_sale_id BIGINT;
    v_total NUMERIC := 0;
    v_change NUMERIC := 0;
    v_correlativo TEXT;
    v_item JSONB;
    v_product_stock NUMERIC;
    v_product_name TEXT;
BEGIN
    -- Validar que el usuario existe y está activo
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = p_user_id AND is_active = true) THEN
        RETURN QUERY SELECT NULL::BIGINT, 0::NUMERIC, 0::NUMERIC, ''::TEXT, 'error'::TEXT, 'Usuario no válido o inactivo'::TEXT;
        RETURN;
    END IF;

    -- Validar que hay items
    IF jsonb_array_length(p_items) = 0 THEN
        RETURN QUERY SELECT NULL::BIGINT, 0::NUMERIC, 0::NUMERIC, ''::TEXT, 'error'::TEXT, 'No hay productos en la venta'::TEXT;
        RETURN;
    END IF;

    -- Calcular total
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_total := v_total + (v_item->>'subtotal')::NUMERIC;
    END LOOP;

    -- Calcular cambio
    IF p_tender_amount IS NOT NULL THEN
        v_change := p_tender_amount - v_total;
        IF v_change < 0 THEN
            RETURN QUERY SELECT NULL::BIGINT, v_total, 0::NUMERIC, ''::TEXT, 'error'::TEXT, 'Monto entregado insuficiente'::TEXT;
            RETURN;
        END IF;
    END IF;

    -- Generar correlativo (se hará con trigger)
    -- Insertar cabecera de venta
    INSERT INTO public.sales_header (user_id, total, payment_method, tender_amount, change_amount, status)
    VALUES (p_user_id, v_total, p_payment_method, p_tender_amount, v_change, 'completed')
    RETURNING id, correlativo INTO v_sale_id, v_correlativo;

    -- Insertar detalles y actualizar stock
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        -- Obtener nombre y stock del producto
        SELECT name, stock INTO v_product_name, v_product_stock
        FROM public.products
        WHERE id = (v_item->>'product_id')::BIGINT;

        -- Validar stock suficiente
        IF v_product_stock < (v_item->>'quantity')::NUMERIC THEN
            -- Rollback implícito por el error
            RAISE EXCEPTION 'Stock insuficiente para producto: %', v_product_name;
        END IF;

        -- Insertar detalle
        INSERT INTO public.sales_detail (
            sale_id, 
            product_id, 
            product_name,
            quantity, 
            unit_price, 
            subtotal
        ) VALUES (
            v_sale_id,
            (v_item->>'product_id')::BIGINT,
            v_product_name,
            (v_item->>'quantity')::NUMERIC,
            (v_item->>'unit_price')::NUMERIC,
            (v_item->>'subtotal')::NUMERIC
        );

        -- Actualizar stock (también se puede hacer con trigger)
        UPDATE public.products
        SET stock = stock - (v_item->>'quantity')::NUMERIC
        WHERE id = (v_item->>'product_id')::BIGINT;
    END LOOP;

    -- Registrar movimiento de caja (ingreso)
    INSERT INTO public.cash_movements (user_id, type, amount, note, reference_sale_id)
    VALUES (p_user_id, 'ingreso', v_total, 'Venta ' || v_correlativo, v_sale_id);

    -- Retornar resultado exitoso
    RETURN QUERY SELECT v_sale_id, v_total, v_change, v_correlativo, 'success'::TEXT, 'Venta registrada exitosamente'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- FUNCIÓN 2: Validar Apertura de Caja
-- ========================================
CREATE OR REPLACE FUNCTION fn_validar_apertura_caja(p_user_id UUID)
RETURNS TABLE(
    has_open_session BOOLEAN,
    session_id BIGINT,
    opening_amount NUMERIC,
    opened_at TIMESTAMPTZ,
    message TEXT
) AS $$
DECLARE
    v_session RECORD;
BEGIN
    -- Buscar sesión abierta del usuario
    SELECT * INTO v_session
    FROM public.cash_sessions
    WHERE user_id = p_user_id 
      AND status = 'open'
      AND DATE(opened_at) = CURRENT_DATE
    ORDER BY opened_at DESC
    LIMIT 1;

    IF FOUND THEN
        RETURN QUERY SELECT 
            true, 
            v_session.id, 
            v_session.opening_amount, 
            v_session.opened_at,
            'Caja abierta'::TEXT;
    ELSE
        RETURN QUERY SELECT 
            false, 
            NULL::BIGINT, 
            0::NUMERIC, 
            NULL::TIMESTAMPTZ,
            'No hay caja abierta'::TEXT;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- FUNCIÓN 3: Abrir Caja
-- ========================================
CREATE OR REPLACE FUNCTION fn_abrir_caja(
    p_user_id UUID,
    p_opening_amount NUMERIC,
    p_note TEXT DEFAULT NULL
)
RETURNS TABLE(
    session_id BIGINT,
    status TEXT,
    message TEXT
) AS $$
DECLARE
    v_session_id BIGINT;
    v_has_open BOOLEAN;
BEGIN
    -- Verificar si ya tiene caja abierta
    SELECT has_open_session INTO v_has_open
    FROM fn_validar_apertura_caja(p_user_id);

    IF v_has_open THEN
        RETURN QUERY SELECT NULL::BIGINT, 'error'::TEXT, 'Ya existe una caja abierta'::TEXT;
        RETURN;
    END IF;

    -- Crear nueva sesión
    INSERT INTO public.cash_sessions (user_id, opening_amount, status, notes)
    VALUES (p_user_id, p_opening_amount, 'open', p_note)
    RETURNING id INTO v_session_id;

    -- Registrar movimiento de apertura
    INSERT INTO public.cash_movements (user_id, type, amount, note)
    VALUES (p_user_id, 'apertura', p_opening_amount, COALESCE(p_note, 'Apertura de caja'));

    RETURN QUERY SELECT v_session_id, 'success'::TEXT, 'Caja abierta exitosamente'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- FUNCIÓN 4: Cerrar Caja
-- ========================================
CREATE OR REPLACE FUNCTION fn_cerrar_caja(
    p_user_id UUID,
    p_closing_amount NUMERIC,
    p_note TEXT DEFAULT NULL
)
RETURNS TABLE(
    session_id BIGINT,
    expected_amount NUMERIC,
    difference NUMERIC,
    status TEXT,
    message TEXT
) AS $$
DECLARE
    v_session_id BIGINT;
    v_opening_amount NUMERIC;
    v_expected_amount NUMERIC;
    v_difference NUMERIC;
    v_total_ingresos NUMERIC;
    v_total_salidas NUMERIC;
BEGIN
    -- Obtener sesión abierta
    SELECT id, opening_amount INTO v_session_id, v_opening_amount
    FROM public.cash_sessions
    WHERE user_id = p_user_id AND status = 'open'
    ORDER BY opened_at DESC
    LIMIT 1;

    IF v_session_id IS NULL THEN
        RETURN QUERY SELECT NULL::BIGINT, 0::NUMERIC, 0::NUMERIC, 'error'::TEXT, 'No hay caja abierta'::TEXT;
        RETURN;
    END IF;

    -- Calcular monto esperado
    SELECT COALESCE(SUM(cm.amount), 0) INTO v_total_ingresos
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id 
      AND cm.type IN ('ingreso', 'apertura')
      AND DATE(cm.created_at) = CURRENT_DATE;

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_total_salidas
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id 
      AND cm.type = 'salida'
      AND DATE(cm.created_at) = CURRENT_DATE;

    v_expected_amount := v_total_ingresos - v_total_salidas;
    v_difference := p_closing_amount - v_expected_amount;

    -- Actualizar sesión
    UPDATE public.cash_sessions
    SET 
        closing_amount = p_closing_amount,
        expected_amount = v_expected_amount,
        difference = v_difference,
        status = 'closed',
        closed_at = NOW(),
        notes = COALESCE(notes || ' | ' || p_note, p_note)
    WHERE id = v_session_id;

    -- Registrar movimiento de cierre
    INSERT INTO public.cash_movements (user_id, type, amount, note)
    VALUES (p_user_id, 'cierre', p_closing_amount, COALESCE(p_note, 'Cierre de caja'));

    RETURN QUERY SELECT v_session_id, v_expected_amount, v_difference, 'success'::TEXT, 'Caja cerrada exitosamente'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- FUNCIÓN 5: Dashboard de Caja
-- ========================================
CREATE OR REPLACE FUNCTION fn_obtener_dashboard_caja(p_user_id UUID, p_date DATE DEFAULT CURRENT_DATE)
RETURNS TABLE(
    total_vendido NUMERIC,
    total_efectivo NUMERIC,
    total_yape NUMERIC,
    total_plin NUMERIC,
    total_tarjeta NUMERIC,
    numero_ventas BIGINT,
    apertura_caja NUMERIC,
    total_ingresos NUMERIC,
    total_salidas NUMERIC,
    saldo_actual NUMERIC,
    tiene_caja_abierta BOOLEAN
) AS $$
DECLARE
    v_total_vendido NUMERIC;
    v_total_efectivo NUMERIC;
    v_total_yape NUMERIC;
    v_total_plin NUMERIC;
    v_total_tarjeta NUMERIC;
    v_numero_ventas BIGINT;
    v_apertura NUMERIC;
    v_ingresos NUMERIC;
    v_salidas NUMERIC;
    v_saldo NUMERIC;
    v_tiene_caja_abierta BOOLEAN;
BEGIN
    -- Total vendido
    SELECT COALESCE(SUM(sh.total), 0), COUNT(*)
    INTO v_total_vendido, v_numero_ventas
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date
      AND sh.status = 'completed';

    -- Por método de pago
    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_efectivo
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'efectivo' AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_yape
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'yape' AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_plin
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'plin' AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_tarjeta
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'tarjeta' AND sh.status = 'completed';

    -- Movimientos de caja
    SELECT COALESCE(SUM(cm.amount), 0) INTO v_apertura
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id AND DATE(cm.created_at) = p_date AND cm.type = 'apertura';

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_ingresos
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id AND DATE(cm.created_at) = p_date AND cm.type = 'ingreso';

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_salidas
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id AND DATE(cm.created_at) = p_date AND cm.type = 'salida';

    v_saldo := v_apertura + v_ingresos - v_salidas;

    -- Verificar si tiene caja abierta
    SELECT has_open_session INTO v_tiene_caja_abierta
    FROM fn_validar_apertura_caja(p_user_id);

    RETURN QUERY SELECT 
        v_total_vendido,
        v_total_efectivo,
        v_total_yape,
        v_total_plin,
        v_total_tarjeta,
        v_numero_ventas,
        v_apertura,
        v_ingresos,
        v_salidas,
        v_saldo,
        v_tiene_caja_abierta;
END;
$$ LANGUAGE plpgsql;

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE 'Funciones creadas exitosamente';
END $$;
