-- FIX: Agregar políticas RLS para INSERT en ventas
-- Ejecuta esto en Supabase SQL Editor

-- Eliminar políticas existentes
DROP POLICY IF EXISTS "Ver ventas propias" ON sales_header;
DROP POLICY IF EXISTS "Insertar ventas propias" ON sales_header;
DROP POLICY IF EXISTS "Insertar detalles de venta" ON sales_detail;

-- Crear políticas correctas
CREATE POLICY "Ver ventas propias" ON sales_header 
FOR SELECT 
USING (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

CREATE POLICY "Insertar ventas propias" ON sales_header 
FOR INSERT 
WITH CHECK (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

-- Habilitar RLS en sales_detail
ALTER TABLE sales_detail ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Ver detalles de ventas propias" ON sales_detail 
FOR SELECT 
USING (sale_id IN (SELECT id FROM sales_header WHERE user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid())));

CREATE POLICY "Insertar detalles de venta" ON sales_detail 
FOR INSERT 
WITH CHECK (true);

-- Habilitar RLS en cash_movements
ALTER TABLE cash_movements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Ver movimientos propios" ON cash_movements 
FOR SELECT 
USING (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

CREATE POLICY "Insertar movimientos propios" ON cash_movements 
FOR INSERT 
WITH CHECK (user_id = (SELECT id FROM users WHERE auth_user_id = auth.uid()));

-- Verificar
SELECT 'Políticas RLS creadas correctamente' as status;
