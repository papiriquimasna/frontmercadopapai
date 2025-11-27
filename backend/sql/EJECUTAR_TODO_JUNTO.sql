-- =====================================================
-- SCRIPT COMPLETO - EJECUTAR TODO DE UNA VEZ
-- Sistema POS Verdulería - Supabase PostgreSQL
-- =====================================================
-- IMPORTANTE: Ejecuta este archivo DESPUÉS de 000_limpiar_todo.sql
-- =====================================================

-- =====================================================
-- PARTE 1: CREAR TABLAS
-- =====================================================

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

CREATE TABLE IF NOT EXISTS public.categories (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    icon TEXT,
    color TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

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

CREATE TABLE IF NOT EXISTS public.cash_movements (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
    type TEXT NOT NULL CHECK (type IN ('apertura', 'ingreso', 'salida', 'cierre')),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    note TEXT,
    reference_sale_id BIGINT REFERENCES public.sales_header(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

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

-- =====================================================
-- PARTE 2: ÍNDICES Y CONSTRAINTS
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_products_category ON public.products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_active ON public.products(is_active);
CREATE INDEX IF NOT EXISTS idx_products_name ON public.products(name);
CREATE INDEX IF NOT EXISTS idx_sales_user ON public.sales_header(user_id);
CREATE INDEX IF NOT EXISTS idx_sales_date ON public.sales_header(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_sales_payment_method ON public.sales_header(payment_method);
CREATE INDEX IF NOT EXISTS idx_sales_correlativo ON public.sales_header(correlativo);
CREATE INDEX IF NOT EXISTS idx_sales_detail_sale ON public.sales_detail(sale_id);
CREATE INDEX IF NOT EXISTS idx_sales_detail_product ON public.sales_detail(product_id);
CREATE INDEX IF NOT EXISTS idx_cash_user ON public.cash_movements(user_id);
CREATE INDEX IF NOT EXISTS idx_cash_type ON public.cash_movements(type);
CREATE INDEX IF NOT EXISTS idx_cash_date ON public.cash_movements(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_cash_sessions_user ON public.cash_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_cash_sessions_status ON public.cash_sessions(status);
CREATE INDEX IF NOT EXISTS idx_cash_sessions_date ON public.cash_sessions(opened_at DESC);
CREATE INDEX IF NOT EXISTS idx_users_auth ON public.users(auth_user_id);
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON public.users(role);

-- =====================================================
-- PARTE 3: FUNCIONES
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at
    BEFORE UPDATE ON public.products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Función para registrar venta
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
    v_product_name TEXT;
BEGIN
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_total := v_total + (v_item->>'subtotal')::NUMERIC;
    END LOOP;

    IF p_tender_amount IS NOT NULL THEN
        v_change := p_tender_amount - v_total;
    END IF;

    INSERT INTO public.sales_header (user_id, total, payment_method, tender_amount, change_amount, status)
    VALUES (p_user_id, v_total, p_payment_method, p_tender_amount, v_change, 'completed')
    RETURNING id, correlativo INTO v_sale_id, v_correlativo;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        SELECT name INTO v_product_name FROM public.products WHERE id = (v_item->>'product_id')::BIGINT;

        INSERT INTO public.sales_detail (sale_id, product_id, product_name, quantity, unit_price, subtotal)
        VALUES (
            v_sale_id,
            (v_item->>'product_id')::BIGINT,
            v_product_name,
            (v_item->>'quantity')::NUMERIC,
            (v_item->>'unit_price')::NUMERIC,
            (v_item->>'subtotal')::NUMERIC
        );

        UPDATE public.products SET stock = stock - (v_item->>'quantity')::NUMERIC
        WHERE id = (v_item->>'product_id')::BIGINT;
    END LOOP;

    INSERT INTO public.cash_movements (user_id, type, amount, note, reference_sale_id)
    VALUES (p_user_id, 'ingreso', v_total, 'Venta ' || v_correlativo, v_sale_id);

    RETURN QUERY SELECT v_sale_id, v_total, v_change, v_correlativo, 'success'::TEXT, 'Venta registrada'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- PARTE 4: TRIGGERS
-- =====================================================

CREATE OR REPLACE FUNCTION fn_generar_correlativo()
RETURNS TRIGGER AS $$
DECLARE
    v_year TEXT;
    v_month TEXT;
    v_sequence INT;
BEGIN
    v_year := TO_CHAR(NOW(), 'YYYY');
    v_month := TO_CHAR(NOW(), 'MM');
    
    SELECT COALESCE(MAX(
        CASE WHEN correlativo ~ '^V-[0-9]{4}-[0-9]{2}-[0-9]+$' 
        THEN CAST(SPLIT_PART(correlativo, '-', 4) AS INTEGER) ELSE 0 END
    ), 0) + 1 INTO v_sequence
    FROM public.sales_header
    WHERE TO_CHAR(created_at, 'YYYY-MM') = v_year || '-' || v_month;
    
    NEW.correlativo := 'V-' || v_year || '-' || v_month || '-' || LPAD(v_sequence::TEXT, 4, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_generar_correlativo
    BEFORE INSERT ON public.sales_header
    FOR EACH ROW
    WHEN (NEW.correlativo IS NULL)
    EXECUTE FUNCTION fn_generar_correlativo();

-- =====================================================
-- PARTE 5: RLS POLICIES
-- =====================================================

ALTER TABLE public.sales_header ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cash_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Cajeros ven sus ventas" ON public.sales_header FOR SELECT
USING (user_id = auth.uid() OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin'));

CREATE POLICY "Cajeros insertan sus ventas" ON public.sales_header FOR INSERT
WITH CHECK (user_id = auth.uid());

CREATE POLICY "Ver detalles de ventas propias" ON public.sales_detail FOR SELECT
USING (sale_id IN (SELECT id FROM public.sales_header WHERE user_id = auth.uid()) OR 
       EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin'));

CREATE POLICY "Todos ven productos activos" ON public.products FOR SELECT
USING (is_active = true OR auth.uid() IS NOT NULL);

CREATE POLICY "Todos ven categorías" ON public.categories FOR SELECT
USING (is_active = true OR auth.uid() IS NOT NULL);

-- =====================================================
-- PARTE 6: SEED DE DATOS
-- =====================================================

INSERT INTO public.categories (name, description, icon, color, is_active) VALUES
('Frutas', 'Frutas frescas de temporada', 'apple', 'bg-red-100 text-red-800', true),
('Verduras', 'Verduras y hortalizas frescas', 'carrot', 'bg-green-100 text-green-800', true),
('Tubérculos', 'Papas, camotes y raíces', 'potato', 'bg-yellow-100 text-yellow-800', true),
('Frutales', 'Frutas de árbol', 'tree', 'bg-pink-100 text-pink-800', true),
('Hortalizas', 'Lechugas y vegetales de hoja', 'leaf', 'bg-emerald-100 text-emerald-800', true),
('Bulbos', 'Cebollas, ajos y similares', 'onion', 'bg-purple-100 text-purple-800', true),
('Legumbres', 'Frijoles, lentejas y leguminosas', 'bean', 'bg-amber-100 text-amber-800', true),
('Cítricos', 'Naranjas, limones y cítricos', 'orange', 'bg-orange-100 text-orange-800', true),
('Tropicales', 'Frutas tropicales', 'palm', 'bg-lime-100 text-lime-800', true),
('Hierbas', 'Hierbas aromáticas y condimentos', 'herb', 'bg-teal-100 text-teal-800', true)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.products (name, price, unit, category_id, image_url, stock, min_stock, is_active) VALUES
('Manzana Roja', 5.20, 'kg', 1, 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?w=400', 50.000, 10.000, true),
('Plátano Seda', 2.50, 'kg', 9, 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400', 80.000, 15.000, true),
('Naranja Jugo', 3.00, 'kg', 8, 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?w=400', 60.000, 12.000, true),
('Papa Amarilla', 3.80, 'kg', 3, 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?w=400', 100.000, 20.000, true),
('Zanahoria', 1.90, 'kg', 2, 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400', 70.000, 15.000, true),
('Tomate', 3.50, 'kg', 2, 'https://images.unsplash.com/photo-1546097491-8c1ad5c82fdd?w=400', 55.000, 12.000, true),
('Cebolla Roja', 2.20, 'kg', 6, 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400', 90.000, 18.000, true),
('Limón', 4.50, 'kg', 8, 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=400', 35.000, 8.000, true),
('Palta Fuerte', 9.50, 'kg', 9, 'https://images.unsplash.com/photo-1596151782685-2214e70d280a?w=400', 25.000, 5.000, true),
('Lechuga', 2.00, 'un', 5, 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400', 40.000, 8.000, true),
('Brócoli', 4.20, 'un', 2, 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400', 40.000, 8.000, true),
('Ajo', 15.00, 'kg', 6, 'https://images.unsplash.com/photo-1588855933979-25d2997538eb?w=400', 20.000, 5.000, true),
('Pimiento', 4.80, 'kg', 2, 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?w=400', 35.000, 7.000, true),
('Mandarina', 3.50, 'kg', 8, 'https://images.unsplash.com/photo-1611105637889-281587d2c9b9?w=400', 45.000, 10.000, true),
('Piña Golden', 4.50, 'un', 9, 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400', 30.000, 5.000, true),
('Mango', 4.80, 'kg', 9, 'https://images.unsplash.com/photo-1605027990121-c73661a6f80a?w=400', 40.000, 8.000, true),
('Camote Morado', 2.80, 'kg', 3, 'https://images.unsplash.com/photo-1596097635121-14b63b8a66cf?w=400', 65.000, 13.000, true),
('Fresa', 8.00, 'kg', 4, 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=400', 15.000, 3.000, true),
('Uva Verde', 6.50, 'kg', 4, 'https://images.unsplash.com/photo-1537640538966-79f369143a8f?w=400', 25.000, 5.000, true),
('Kiwi', 7.50, 'kg', 4, 'https://images.unsplash.com/photo-1584270354949-c26b0d5b4a0c?w=400', 18.000, 4.000, true),
('Perejil', 1.00, 'atado', 10, 'https://images.unsplash.com/photo-1622973536968-3ead9e780960?w=400', 50.000, 10.000, true),
('Espinaca', 2.50, 'atado', 5, 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400', 35.000, 7.000, true),
('Apio', 3.00, 'atado', 5, 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400', 30.000, 6.000, true),
('Cebolla Blanca', 2.00, 'kg', 6, 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400', 85.000, 17.000, true),
('Pepino', 2.80, 'kg', 2, 'https://images.unsplash.com/photo-1604977043462-20b5c4b1b3e0?w=400', 45.000, 10.000, true)
ON CONFLICT DO NOTHING;

-- Mensaje final
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ BASE DE DATOS CONFIGURADA COMPLETAMENTE';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Tablas: 7 creadas';
    RAISE NOTICE 'Índices: 18 creados';
    RAISE NOTICE 'Funciones: 3 creadas';
    RAISE NOTICE 'Triggers: 2 creados';
    RAISE NOTICE 'Políticas RLS: 5 creadas';
    RAISE NOTICE 'Categorías: 10 insertadas';
    RAISE NOTICE 'Productos: 25 insertados';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'SIGUIENTE PASO: Ejecutar python crear_usuarios.py';
END $$;
