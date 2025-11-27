-- =====================================================
-- SCRIPT 005: ROW LEVEL SECURITY (RLS)
-- Políticas de seguridad por usuario
-- =====================================================

-- ========================================
-- HABILITAR RLS EN TABLAS CRÍTICAS
-- ========================================

ALTER TABLE public.sales_header ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cash_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cash_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

-- ========================================
-- POLÍTICAS PARA SALES_HEADER
-- ========================================

-- Cajeros solo ven sus propias ventas
DROP POLICY IF EXISTS "Cajeros ven sus ventas" ON public.sales_header;
CREATE POLICY "Cajeros ven sus ventas"
ON public.sales_header
FOR SELECT
USING (
    user_id = auth.uid() OR
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Cajeros solo pueden insertar sus propias ventas
DROP POLICY IF EXISTS "Cajeros insertan sus ventas" ON public.sales_header;
CREATE POLICY "Cajeros insertan sus ventas"
ON public.sales_header
FOR INSERT
WITH CHECK (user_id = auth.uid());

-- Solo admin puede actualizar ventas
DROP POLICY IF EXISTS "Solo admin actualiza ventas" ON public.sales_header;
CREATE POLICY "Solo admin actualiza ventas"
ON public.sales_header
FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Solo admin puede eliminar ventas
DROP POLICY IF EXISTS "Solo admin elimina ventas" ON public.sales_header;
CREATE POLICY "Solo admin elimina ventas"
ON public.sales_header
FOR DELETE
USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- ========================================
-- POLÍTICAS PARA SALES_DETAIL
-- ========================================

-- Ver detalles solo de ventas propias o si es admin
DROP POLICY IF EXISTS "Ver detalles de ventas propias" ON public.sales_detail;
CREATE POLICY "Ver detalles de ventas propias"
ON public.sales_detail
FOR SELECT
USING (
    sale_id IN (
        SELECT id FROM public.sales_header 
        WHERE user_id = auth.uid()
    ) OR
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Insertar detalles solo en ventas propias
DROP POLICY IF EXISTS "Insertar detalles en ventas propias" ON public.sales_detail;
CREATE POLICY "Insertar detalles en ventas propias"
ON public.sales_detail
FOR INSERT
WITH CHECK (
    sale_id IN (
        SELECT id FROM public.sales_header 
        WHERE user_id = auth.uid()
    )
);

-- ========================================
-- POLÍTICAS PARA CASH_MOVEMENTS
-- ========================================

-- Cajeros ven solo sus movimientos
DROP POLICY IF EXISTS "Cajeros ven sus movimientos" ON public.cash_movements;
CREATE POLICY "Cajeros ven sus movimientos"
ON public.cash_movements
FOR SELECT
USING (
    user_id = auth.uid() OR
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Cajeros insertan solo sus movimientos
DROP POLICY IF EXISTS "Cajeros insertan sus movimientos" ON public.cash_movements;
CREATE POLICY "Cajeros insertan sus movimientos"
ON public.cash_movements
FOR INSERT
WITH CHECK (user_id = auth.uid());

-- Solo admin puede actualizar/eliminar movimientos
DROP POLICY IF EXISTS "Solo admin modifica movimientos" ON public.cash_movements;
CREATE POLICY "Solo admin modifica movimientos"
ON public.cash_movements
FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- ========================================
-- POLÍTICAS PARA CASH_SESSIONS
-- ========================================

-- Cajeros ven solo sus sesiones
DROP POLICY IF EXISTS "Cajeros ven sus sesiones" ON public.cash_sessions;
CREATE POLICY "Cajeros ven sus sesiones"
ON public.cash_sessions
FOR SELECT
USING (
    user_id = auth.uid() OR
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Cajeros crean solo sus sesiones
DROP POLICY IF EXISTS "Cajeros crean sus sesiones" ON public.cash_sessions;
CREATE POLICY "Cajeros crean sus sesiones"
ON public.cash_sessions
FOR INSERT
WITH CHECK (user_id = auth.uid());

-- Cajeros actualizan solo sus sesiones
DROP POLICY IF EXISTS "Cajeros actualizan sus sesiones" ON public.cash_sessions;
CREATE POLICY "Cajeros actualizan sus sesiones"
ON public.cash_sessions
FOR UPDATE
USING (user_id = auth.uid());

-- ========================================
-- POLÍTICAS PARA PRODUCTS
-- ========================================

-- Todos pueden ver productos activos
DROP POLICY IF EXISTS "Todos ven productos activos" ON public.products;
CREATE POLICY "Todos ven productos activos"
ON public.products
FOR SELECT
USING (is_active = true OR auth.uid() IS NOT NULL);

-- Solo admin puede insertar productos
DROP POLICY IF EXISTS "Solo admin crea productos" ON public.products;
CREATE POLICY "Solo admin crea productos"
ON public.products
FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Solo admin puede actualizar productos
DROP POLICY IF EXISTS "Solo admin actualiza productos" ON public.products;
CREATE POLICY "Solo admin actualiza productos"
ON public.products
FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Solo admin puede eliminar productos
DROP POLICY IF EXISTS "Solo admin elimina productos" ON public.products;
CREATE POLICY "Solo admin elimina productos"
ON public.products
FOR DELETE
USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- ========================================
-- POLÍTICAS PARA CATEGORIES
-- ========================================

-- Todos pueden ver categorías activas
DROP POLICY IF EXISTS "Todos ven categorías" ON public.categories;
CREATE POLICY "Todos ven categorías"
ON public.categories
FOR SELECT
USING (is_active = true OR auth.uid() IS NOT NULL);

-- Solo admin puede modificar categorías
DROP POLICY IF EXISTS "Solo admin modifica categorías" ON public.categories;
CREATE POLICY "Solo admin modifica categorías"
ON public.categories
FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- ========================================
-- FUNCIÓN HELPER PARA OBTENER ROL
-- ========================================
CREATE OR REPLACE FUNCTION get_user_role(user_uuid UUID)
RETURNS TEXT AS $$
    SELECT role FROM public.users WHERE auth_user_id = user_uuid LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER;

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE 'Políticas RLS aplicadas exitosamente';
    RAISE NOTICE 'Cajeros: Solo ven sus propias ventas y movimientos';
    RAISE NOTICE 'Admin: Ve todo y puede modificar todo';
END $$;
