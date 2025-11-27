-- =====================================================
-- CREAR USUARIOS PARA EL SISTEMA POS
-- Ejecutar DESPUÉS del reset completo
-- =====================================================

-- ========================================
-- IMPORTANTE: PRIMERO CREAR EN AUTH
-- ========================================
-- 1. Ve a Supabase Dashboard
-- 2. Authentication > Users > Add User
-- 3. Crea estos usuarios:
--    - admin@yappita.com / admin123
--    - cajero@yappita.com / cajero123
-- 4. Activa "Auto Confirm User" para ambos
-- 5. Copia los UUID que se generan
-- 6. Luego ejecuta este script reemplazando los UUID

-- ========================================
-- VINCULAR USUARIOS CON TABLA USERS
-- ========================================

-- REEMPLAZA 'UUID-DEL-ADMIN' con el UUID real del usuario admin
-- REEMPLAZA 'UUID-DEL-CAJERO' con el UUID real del usuario cajero

-- Usuario Admin
INSERT INTO users (auth_user_id, email, full_name, role, is_active)
VALUES (
    'UUID-DEL-ADMIN',  -- ← REEMPLAZA ESTO
    'admin@yappita.com',
    'Administrador',
    'admin',
    true
);

-- Usuario Cajero
INSERT INTO users (auth_user_id, email, full_name, role, is_active)
VALUES (
    'UUID-DEL-CAJERO',  -- ← REEMPLAZA ESTO
    'cajero@yappita.com',
    'Juan Pérez',
    'cajero',
    true
);

-- ========================================
-- VERIFICAR QUE SE CREARON CORRECTAMENTE
-- ========================================

SELECT 
    u.id,
    u.email,
    u.full_name,
    u.role,
    u.is_active,
    u.created_at
FROM users u
ORDER BY u.created_at DESC;

-- ========================================
-- MENSAJE
-- ========================================

DO $$
BEGIN
    RAISE NOTICE '✅ Usuarios vinculados correctamente';
    RAISE NOTICE '👤 Admin: admin@yappita.com';
    RAISE NOTICE '👤 Cajero: cajero@yappita.com';
    RAISE NOTICE '';
    RAISE NOTICE '🔑 Ahora puedes hacer login con:';
    RAISE NOTICE '   Email: cajero@yappita.com';
    RAISE NOTICE '   Password: cajero123';
END $$;
