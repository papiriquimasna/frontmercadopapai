-- =====================================================
-- RESET COMPLETO DE SUPABASE
-- Este script elimina TODO y lo vuelve a crear
-- ADVERTENCIA: Esto borrará todos los datos
-- =====================================================

-- ========================================
-- PASO 1: ELIMINAR TODO
-- ========================================

-- Eliminar funciones
DROP FUNCTION IF EXISTS fn_registrar_venta CASCADE;
DROP FUNCTION IF EXISTS fn_validar_apertura_caja CASCADE;
DROP FUNCTION IF EXISTS fn_abrir_caja CASCADE;
DROP FUNCTION IF EXISTS fn_cerrar_caja CASCADE;
DROP FUNCTION IF EXISTS fn_obtener_dashboard_caja CASCADE;
DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;
DROP FUNCTION IF EXISTS generate_correlativo CASCADE;

-- Eliminar triggers
DROP TRIGGER IF EXISTS trigger_update_products_timestamp ON products;
DROP TRIGGER IF EXISTS trigger_update_users_timestamp ON users;
DROP TRIGGER IF EXISTS trigger_generate_correlativo ON sales_header;

-- Eliminar tablas (en orden inverso por dependencias)
DROP TABLE IF EXISTS cash_movements CASCADE;
DROP TABLE IF EXISTS cash_sessions CASCADE;
DROP TABLE IF EXISTS sales_detail CASCADE;
DROP TABLE IF EXISTS sales_header CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- ========================================
-- PASO 2: CREAR TABLAS
-- ========================================

-- Tabla de usuarios
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id UUID UNIQUE NOT NULL,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT,
    role TEXT NOT NULL CHECK (role IN ('admin', 'cajero')),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de categorías
