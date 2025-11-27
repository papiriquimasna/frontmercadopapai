-- =====================================================
-- SCRIPT 002: CONSTRAINTS E ÍNDICES
-- Optimización y validaciones adicionales
-- =====================================================

-- ÍNDICES para mejorar performance en consultas frecuentes

-- Índices en products
CREATE INDEX IF NOT EXISTS idx_products_category ON public.products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_active ON public.products(is_active);
CREATE INDEX IF NOT EXISTS idx_products_name ON public.products(name);

-- Índices en sales_header
CREATE INDEX IF NOT EXISTS idx_sales_user ON public.sales_header(user_id);
CREATE INDEX IF NOT EXISTS idx_sales_date ON public.sales_header(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_sales_payment_method ON public.sales_header(payment_method);
CREATE INDEX IF NOT EXISTS idx_sales_correlativo ON public.sales_header(correlativo);

-- Índices en sales_detail
CREATE INDEX IF NOT EXISTS idx_sales_detail_sale ON public.sales_detail(sale_id);
CREATE INDEX IF NOT EXISTS idx_sales_detail_product ON public.sales_detail(product_id);

-- Índices en cash_movements
CREATE INDEX IF NOT EXISTS idx_cash_user ON public.cash_movements(user_id);
CREATE INDEX IF NOT EXISTS idx_cash_type ON public.cash_movements(type);
CREATE INDEX IF NOT EXISTS idx_cash_date ON public.cash_movements(created_at DESC);

-- Índices en cash_sessions
CREATE INDEX IF NOT EXISTS idx_cash_sessions_user ON public.cash_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_cash_sessions_status ON public.cash_sessions(status);
CREATE INDEX IF NOT EXISTS idx_cash_sessions_date ON public.cash_sessions(opened_at DESC);

-- Índices en users
CREATE INDEX IF NOT EXISTS idx_users_auth ON public.users(auth_user_id);
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON public.users(role);

-- CONSTRAINTS adicionales

-- Validar que el cambio sea correcto
ALTER TABLE public.sales_header 
ADD CONSTRAINT check_change_amount 
CHECK (change_amount IS NULL OR change_amount >= 0);

-- Validar que el monto entregado sea mayor o igual al total
ALTER TABLE public.sales_header 
ADD CONSTRAINT check_tender_amount 
CHECK (tender_amount IS NULL OR tender_amount >= total);

-- Validar que la diferencia en sesión de caja sea calculada correctamente
ALTER TABLE public.cash_sessions 
ADD CONSTRAINT check_session_amounts 
CHECK (
    (status = 'open' AND closing_amount IS NULL) OR
    (status = 'closed' AND closing_amount IS NOT NULL)
);

-- Función para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers para updated_at
DROP TRIGGER IF EXISTS update_users_updated_at ON public.users;
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_products_updated_at ON public.products;
CREATE TRIGGER update_products_updated_at
    BEFORE UPDATE ON public.products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE 'Constraints e índices aplicados exitosamente';
END $$;
