-- =====================================================
-- SETUP COMPLETO Y DEFINITIVO - POS VERDULERÍA
-- Ejecuta SOLO este script en Supabase SQL Editor
-- =====================================================

-- PASO 1: LIMPIAR TODO
DROP FUNCTION IF EXISTS fn_registrar_venta CASCADE;
DROP FUNCTION IF EXISTS fn_validar_apertura_caja CASCADE;
DROP FUNCTION IF EXISTS fn_obtener_dashboard_caja CASCADE;
DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;
DROP FUNCTION IF EXISTS generate_correlativo CASCADE;
DROP TRIGGER IF EXISTS trigger_generate_correlativo ON sales_header CASCADE;
DROP TABLE IF EXISTS cash_movements CASCADE;
DROP TABLE IF EXISTS cash_sessions CASCADE;
DROP TABLE IF EXISTS sales_detail CASCADE;
DROP TABLE IF EXISTS sales_header CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- PASO 2: CREAR TABLAS
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    auth_user_id UUID UNIQUE NOT NULL,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT,
    role TEXT NOT NULL CHECK (role IN ('admin', 'cajero')),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    is_active BOOLEAN DEFAULT true
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock NUMERIC(10,3) DEFAULT 100 CHECK (stock >= 0),
    unit TEXT DEFAULT 'kg',
    category_id INTEGER REFERENCES categories(id),
    image_url TEXT,
    is_active BOOLEAN DEFAULT true
);

CREATE TABLE sales_header (
    id SERIAL PRIMARY KEY,
    correlativo TEXT UNIQUE,
    user_id INTEGER NOT NULL REFERENCES users(id),
    total NUMERIC(10,2) NOT NULL CHECK (total >= 0),
    payment_method TEXT NOT NULL,
    tender_amount NUMERIC(10,2),
    change_amount NUMERIC(10,2),
    status TEXT DEFAULT 'completed',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE sales_detail (
    id SERIAL PRIMARY KEY,
    sale_id INTEGER NOT NULL REFERENCES sales_header(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id),
    product_name TEXT NOT NULL,
    quantity NUMERIC(10,3) NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    subtotal NUMERIC(10,2) NOT NULL CHECK (subtotal >= 0)
);

CREATE TABLE cash_sessions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    opening_amount NUMERIC(10,2) NOT NULL,
    closing_amount NUMERIC(10,2),
    status TEXT DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    opened_at TIMESTAMPTZ DEFAULT NOW(),
    closed_at TIMESTAMPTZ,
    notes TEXT
);

