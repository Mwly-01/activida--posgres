SET search_path TO miscompras;

-- 1️⃣ TOP 10 PRODUCTOS POR UNIDADES VENDIDAS
-- Obtiene los productos más vendidos con su ingreso total
-- Usa JOIN USING, SUM(), GROUP BY, ORDER BY y LIMIT

SELECT 
    p.nombre,
    SUM(cp.cantidad) AS unidades_vendidas,
    SUM(cp.total) AS ingreso_total
FROM productos p
JOIN compras_productos cp USING (id_producto)
WHERE cp.estado = 1
GROUP BY p.id_producto, p.nombre
ORDER BY unidades_vendidas DESC, ingreso_total DESC
LIMIT 10;

-- 2️⃣ TOTAL PAGADO PROMEDIO Y MEDIANA POR COMPRA
-- Calcula estadísticas de las compras usando subconsultas y ventanas

SELECT 
    ROUND(AVG(total_compra), 2) AS promedio_por_compra,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_compra), 2) AS mediana_por_compra
FROM (
    SELECT 
        id_compra,
        SUM(total) AS total_compra
    FROM compras_productos
    WHERE estado = 1
    GROUP BY id_compra
) AS totales_compras;

-- 3️⃣ RANKING DE CLIENTES POR GASTO TOTAL
-- Lista clientes con ranking global usando funciones de ventana

SELECT 
    CONCAT(c.nombre, ' ', c.apellidos) AS cliente,
    COUNT(DISTINCT co.id_compra) AS numero_compras,
    SUM(cp.total) AS gasto_total,
    RANK() OVER (ORDER BY SUM(cp.total) DESC) AS ranking_gasto
FROM clientes c
JOIN compras co USING (id_cliente)
JOIN compras_productos cp USING (id_compra)
WHERE cp.estado = 1
GROUP BY c.id, c.nombre, c.apellidos
ORDER BY gasto_total DESC;

-- 4️⃣ VENTAS DIARIAS CON CTE
-- Análisis diario usando Common Table Expression

WITH ventas_diarias AS (
    SELECT 
        co.fecha::date AS dia,
        COUNT(DISTINCT co.id_compra) AS numero_compras,
        SUM(cp.total) AS total_ventas
    FROM compras co
    JOIN compras_productos cp USING (id_compra)
    WHERE cp.estado = 1
    GROUP BY co.fecha::date
)
SELECT 
    dia,
    numero_compras,
    ROUND(total_ventas / numero_compras, 2) AS ticket_promedio,
    total_ventas
FROM ventas_diarias
ORDER BY dia;

-- 5️⃣ BÚSQUEDA E-COMMERCE DE PRODUCTOS CON "CAF"
-- Búsqueda case-insensitive con filtros de stock y estado

SELECT 
    nombre,
    precio_venta,
    cantidad_stock
FROM productos
WHERE estado = 1
  AND cantidad_stock > 0
  AND nombre ILIKE 'caf%'
ORDER BY precio_venta DESC;


