-- =====================================================
-- SCRIPT 007: CONSULTAS SQL AVANZADAS
-- Consultas útiles para reportes y análisis
-- =====================================================

-- ========================================
-- 1. PRODUCTOS MÁS VENDIDOS
-- ========================================
SELECT 
    p.id,
    p.name AS producto,
    c.name AS categoria,
    SUM(sd.quantity) AS cantidad_vendida,
    SUM(sd.subtotal) AS total_vendido,
    COUNT(DISTINCT sd.sale_id) AS numero_ventas,
    AVG(sd.unit_price) AS precio_promedio
FROM public.sales_detail sd
JOIN public.products p ON sd.product_id = p.id
LEFT JOIN public.categories c ON p.category_id = c.id
WHERE sd.created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY p.id, p.name, c.name
ORDER BY cantidad_vendida DESC
LIMIT 10;

-- ========================================
-- 2. VENTAS POR DÍA
-- ========================================
SELECT 
    DATE(created_at) AS fecha,
    COUNT(*) AS numero_ventas,
    SUM(total) AS total_vendido,
    AVG(total) AS ticket_promedio,
    SUM(CASE WHEN payment_method = 'efectivo' THEN total ELSE 0 END) AS efectivo,
    SUM(CASE WHEN payment_method = 'yape' THEN total ELSE 0 END) AS yape,
    SUM(CASE WHEN payment_method = 'plin' THEN total ELSE 0 END) AS plin,
    SUM(CASE WHEN payment_method = 'tarjeta' THEN total ELSE 0 END) AS tarjeta
FROM public.sales_header
WHERE created_at >= CURRENT_DATE - INTERVAL '30 days'
  AND status = 'completed'
GROUP BY DATE(created_at)
ORDER BY fecha DESC;

-- ========================================
-- 3. VENTAS POR USUARIO (CAJERO)
-- ========================================
SELECT 
    u.id,
    u.email,
    u.full_name,
    u.role,
    COUNT(sh.id) AS numero_ventas,
    SUM(sh.total) AS total_vendido,
    AVG(sh.total) AS ticket_promedio,
    MIN(sh.created_at) AS primera_venta,
    MAX(sh.created_at) AS ultima_venta
FROM public.users u
LEFT JOIN public.sales_header sh ON u.id = sh.user_id AND sh.status = 'completed'
WHERE u.is_active = true
GROUP BY u.id, u.email, u.full_name, u.role
ORDER BY total_vendido DESC NULLS LAST;

-- ========================================
-- 4. TOTAL VENDIDO POR FORMA DE PAGO
-- ========================================
SELECT 
    payment_method AS metodo_pago,
    COUNT(*) AS numero_transacciones,
    SUM(total) AS total_vendido,
    AVG(total) AS ticket_promedio,
    ROUND((COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()), 2) AS porcentaje_transacciones,
    ROUND((SUM(total) * 100.0 / SUM(SUM(total)) OVER ()), 2) AS porcentaje_monto
FROM public.sales_header
WHERE status = 'completed'
  AND created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY payment_method
ORDER BY total_vendido DESC;

-- ========================================
-- 5. CAJA DEL DÍA (ENTRADAS/SALIDAS)
-- ========================================
SELECT 
    u.email AS cajero,
    cm.type AS tipo_movimiento,
    COUNT(*) AS numero_movimientos,
    SUM(cm.amount) AS total_monto,
    MIN(cm.created_at) AS primer_movimiento,
    MAX(cm.created_at) AS ultimo_movimiento
FROM public.cash_movements cm
JOIN public.users u ON cm.user_id = u.id
WHERE DATE(cm.created_at) = CURRENT_DATE
GROUP BY u.email, cm.type
ORDER BY u.email, 
    CASE cm.type 
        WHEN 'apertura' THEN 1
        WHEN 'ingreso' THEN 2
        WHEN 'salida' THEN 3
        WHEN 'cierre' THEN 4
    END;

-- ========================================
-- 6. TOP CATEGORÍAS POR INGRESO
-- ========================================
SELECT 
    c.id,
    c.name AS categoria,
    COUNT(DISTINCT p.id) AS productos_activos,
    COUNT(DISTINCT sd.sale_id) AS numero_ventas,
    SUM(sd.quantity) AS cantidad_vendida,
    SUM(sd.subtotal) AS total_vendido,
    AVG(sd.unit_price) AS precio_promedio
FROM public.categories c
LEFT JOIN public.products p ON c.id = p.category_id AND p.is_active = true
LEFT JOIN public.sales_detail sd ON p.id = sd.product_id
WHERE c.is_active = true
  AND (sd.created_at IS NULL OR sd.created_at >= CURRENT_DATE - INTERVAL '30 days')
GROUP BY c.id, c.name
ORDER BY total_vendido DESC NULLS LAST;

-- ========================================
-- 7. PRODUCTOS CON STOCK BAJO
-- ========================================
SELECT 
    p.id,
    p.name AS producto,
    c.name AS categoria,
    p.stock AS stock_actual,
    p.min_stock AS stock_minimo,
    p.stock - p.min_stock AS diferencia,
    p.price AS precio,
    CASE 
        WHEN p.stock <= 0 THEN 'SIN STOCK'
        WHEN p.stock <= p.min_stock THEN 'CRÍTICO'
        WHEN p.stock <= p.min_stock * 1.5 THEN 'BAJO'
        ELSE 'OK'
    END AS estado_stock
