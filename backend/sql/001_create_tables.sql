-- =====================================================
-- SCRIPT 001: CREACIÓN DE TABLAS BASE
-- Sistema POS Verdulería - Supabase PostgreSQL
-- =====================================================

-- 1. Tabla de usuarios (perfil / roles)
-- Enlazada con auth.users de Supabase
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id UUID UNIQUE NOT NULL,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT,
    role TEXT NOT NULL CHECK (role IN ('admin', 'cajero')),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Categorías de productos
CREATE TABLE IF NOT EXISTS public.categories (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    icon TEXT,
    color TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Productos
CREATE TABLE IF NOT EXISTS public.products (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    unit TEXT NOT NULL DEFAULT 'kg',
    category_id BIGINT REFERENCES public.categories(id) ON DELETE SET NULL,
    image_url TEXT,
    stock NUMERIC(10,3) DEFAULT 0 CHECK (stock >= 0),
    min_stock NUMERIC(10,3) DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Ventas (cabecera)
CREATE TABLE IF NOT EXISTS public.sales_header (
    id BIGSERIAL PRIMARY KEY,
    correlativo TEXT UNIQUE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    total NUMERIC(10,2) NOT NULL CHECK (total >= 0),
    payment_method TEXT NOT NULL CHECK (payment_method IN ('efectivo', 'yape', 'plin', 'tarjeta')),
    tender_amount NUMERIC(10,2),
    change_amount NUMERIC(10,2),
    status TEXT DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Detalle de ventas
CREATE TABLE IF NOT EXISTS public.sales_detail (
    id BIGSERIAL PRIMARY KEY,
    sale_id BIGINT NOT NULL REFERENCES public.sales_header(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES public.products(id) ON DELETE RESTRICT,
    product_name TEXT NOT NULL,
    quantity NUMERIC(10,3) NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    subtotal NUMERIC(10,2) NOT NULL CHECK (subtotal >= 0),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Movimientos de caja
CREATE TABLE IF NOT EXISTS public.cash_movements (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    type TEXT NOT NULL CHECK (type IN ('apertura', 'ingreso', 'salida', 'cierre')),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    note TEXT,
    reference_sale_id BIGINT REFERENCES public.sales_header(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Tabla de sesiones de caja (para control de apertura/cierre)
CREATE TABLE IF NOT EXISTS public.cash_sessions (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    opening_amount NUMERIC(10,2) NOT NULL CHECK (opening_amount >= 0),
    closing_amount NUMERIC(10,2),
    expected_amount NUMERIC(10,2),
    difference NUMERIC(10,2),
    status TEXT DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    opened_at TIMESTAMPTZ DEFAULT NOW(),
    closed_at TIMESTAMPTZ,
    notes TEXT
);

-- Comentarios para documentación
COMMENT ON TABLE public.users IS 'Perfiles de usuarios del sistema POS';
COMMENT ON TABLE public.categories IS 'Categorías de productos (frutas, verduras, etc.)';
COMMENT ON TABLE public.products IS 'Catálogo de productos disponibles';
COMMENT ON TABLE public.sales_header IS 'Cabecera de ventas realizadas';
COMMENT ON TABLE public.sales_detail IS 'Detalle de productos vendidos por venta';
COMMENT ON TABLE public.cash_movements IS 'Movimientos de caja (apertura, ingresos, salidas, cierre)';
COMMENT ON TABLE public.cash_sessions IS 'Sesiones de caja para control de apertura y cierre';

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE 'Tablas creadas exitosamente';
END $$;
