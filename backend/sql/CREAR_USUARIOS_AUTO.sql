-- =====================================================
-- CREAR USUARIOS AUTOMÁTICAMENTE
-- Este script intenta crear usuarios en auth.users
-- =====================================================

-- ========================================
-- OPCIÓN 1: Si ya creaste usuarios en Auth
-- ========================================
-- Ejecuta esto si YA creaste los usuarios en Authentication > Users

INSERT INTO users (auth_user_id, email, full_name, role, is_active)
SELECT 
    au.id,
    au.email,
    CASE 
        WHEN au.email = 'admin@yappita.com' THEN 'Administrador'
        WHEN au.email = 'cajero@yappita.com' THEN 'Juan Pérez'
        ELSE 'Usuario'
    END as full_name,
    CASE 
        WHEN au.email = 'admin@yappita.com' THEN 'admin'
        ELSE 'cajero'
    END as role,
    true as is_active
FROM auth.users au
WHERE au.email IN ('admin@yappita.com', 'cajero@yappita.com')
  AND NOT EXISTS (
    SELECT 1 FROM users u WHERE u.auth_user_id = au.id
  );

-- ========================================
-- VERIFICAR
-- ========================================

SELECT 
    u.id,
    u.email,
    u.full_name,
    u.role,
    u.is_active
FROM users u;

-- ========================================
-- SI NO APARECEN USUARIOS
-- ========================================
-- Significa que NO has creado los usuarios en Authentication
-- Debes ir a: Authentication > Users > Add User
-- Y crear:
--   1. admin@yappita.com / admin123
--   2. cajero@yappita.com / cajero123
-- Luego ejecuta este script de nuevo

DO $$
DECLARE
    v_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM users;
    
    IF v_count = 0 THEN
        RAISE NOTICE '⚠️  NO HAY USUARIOS EN LA TABLA';
        RAISE NOTICE '';
        RAISE NOTICE '📝 PASOS PARA CREAR USUARIOS:';
        RAISE NOTICE '1. Ve a Supabase Dashboard';
        RAISE NOTICE '2. Click en "Authentication" en el menú lateral';
        RAISE NOTICE '3. Click en "Users"';
        RAISE NOTICE '4. Click en "Add user" > "Create new user"';
        RAISE NOTICE '5. Crea estos usuarios:';
        RAISE NOTICE '   ✉️  Email: admin@yappita.com';
        RAISE NOTICE '   🔑 Password: admin123';
        RAISE NOTICE '   ✅ Auto Confirm User: SÍ';
        RAISE NOTICE '';
        RAISE NOTICE '   ✉️  Email: cajero@yappita.com';
        RAISE NOTICE '   🔑 Password: cajero123';
        RAISE NOTICE '   ✅ Auto Confirm User: SÍ';
        RAISE NOTICE '';
        RAISE NOTICE '6. Después ejecuta este script de nuevo';
    ELSE
        RAISE NOTICE '✅ Usuarios creados: %', v_count;
        RAISE NOTICE '';
        RAISE NOTICE '👤 Usuarios disponibles:';
        FOR v_user IN 
            SELECT email, full_name, role FROM users
        LOOP
            RAISE NOTICE '   % - % (%)', v_user.email, v_user.full_name, v_user.role;
        END LOOP;
        RAISE NOTICE '';
        RAISE NOTICE '🔑 Puedes hacer login con:';
        RAISE NOTICE '   Email: cajero@yappita.com';
        RAISE NOTICE '   Password: cajero123';
    END IF;
END $$;
