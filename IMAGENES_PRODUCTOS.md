# 🖼️ URLs de Imágenes para Productos

## Frutas
```sql
-- Manzana Roja
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?w=400' WHERE name = 'Manzana Roja';

-- Plátano
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400' WHERE name = 'Plátano Seda';

-- Naranja
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1547514701-42782101795e?w=400' WHERE name = 'Naranja Jugo';

-- Mandarina
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1611105637889-281587d2c9b9?w=400' WHERE name = 'Mandarina';

-- Limón
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1590502593747-42a996133562?w=400' WHERE name = 'Limón';
```

## Verduras
```sql
-- Papa
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400' WHERE name = 'Papa Amarilla';

-- Zanahoria
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400' WHERE name = 'Zanahoria';

-- Tomate
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=400' WHERE name = 'Tomate';

-- Brócoli
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400' WHERE name = 'Brócoli';

-- Pimiento
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1525607551316-4a8e16d1f9ba?w=400' WHERE name = 'Pimiento';

-- Pepino
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1568584711271-e88a6c3d6b8e?w=400' WHERE name = 'Pepino';
```

## Bulbos
```sql
-- Cebolla Roja
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400' WHERE name = 'Cebolla Roja';

-- Cebolla Blanca
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1508747703725-719777637510?w=400' WHERE name = 'Cebolla Blanca';

-- Ajo
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1588855933979-25d2997538eb?w=400' WHERE name = 'Ajo';
```

## Tropicales
```sql
-- Piña
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400' WHERE name = 'Piña Golden';

-- Mango
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1553279768-865429fa0078?w=400' WHERE name = 'Mango';

-- Palta
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=400' WHERE name = 'Palta Fuerte';
```

## Tubérculos
```sql
-- Camote
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1596097635121-14b63b8a66cf?w=400' WHERE name = 'Camote Morado';
```

## Frutales
```sql
-- Fresa
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=400' WHERE name = 'Fresa';

-- Uva
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1599819177331-6d0b4cd4e2b9?w=400' WHERE name = 'Uva Verde';

-- Kiwi
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1585059895524-72359e06133a?w=400' WHERE name = 'Kiwi';
```

## Hortalizas y Hierbas
```sql
-- Lechuga
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400' WHERE name = 'Lechuga';

-- Perejil
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1629302933863-e28a8b8e2d5f?w=400' WHERE name = 'Perejil';

-- Espinaca
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400' WHERE name = 'Espinaca';

-- Apio
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400' WHERE name = 'Apio';
```

---

## 🚀 Ejecutar TODO de una vez

Copia y pega esto en Supabase SQL Editor:

```sql
-- ACTUALIZAR TODAS LAS IMÁGENES
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?w=400' WHERE name = 'Manzana Roja';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400' WHERE name = 'Plátano Seda';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1547514701-42782101795e?w=400' WHERE name = 'Naranja Jugo';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1611105637889-281587d2c9b9?w=400' WHERE name = 'Mandarina';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1590502593747-42a996133562?w=400' WHERE name = 'Limón';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400' WHERE name = 'Papa Amarilla';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400' WHERE name = 'Zanahoria';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=400' WHERE name = 'Tomate';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400' WHERE name = 'Brócoli';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1525607551316-4a8e16d1f9ba?w=400' WHERE name = 'Pimiento';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1568584711271-e88a6c3d6b8e?w=400' WHERE name = 'Pepino';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400' WHERE name = 'Cebolla Roja';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1508747703725-719777637510?w=400' WHERE name = 'Cebolla Blanca';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1588855933979-25d2997538eb?w=400' WHERE name = 'Ajo';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400' WHERE name = 'Piña Golden';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1553279768-865429fa0078?w=400' WHERE name = 'Mango';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=400' WHERE name = 'Palta Fuerte';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1596097635121-14b63b8a66cf?w=400' WHERE name = 'Camote Morado';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=400' WHERE name = 'Fresa';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1599819177331-6d0b4cd4e2b9?w=400' WHERE name = 'Uva Verde';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1585059895524-72359e06133a?w=400' WHERE name = 'Kiwi';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400' WHERE name = 'Lechuga';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1629302933863-e28a8b8e2d5f?w=400' WHERE name = 'Perejil';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400' WHERE name = 'Espinaca';
UPDATE products SET image_url = 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400' WHERE name = 'Apio';
```

---

## 💡 Formato de URL Recomendado

Para Unsplash:
```
https://images.unsplash.com/photo-XXXXXXXXX?w=400
```

Parámetros útiles:
- `?w=400` - Ancho de 400px
- `?w=400&h=400` - 400x400px
- `?w=400&q=80` - Calidad 80%
- `?w=400&fit=crop` - Recortar para ajustar

