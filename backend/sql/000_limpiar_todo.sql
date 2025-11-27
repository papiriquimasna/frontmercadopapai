-- =====================================================
-- SCRIPT 000: LIMPIAR TODO
-- Elimina todas las tablas, funciones, triggers y datos
-- =====================================================

-- Desactivar RLS temporalmente
ALTER TABLE IF EXISTS public.sales_header DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.sales_detail DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.cash_movements DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.cash_sessions DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.products DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.categories DISABLE ROW LEVEL SECURITY;

-- Eliminar políticas RLS
DROP POLICY IF EXISTS "Cajeros ven sus ventas" ON public.sales_header;
DROP POLICY IF EXISTS "Cajeros insertan sus ventas" ON public.sales_header;
DROP POLICY IF EXISTS "Solo admin actualiza ventas" ON public.sales_header;
DROP POLICY IF EXISTS "Solo admin elimina ventas" ON public.sales_header;
DROP POLICY IF EXISTS "Ver detalles de ventas propias" ON public.sales_detail;
DROP POLICY IF EXISTS "Insertar detalles en ventas propias" ON public.sales_detail;
DROP POLICY IF EXISTS "Cajeros ven sus movimientos" ON public.cash_movements;
DROP POLICY IF EXISTS "Cajeros insertan sus movimientos" ON public.cash_movements;
DROP POLICY IF EXISTS "Solo admin modifica movimientos" ON public.cash_movements;
DROP POLICY IF EXISTS "Cajeros ven sus sesiones" ON public.cash_sessions;
DROP POLICY IF EXISTS "Cajeros crean sus sesiones" ON public.cash_sessions;
DROP POLICY IF EXISTS "Cajeros actualizan sus sesiones" ON public.cash_sessions;
DROP POLICY IF EXISTS "Todos ven productos activos" ON public.products;
DROP POLICY IF EXISTS "Solo admin crea productos" ON public.products;
DROP POLICY IF EXISTS "Solo admin actualiza productos" ON public.products;
DROP POLICY IF EXISTS "Solo admin elimina productos" ON public.products;
DROP POLICY IF EXISTS "Todos ven categorías" ON public.categories;
DROP POLICY IF EXISTS "Solo admin modifica categorías" ON public.categories;

-- Eliminar triggers
DROP TRIGGER IF EXISTS trigger_generar_correlativo ON public.sales_header;
DROP TRIGGER IF EXISTS trigger_validar_stock ON public.sales_detail;
DROP TRIGGER IF EXISTS trigger_actualizar_stock ON public.sales_detail;
DROP TRIGGER IF EXISTS trigger_alerta_stock ON public.products;
DROP TRIGGER IF EXISTS trigger_audit_products ON public.products;
DROP TRIGGER IF EXISTS update_users_updated_at ON public.users;
DROP TRIGGER IF EXISTS update_products_updated_at ON public.products;

-- Eliminar funciones
DROP FUNCTION IF EXISTS fn_registrar_venta(UUID, TEXT, NUMERIC, JSONB);
DROP FUNCTION IF EXISTS fn_validar_apertura_caja(UUID);
DROP FUNCTION IF EXISTS fn_obtener_dashboard_caja(UUID, DATE);
DROP FUNCTION IF EXISTS fn_abrir_caja(UUID, NUMERIC, TEXT);
DROP FUNCTION IF EXISTS fn_cerrar_caja(UUID, NUMERIC, TEXT);
DROP FUNCTION IF EXISTS fn_generar_correlativo();
DROP FUNCTION IF EXISTS fn_validar_stock_venta();
DROP FUNCTION IF EXISTS fn_actualizar_stock();
DROP FUNCTION IF EXISTS fn_alerta_stock_bajo();
DROP FUNCTION IF EXISTS fn_auditar_productos();
DROP FUNCTION IF EXISTS update_updated_at_column();
DROP FUNCTION IF EXISTS get_user_role(UUID);

-- Eliminar tablas (en orden inverso por dependencias)
DROP TABLE IF EXISTS public.product_audit CASCADE;
DROP TABLE IF EXISTS public.stock_alerts CASCADE;
DROP TABLE IF EXISTS public.cash_movements CASCADE;
DROP TABLE IF EXISTS public.cash_sessions CASCADE;
DROP TABLE IF EXISTS public.sales_detail CASCADE;
DROP TABLE IF EXISTS public.sales_header CASCADE;
DROP TABLE IF EXISTS public.products CASCADE;
DROP TABLE IF EXISTS public.categories CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'BASE DE DATOS LIMPIADA COMPLETAMENTE';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Todas las tablas, funciones, triggers y políticas han sido eliminadas';
    RAISE NOTICE 'Ahora puedes ejecutar los scripts en orden desde 001';
END $$;