CREATE TABLE categories (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de productos
CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    cost NUMERIC(10,2) DEFAULT 0 CHECK (cost >= 0),
    stock NUMERIC(10,3) DEFAULT 0 CHECK (stock >= 0),
    unit TEXT DEFAULT 'kg',
    category_id BIGINT REFERENCES categories(id),
    image_url TEXT,
    barcode TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de ventas (cabecera)
CREATE TABLE sales_header (
    id BIGSERIAL PRIMARY KEY,
    correlativo TEXT UNIQUE,
    user_id UUID NOT NULL REFERENCES users(id),
    total NUMERIC(10,2) NOT NULL CHECK (total >= 0),
    payment_method TEXT NOT NULL CHECK (payment_method IN ('efectivo', 'yape', 'plin', 'tarjeta')),
    tender_amount NUMERIC(10,2),
    change_amount NUMERIC(10,2),
    status TEXT DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de detalle de ventas
CREATE TABLE sales_detail (
    id BIGSERIAL PRIMARY KEY,
    sale_id BIGINT NOT NULL REFERENCES sales_header(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id),
    product_name TEXT NOT NULL,
    quantity NUMERIC(10,3) NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    subtotal NUMERIC(10,2) NOT NULL CHECK (subtotal >= 0),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de sesiones de caja
CREATE TABLE cash_sessions (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    opening_amount NUMERIC(10,2) NOT NULL CHECK (opening_amount >= 0),
    closing_amount NUMERIC(10,2),
    expected_amount NUMERIC(10,2),
    difference NUMERIC(10,2),
    status TEXT DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    opened_at TIMESTAMPTZ DEFAULT NOW(),
    closed_at TIMESTAMPTZ,
    notes TEXT
);

-- Tabla de movimientos de caja
CREATE TABLE cash_movements (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    type TEXT NOT NULL CHECK (type IN ('apertura', 'ingreso', 'salida', 'cierre')),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    note TEXT,
    reference_sale_id BIGINT REFERENCES sales_header(id),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ========================================
-- PASO 3: CREAR ÍNDICES
-- ========================================

CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_active ON products(is_active);
CREATE INDEX idx_sales_header_user ON sales_header(user_id);
CREATE INDEX idx_sales_header_date ON sales_header(created_at);
CREATE INDEX idx_sales_detail_sale ON sales_detail(sale_id);
CREATE INDEX idx_sales_detail_product ON sales_detail(product_id);
CREATE INDEX idx_cash_sessions_user ON cash_sessions(user_id);
CREATE INDEX idx_cash_sessions_status ON cash_sessions(status);
CREATE INDEX idx_cash_movements_user ON cash_movements(user_id);
CREATE INDEX idx_cash_movements_type ON cash_movements(type);
CREATE INDEX idx_cash_movements_date ON cash_movements(created_at);

-- ========================================
-- PASO 4: CREAR FUNCIONES
-- ========================================

-- Función para actualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Función para generar correlativo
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

-- Función 1: Registrar Venta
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
    -- Validar usuario
    IF NOT EXISTS (SELECT 1 FROM users WHERE id = p_user_id AND is_active = true) THEN
        RETURN QUERY SELECT NULL::BIGINT, 0::NUMERIC, 0::NUMERIC, ''::TEXT, 'error'::TEXT, 'Usuario no válido'::TEXT;
        RETURN;
    END IF;

    -- Validar items
    IF jsonb_array_length(p_items) = 0 THEN
        RETURN QUERY SELECT NULL::BIGINT, 0::NUMERIC, 0::NUMERIC, ''::TEXT, 'error'::TEXT, 'No hay productos'::TEXT;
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
            RETURN QUERY SELECT NULL::BIGINT, v_total, 0::NUMERIC, ''::TEXT, 'error'::TEXT, 'Monto insuficiente'::TEXT;
            RETURN;
        END IF;
    END IF;

    -- Insertar venta
    INSERT INTO sales_header (user_id, total, payment_method, tender_amount, change_amount, status)
    VALUES (p_user_id, v_total, p_payment_method, p_tender_amount, v_change, 'completed')
    RETURNING id, correlativo INTO v_sale_id, v_correlativo;

    -- Insertar detalles
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        SELECT name, stock INTO v_product_name, v_product_stock
        FROM products
        WHERE id = (v_item->>'product_id')::BIGINT;

        IF v_product_stock < (v_item->>'quantity')::NUMERIC THEN
            RAISE EXCEPTION 'Stock insuficiente para: %', v_product_name;
        END IF;

        INSERT INTO sales_detail (sale_id, product_id, product_name, quantity, unit_price, subtotal)
        VALUES (
            v_sale_id,
            (v_item->>'product_id')::BIGINT,
            v_product_name,
            (v_item->>'quantity')::NUMERIC,
            (v_item->>'unit_price')::NUMERIC,
            (v_item->>'subtotal')::NUMERIC
        );

        UPDATE products
        SET stock = stock - (v_item->>'quantity')::NUMERIC
        WHERE id = (v_item->>'product_id')::BIGINT;
    END LOOP;

    -- Registrar movimiento
    INSERT INTO cash_movements (user_id, type, amount, note, reference_sale_id)
    VALUES (p_user_id, 'ingreso', v_total, 'Venta ' || v_correlativo, v_sale_id);

    RETURN QUERY SELECT v_sale_id, v_total, v_change, v_correlativo, 'success'::TEXT, 'Venta registrada'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- Función 2: Validar Apertura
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
    SELECT * INTO v_session
    FROM cash_sessions
    WHERE user_id = p_user_id 
      AND status = 'open'
      AND DATE(opened_at) = CURRENT_DATE
    ORDER BY opened_at DESC
    LIMIT 1;

    IF FOUND THEN
        RETURN QUERY SELECT true, v_session.id, v_session.opening_amount, v_session.opened_at, 'Caja abierta'::TEXT;
    ELSE
        RETURN QUERY SELECT false, NULL::BIGINT, 0::NUMERIC, NULL::TIMESTAMPTZ, 'No hay caja abierta'::TEXT;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Función 3: Dashboard de Caja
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
    FROM sales_header sh
    WHERE sh.user_id = p_user_id 
      AND DATE(sh.created_at) = p_date
      AND sh.status = 'completed';

    -- Por método de pago
    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_efectivo
    FROM sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'efectivo' AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_yape
    FROM sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'yape' AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_plin
    FROM sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'plin' AND sh.status = 'completed';

    SELECT COALESCE(SUM(sh.total), 0) INTO v_total_tarjeta
    FROM sales_header sh
    WHERE sh.user_id = p_user_id AND DATE(sh.created_at) = p_date AND sh.payment_method = 'tarjeta' AND sh.status = 'completed';

    -- Movimientos de caja
    SELECT COALESCE(SUM(cm.amount), 0) INTO v_apertura
    FROM cash_movements cm
    WHERE cm.user_id = p_user_id AND DATE(cm.created_at) = p_date AND cm.type = 'apertura';

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_ingresos
    FROM cash_movements cm
    WHERE cm.user_id = p_user_id AND DATE(cm.created_at) = p_date AND cm.type = 'ingreso';

    SELECT COALESCE(SUM(cm.amount), 0) INTO v_salidas
    FROM cash_movements cm
    WHERE cm.user_id = p_user_id AND DATE(cm.created_at) = p_date AND cm.type = 'salida';

    v_saldo := v_apertura + v_ingresos - v_salidas;

    SELECT has_open_session INTO v_tiene_caja_abierta
    FROM fn_validar_apertura_caja(p_user_id);

    RETURN QUERY SELECT 
        v_total_vendido, v_total_efectivo, v_total_yape, v_total_plin, v_total_tarjeta,
        v_numero_ventas, v_apertura, v_ingresos, v_salidas, v_saldo, v_tiene_caja_abierta;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- PASO 5: CREAR TRIGGERS
-- ========================================

CREATE TRIGGER trigger_update_products_timestamp
    BEFORE UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_update_users_timestamp
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_generate_correlativo
    BEFORE INSERT ON sales_header
    FOR EACH ROW
    WHEN (NEW.correlativo IS NULL)
    EXECUTE FUNCTION generate_correlativo();

-- ========================================
-- PASO 6: ACTIVAR RLS
-- ========================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales_header ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE cash_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE cash_movements ENABLE ROW LEVEL SECURITY;

-- Políticas para sales_header
CREATE POLICY "Cajeros ven sus ventas" ON sales_header FOR SELECT
USING (user_id = auth.uid() OR EXISTS (SELECT 1 FROM users WHERE auth_user_id = auth.uid() AND role = 'admin'));

CREATE POLICY "Cajeros insertan sus ventas" ON sales_header FOR INSERT
WITH CHECK (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

-- Políticas para products
CREATE POLICY "Todos ven productos activos" ON products FOR SELECT
USING (is_active = true);

CREATE POLICY "Solo admin modifica productos" ON products FOR ALL
USING (EXISTS (SELECT 1 FROM users WHERE auth_user_id = auth.uid() AND role = 'admin'));

-- Políticas para categories
CREATE POLICY "Todos ven categorías" ON categories FOR SELECT
USING (is_active = true);

-- Políticas para cash_sessions
CREATE POLICY "Cajeros ven sus sesiones" ON cash_sessions FOR SELECT
USING (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()) OR EXISTS (SELECT 1 FROM users WHERE auth_user_id = auth.uid() AND role = 'admin'));

CREATE POLICY "Cajeros crean sus sesiones" ON cash_sessions FOR INSERT
WITH CHECK (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

-- Políticas para cash_movements
CREATE POLICY "Cajeros ven sus movimientos" ON cash_movements FOR SELECT
USING (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()) OR EXISTS (SELECT 1 FROM users WHERE auth_user_id = auth.uid() AND role = 'admin'));

CREATE POLICY "Cajeros insertan sus movimientos" ON cash_movements FOR INSERT
WITH CHECK (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

-- ========================================
-- PASO 7: SEED DE DATOS
-- ========================================

-- Categorías
INSERT INTO categories (name, description) VALUES
('Frutas', 'Frutas frescas'),
('Verduras', 'Verduras y hortalizas'),
('Tubérculos', 'Papas, camotes, yucas'),
('Cítricos', 'Naranjas, limones, mandarinas'),
('Tropicales', 'Frutas tropicales'),
('Bulbos', 'Cebollas, ajos'),
('Hierbas', 'Hierbas aromáticas'),
('Frutales', 'Fresas, uvas'),
('Hortalizas', 'Lechugas, espinacas'),
('Legumbres', 'Frijoles, lentejas');

-- Productos
INSERT INTO products (name, price, cost, stock, unit, category_id, image_url) VALUES
('Manzana Roja', 5.20, 3.50, 100, 'kg', 1, 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?w=400'),
('Plátano Seda', 2.50, 1.80, 150, 'kg', 5, 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400'),
('Papa Amarilla', 3.80, 2.50, 200, 'kg', 3, 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?w=400'),
('Zanahoria', 1.90, 1.20, 120, 'kg', 2, 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400'),
('Cebolla Roja', 2.20, 1.50, 100, 'kg', 6, 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400'),
('Tomate', 3.50, 2.30, 80, 'kg', 2, 'https://images.unsplash.com/photo-1546097491-8c1ad5c82fdd?w=400'),
('Naranja', 3.00, 2.00, 150, 'kg', 4, 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?w=400'),
('Limón', 4.50, 3.00, 100, 'kg', 4, 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=400'),
('Lechuga', 2.00, 1.30, 50, 'un', 9, 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400'),
('Perejil', 1.00, 0.60, 30, 'un', 7, 'https://images.unsplash.com/photo-1622973536968-3ead9e780960?w=400');

-- ========================================
-- MENSAJE FINAL
-- ========================================

DO $$
BEGIN
    RAISE NOTICE '✅ ¡BASE DE DATOS RESETEADA COMPLETAMENTE!';
    RAISE NOTICE '📊 Tablas creadas: 7';
    RAISE NOTICE '🔧 Funciones creadas: 3';
    RAISE NOTICE '⚡ Triggers creados: 3';
    RAISE NOTICE '🔒 RLS activado en todas las tablas';
    RAISE NOTICE '🌱 Seed: 10 categorías + 10 productos';
    RAISE NOTICE '';
    RAISE NOTICE '⚠️  IMPORTANTE: Ahora debes crear usuarios en Supabase Auth';
    RAISE NOTICE '   1. Ve a Authentication > Users';
    RAISE NOTICE '   2. Crea usuarios con email/password';
    RAISE NOTICE '   3. Luego vincúlalos con la tabla users';
END $$;
