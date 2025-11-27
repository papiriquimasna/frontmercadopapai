-- =====================================================
-- VERIFICAR Y ARREGLAR USUARIOS
-- =====================================================

-- Ver usuarios en Auth
SELECT 
    'AUTH USERS' as tabla,
    id as auth_id,
    email,
    created_at
FROM auth.users
ORDER BY created_at DESC;

-- Ver usuarios en tabla users
SELECT 
    'USERS TABLE' as tabla,
    id,
    auth_user_id,
    email,
    full_name,
    role,
    is_active
FROM users
ORDER BY created_at DESC;

-- Vincular usuarios que faltan
INSERT INTO users (auth_user_id, email, full_name, role, is_active)
SELECT 
    au.id,
    au.email,
    CASE 
        WHEN au.email LIKE '%admin%' THEN 'Administrador'
        WHEN au.email LIKE '%cajero%' THEN COALESCE(au.raw_user_meta_data->>'full_name', 'Cajero')
        ELSE 'Usuario'
    END,
    CASE 
        WHEN au.email LIKE '%admin%' THEN 'admin'
        ELSE 'cajero'
    END,
    true
FROM auth.users au
WHERE NOT EXISTS (
    SELECT 1 FROM users u WHERE u.auth_user_id = au.id
)
ON CONFLICT (auth_user_id) DO NOTHING;

-- Verificar resultado final
SELECT 
    u.id,
    u.auth_user_id,
    u.email,
    u.full_name,
    u.role,
    u.is_active,
    CASE 
        WHEN au.id IS NOT NULL THEN '✅ Vinculado'
        ELSE '❌ No vinculado'
    END as estado
FROM users u
LEFT JOIN auth.users au ON u.auth_user_id = au.id
ORDER BY u.created_at DESC;

-- Mensaje
DO $$
DECLARE
    v_count_auth INTEGER;
    v_count_users INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count_auth FROM auth.users;
    SELECT COUNT(*) INTO v_count_users FROM users;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'RESUMEN DE USUARIOS';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Usuarios en Auth: %', v_count_auth;
    RAISE NOTICE 'Usuarios en tabla users: %', v_count_users;
    
    IF v_count_auth = v_count_users THEN
        RAISE NOTICE '✅ Todos los usuarios están vinculados';
    ELSE
        RAISE NOTICE '⚠️  Hay % usuarios sin vincular', (v_count_auth - v_count_users);
    END IF;
    
    RAISE NOTICE '========================================';
END $$;
