-- =====================================================
-- FIX: Corregir error "created_at is ambiguous"
-- Ejecutar este script en Supabase SQL Editor
-- =====================================================

-- ========================================
-- FUNCIÓN 5: Dashboard de Caja (CORREGIDA)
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
    -- Total vendido (con alias sh para sales_header)
    SELECT COALESCE(SUM(sh.total), 0), COUNT(*)
    INTO v_total_vendido, v_numero_ventas
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date
      AND sh.status = 'completed';

    -- Por método de pago (con alias sh)
    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_efectivo
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date 
      AND sh.payment_method = 'efectivo' 
      AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_yape
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date 
      AND sh.payment_method = 'yape' 
      AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_plin
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date 
      AND sh.payment_method = 'plin' 
      AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_tarjeta
    FROM public.sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date 
      AND sh.payment_method = 'tarjeta' 
      AND sh.status = 'completed';

    -- Movimientos de caja (con alias cm para cash_movements)
    SELECT COALESCE(SUM(cm.amount), 0) INTO v_apertura
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id 
      AND DATE(cm.created_at) = p_date 
      AND cm.type = 'apertura';

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_ingresos
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id 
      AND DATE(cm.created_at) = p_date 
      AND cm.type = 'ingreso';

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_salidas
    FROM public.cash_movements cm
    WHERE cm.user_id = p_user_id 
      AND DATE(cm.created_at) = p_date 
      AND cm.type = 'salida';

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

-- ========================================
-- FUNCIÓN 4: Cerrar Caja (CORREGIDA)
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

    -- Calcular monto esperado (con alias cm)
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

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE '✅ Funciones corregidas exitosamente';
    RAISE NOTICE '🔧 fn_obtener_dashboard_caja - Error "created_at is ambiguous" resuelto';
    RAISE NOTICE '🔧 fn_cerrar_caja - Error "created_at is ambiguous" resuelto';
END $$;
