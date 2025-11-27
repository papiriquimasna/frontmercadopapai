-- =====================================================
-- SCRIPT 006: SEED DATA
-- Datos iniciales para pruebas
-- =====================================================

-- ========================================
-- 1. CATEGORÍAS (10)
-- ========================================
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

-- ========================================
-- 2. PRODUCTOS (25)
-- ========================================
INSERT INTO public.products (name, price, unit, category_id, image_url, stock, min_stock, is_active) VALUES
-- Frutas
('Manzana Roja', 5.20, 'kg', 1, 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?w=400', 50.000, 10.000, true),
('Plátano Seda', 2.50, 'kg', 9, 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400', 80.000, 15.000, true),
('Naranja Jugo', 3.00, 'kg', 8, 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?w=400', 60.000, 12.000, true),
('Mandarina', 3.50, 'kg', 8, 'https://images.unsplash.com/photo-1611105637889-281587d2c9b9?w=400', 45.000, 10.000, true),
('Limón', 4.50, 'kg', 8, 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=400', 35.000, 8.000, true),

-- Tropicales
('Piña Golden', 4.50, 'un', 9, 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400', 30.000, 5.000, true),
('Palta Fuerte', 9.50, 'kg', 9, 'https://images.unsplash.com/photo-1596151782685-2214e70d280a?w=400', 25.000, 5.000, true),
('Mango', 4.80, 'kg', 9, 'https://images.unsplash.com/photo-1605027990121-c73661a6f80a?w=400', 40.000, 8.000, true),

-- Verduras
('Papa Amarilla', 3.80, 'kg', 3, 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?w=400', 100.000, 20.000, true),
('Zanahoria', 1.90, 'kg', 2, 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400', 70.000, 15.000, true),
('Tomate', 3.50, 'kg', 2, 'https://images.unsplash.com/photo-1546097491-8c1ad5c82fdd?w=400', 55.000, 12.000, true),
('Brócoli', 4.20, 'un', 2, 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400', 40.000, 8.000, true),
('Pimiento', 4.80, 'kg', 2, 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?w=400', 35.000, 7.000, true),
('Pepino', 2.80, 'kg', 2, 'https://images.unsplash.com/photo-1604977043462-20b5c4b1b3e0?w=400', 45.000, 10.000, true),

-- Bulbos
('Cebolla Roja', 2.20, 'kg', 6, 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400', 90.000, 18.000, true),
('Cebolla Blanca', 2.00, 'kg', 6, 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400', 85.000, 17.000, true),
('Ajo', 15.00, 'kg', 6, 'https://images.unsplash.com/photo-1588855933979-25d2997538eb?w=400', 20.000, 5.000, true),

-- Tubérculos
('Camote Morado', 2.80, 'kg', 3, 'https://images.unsplash.com/photo-1596097635121-14b63b8a66cf?w=400', 65.000, 13.000, true),

-- Frutales
('Fresa', 8.00, 'kg', 4, 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=400', 15.000, 3.000, true),
('Uva Verde', 6.50, 'kg', 4, 'https://images.unsplash.com/photo-1537640538966-79f369143a8f?w=400', 25.000, 5.000, true),
('Kiwi', 7.50, 'kg', 4, 'https://images.unsplash.com/photo-1584270354949-c26b0d5b4a0c?w=400', 18.000, 4.000, true),

-- Hortalizas
('Perejil', 1.00, 'atado', 10, 'https://images.unsplash.com/photo-1622973536968-3ead9e780960?w=400', 50.000, 10.000, true),
('Lechuga', 2.00, 'un', 5, 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400', 40.000, 8.000, true),
('Espinaca', 2.50, 'atado', 5, 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400', 35.000, 7.000, true),
('Apio', 3.00, 'atado', 5, 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400', 30.000, 6.000, true)
ON CONFLICT DO NOTHING;

-- ========================================
-- 3. USUARIOS DE PRUEBA
-- ========================================
-- NOTA: Estos usuarios deben crearse primero en Supabase Auth
-- Luego se vinculan aquí con su auth_user_id

-- Ejemplo de cómo crear los perfiles después de registrar en Auth:
-- INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
-- ('uuid-del-usuario-en-auth', 'admin@verduleria.com', 'Administrador Principal', 'admin', true),
-- ('uuid-del-usuario-en-auth', 'cajero1@verduleria.com', 'Juan Pérez', 'cajero', true),
-- ('uuid-del-usuario-en-auth', 'cajero2@verduleria.com', 'María García', 'cajero', true),
-- ('uuid-del-usuario-en-auth', 'cajero3@verduleria.com', 'Carlos López', 'cajero', true),
-- ('uuid-del-usuario-en-auth', 'cajero4@verduleria.com', 'Ana Martínez', 'cajero', true);

-- ========================================
-- 4. DATOS DE PRUEBA PARA DESARROLLO
-- ========================================

-- Crear un usuario admin de prueba (temporal, para desarrollo)
-- IMPORTANTE: Reemplazar con UUID real después de crear en Supabase Auth
DO $$
DECLARE
    v_admin_uuid UUID := gen_random_uuid();
    v_cajero1_uuid UUID := gen_random_uuid();
    v_cajero2_uuid UUID := gen_random_uuid();
BEGIN
    -- Insertar usuarios de prueba
    INSERT INTO public.users (id, auth_user_id, email, full_name, role, is_active) VALUES
    (v_admin_uuid, v_admin_uuid, 'admin@test.com', 'Admin Test', 'admin', true),
    (v_cajero1_uuid, v_cajero1_uuid, 'cajero1@test.com', 'Cajero 1', 'cajero', true),
    (v_cajero2_uuid, v_cajero2_uuid, 'cajero2@test.com', 'Cajero 2', 'cajero', true);

    RAISE NOTICE 'Usuarios de prueba creados';
    RAISE NOTICE 'Admin UUID: %', v_admin_uuid;
    RAISE NOTICE 'Cajero1 UUID: %', v_cajero1_uuid;
    RAISE NOTICE 'Cajero2 UUID: %', v_cajero2_uuid;
END $$;

-- ========================================
-- RESUMEN DE DATOS INSERTADOS
-- ========================================
DO $$
DECLARE
    v_categories_count INT;
    v_products_count INT;
    v_users_count INT;
BEGIN
    SELECT COUNT(*) INTO v_categories_count FROM public.categories;
    SELECT COUNT(*) INTO v_products_count FROM public.products;
    SELECT COUNT(*) INTO v_users_count FROM public.users;

    RAISE NOTICE '========================================';
    RAISE NOTICE 'SEED COMPLETADO EXITOSAMENTE';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Categorías insertadas: %', v_categories_count;
    RAISE NOTICE 'Productos insertados: %', v_products_count;
    RAISE NOTICE 'Usuarios de prueba: %', v_users_count;
    RAISE NOTICE '========================================';
    RAISE NOTICE 'SIGUIENTE PASO:';
    RAISE NOTICE '1. Crear usuarios reales en Supabase Auth';
    RAISE NOTICE '2. Actualizar tabla users con auth_user_id reales';
    RAISE NOTICE '3. Probar funciones con usuarios reales';
    RAISE NOTICE '========================================';
END $$;