CREATE TABLE cash_movements (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    type TEXT NOT NULL CHECK (type IN ('apertura', 'ingreso', 'salida', 'cierre')),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    note TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- PASO 3: ÍNDICES
CREATE INDEX idx_sales_header_user ON sales_header(user_id);
CREATE INDEX idx_sales_detail_sale ON sales_detail(sale_id);
CREATE INDEX idx_products_category ON products(category_id);

-- PASO 4: TRIGGER CORRELATIVO
CREATE OR REPLACE FUNCTION generate_correlativo()
RETURNS TRIGGER AS $$
DECLARE
    v_date TEXT;
    v_sequence INT;
BEGIN
    v_date := TO_CHAR(NOW(), 'YYYYMMDD');
    SELECT COALESCE(MAX(CAST(SUBSTRING(correlativo FROM 10) AS INTEGER)), 0) + 1
    INTO v_sequence
    FROM sales_header
    WHERE correlativo LIKE v_date || '-%';
    NEW.correlativo := v_date || '-' || LPAD(v_sequence::TEXT, 4, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_generate_correlativo
    BEFORE INSERT ON sales_header
    FOR EACH ROW
    WHEN (NEW.correlativo IS NULL)
    EXECUTE FUNCTION generate_correlativo();

-- PASO 5: FUNCIONES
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
BEGIN
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_total := v_total + (v_item->>'subtotal')::NUMERIC;
    END LOOP;

    IF p_tender_amount IS NOT NULL THEN
        v_change := p_tender_amount - v_total;
    END IF;

    INSERT INTO sales_header (user_id, total, payment_method, tender_amount, change_amount, status)
    VALUES (p_user_id, v_total, p_payment_method, p_tender_amount, v_change, 'completed')
    RETURNING id, correlativo INTO v_sale_id, v_correlativo;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        INSERT INTO sales_detail (sale_id, product_id, product_name, quantity, unit_price, subtotal)
        VALUES (
            v_sale_id,
            (v_item->>'product_id')::INTEGER,
            (SELECT name FROM products WHERE id = (v_item->>'product_id')::INTEGER),
            (v_item->>'quantity')::NUMERIC,
            (v_item->>'unit_price')::NUMERIC,
            (v_item->>'subtotal')::NUMERIC
        );
        
        UPDATE products SET stock = stock - (v_item->>'quantity')::NUMERIC
        WHERE id = (v_item->>'product_id')::INTEGER;
    END LOOP;

    INSERT INTO cash_movements (user_id, type, amount, note)
    VALUES (p_user_id, 'ingreso', v_total, 'Venta ' || v_correlativo);

    RETURN QUERY SELECT v_sale_id, v_total, v_change, v_correlativo, 'success'::TEXT, 'Venta registrada'::TEXT;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_validar_apertura_caja(p_user_id INTEGER)
RETURNS TABLE(has_open_session BOOLEAN, session_id INTEGER, opening_amount NUMERIC, opened_at TIMESTAMPTZ, message TEXT) AS $$
DECLARE
    v_session RECORD;
BEGIN
    SELECT * INTO v_session FROM cash_sessions
    WHERE user_id = p_user_id AND status = 'open' AND DATE(opened_at) = CURRENT_DATE
    ORDER BY opened_at DESC LIMIT 1;

    IF FOUND THEN
        RETURN QUERY SELECT true, v_session.id, v_session.opening_amount, v_session.opened_at, 'Caja abierta'::TEXT;
    ELSE
        RETURN QUERY SELECT false, NULL::INTEGER, 0::NUMERIC, NULL::TIMESTAMPTZ, 'No hay caja abierta'::TEXT;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_obtener_dashboard_caja(p_user_id INTEGER)
RETURNS TABLE(total_vendido NUMERIC, numero_ventas BIGINT) AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        COALESCE(SUM(sh.total), 0) as total_vendido,
        COUNT(sh.id) as numero_ventas
    FROM sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = CURRENT_DATE
      AND sh.status = 'completed';
END;
$$ LANGUAGE plpgsql;

-- PASO 6: RLS
ALTER TABLE sales_header ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Permitir a TODOS ver productos y categorías (incluso sin login)
CREATE POLICY "Todos pueden ver productos" ON products FOR SELECT USING (true);
CREATE POLICY "Todos pueden ver categorías" ON categories FOR SELECT USING (true);

-- Solo ver ventas propias
CREATE POLICY "Ver ventas propias" ON sales_header FOR SELECT 
USING (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

-- PASO 7: SEED
INSERT INTO categories (name) VALUES
('Frutas'),('Verduras'),('Tubérculos'),('Cítricos'),('Tropicales'),
('Bulbos'),('Hierbas'),('Frutales'),('Hortalizas'),('Legumbres');

INSERT INTO products (name, price, stock, unit, category_id, image_url) VALUES
('Manzana', 5.20, 100, 'kg', 1, 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?w=400'),
('Plátano', 2.50, 150, 'kg', 5, 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400'),
('Papa', 3.80, 200, 'kg', 3, 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?w=400'),
('Zanahoria', 1.90, 120, 'kg', 2, 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400'),
('Cebolla', 2.20, 100, 'kg', 6, 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400'),
('Tomate', 3.50, 80, 'kg', 2, 'https://images.unsplash.com/photo-1546097491-8c1ad5c82fdd?w=400'),
('Naranja', 3.00, 150, 'kg', 4, 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?w=400'),
('Limón', 4.50, 100, 'kg', 4, 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=400'),
('Lechuga', 2.00, 50, 'un', 9, 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400'),
('Perejil', 1.00, 30, 'un', 7, 'https://images.unsplash.com/photo-1622973536968-3ead9e780960?w=400');

-- PASO 8: VINCULAR USUARIOS (automático)
INSERT INTO users (auth_user_id, email, full_name, role, is_active)
SELECT au.id, au.email,
    CASE WHEN au.email LIKE '%admin%' THEN 'Administrador' ELSE 'Cajero' END,
    CASE WHEN au.email LIKE '%admin%' THEN 'admin' ELSE 'cajero' END,
    true
FROM auth.users au
WHERE NOT EXISTS (SELECT 1 FROM users u WHERE u.auth_user_id = au.id);

-- VERIFICAR
SELECT '✅ SETUP COMPLETO' as status, COUNT(*) as usuarios FROM users;
SELECT * FROM users;
SELECT * FROM products LIMIT 5;