FROM public.products p
LEFT JOIN public.categories c ON p.category_id = c.id
WHERE p.is_active = true
  AND p.stock <= p.min_stock * 1.5
ORDER BY diferencia ASC;

-- ========================================
-- 8. RESUMEN DE SESIONES DE CAJA
-- ========================================
SELECT 
    cs.id AS sesion_id,
    u.email AS cajero,
    cs.opening_amount AS apertura,
    cs.closing_amount AS cierre,
    cs.expected_amount AS esperado,
    cs.difference AS diferencia,
    cs.status AS estado,
    cs.opened_at AS fecha_apertura,
    cs.closed_at AS fecha_cierre,
    EXTRACT(EPOCH FROM (cs.closed_at - cs.opened_at))/3600 AS horas_trabajadas,
    (SELECT COUNT(*) FROM public.sales_header sh 
     WHERE sh.user_id = cs.user_id 
       AND sh.created_at BETWEEN cs.opened_at AND COALESCE(cs.closed_at, NOW())) AS ventas_realizadas
FROM public.cash_sessions cs
JOIN public.users u ON cs.user_id = u.id
ORDER BY cs.opened_at DESC
LIMIT 20;

-- ========================================
-- 9. ANÁLISIS DE VENTAS POR HORA
-- ========================================
SELECT 
    EXTRACT(HOUR FROM created_at) AS hora,
    COUNT(*) AS numero_ventas,
    SUM(total) AS total_vendido,
    AVG(total) AS ticket_promedio,
    MIN(total) AS venta_minima,
    MAX(total) AS venta_maxima
FROM public.sales_header
WHERE status = 'completed'
  AND created_at >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY EXTRACT(HOUR FROM created_at)
ORDER BY hora;

-- ========================================
-- 10. PRODUCTOS SIN VENTAS EN LOS ÚLTIMOS 30 DÍAS
-- ========================================
SELECT 
    p.id,
    p.name AS producto,
    c.name AS categoria,
    p.price AS precio,
    p.stock AS stock_actual,
    p.created_at AS fecha_creacion,
    COALESCE(last_sale.ultima_venta, 'Nunca') AS ultima_venta
FROM public.products p
LEFT JOIN public.categories c ON p.category_id = c.id
LEFT JOIN LATERAL (
    SELECT MAX(sd.created_at) AS ultima_venta
    FROM public.sales_detail sd
    WHERE sd.product_id = p.id
) last_sale ON true
WHERE p.is_active = true
  AND (last_sale.ultima_venta IS NULL OR last_sale.ultima_venta < CURRENT_DATE - INTERVAL '30 days')
ORDER BY p.created_at DESC;

-- ========================================
-- 11. RANKING DE CAJEROS POR DESEMPEÑO
-- ========================================
SELECT 
    u.id,
    u.email,
    u.full_name AS nombre,
    COUNT(DISTINCT DATE(sh.created_at)) AS dias_trabajados,
    COUNT(sh.id) AS total_ventas,
    SUM(sh.total) AS total_vendido,
    AVG(sh.total) AS ticket_promedio,
    COUNT(sh.id) / NULLIF(COUNT(DISTINCT DATE(sh.created_at)), 0) AS ventas_por_dia,
    SUM(sh.total) / NULLIF(COUNT(DISTINCT DATE(sh.created_at)), 0) AS vendido_por_dia
FROM public.users u
LEFT JOIN public.sales_header sh ON u.id = sh.user_id 
    AND sh.status = 'completed'
    AND sh.created_at >= CURRENT_DATE - INTERVAL '30 days'
WHERE u.role = 'cajero' AND u.is_active = true
GROUP BY u.id, u.email, u.full_name
ORDER BY total_vendido DESC;

-- ========================================
-- 12. ANÁLISIS DE CAMBIO Y VUELTO
-- ========================================
SELECT 
    DATE(created_at) AS fecha,
    payment_method AS metodo_pago,
    COUNT(*) AS numero_ventas,
    AVG(total) AS promedio_venta,
    AVG(tender_amount) AS promedio_entregado,
    AVG(change_amount) AS promedio_vuelto,
    SUM(change_amount) AS total_vuelto
FROM public.sales_header
WHERE status = 'completed'
  AND payment_method = 'efectivo'
  AND tender_amount IS NOT NULL
  AND created_at >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY DATE(created_at), payment_method
ORDER BY fecha DESC;

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'CONSULTAS AVANZADAS DISPONIBLES';
    RAISE NOTICE '========================================';
    RAISE NOTICE '1. Productos más vendidos';
    RAISE NOTICE '2. Ventas por día';
    RAISE NOTICE '3. Ventas por usuario';
    RAISE NOTICE '4. Total por forma de pago';
    RAISE NOTICE '5. Caja del día';
    RAISE NOTICE '6. Top categorías';
    RAISE NOTICE '7. Productos con stock bajo';
    RAISE NOTICE '8. Resumen de sesiones';
    RAISE NOTICE '9. Ventas por hora';
    RAISE NOTICE '10. Productos sin ventas';
    RAISE NOTICE '11. Ranking de cajeros';
    RAISE NOTICE '12. Análisis de cambio';
    RAISE NOTICE '========================================';
END $$;
