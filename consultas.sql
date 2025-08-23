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

-- 6️⃣ FORMATEO MONETARIO DE PRECIOS
-- Productos con precio formateado como moneda

SELECT 
    nombre,
    '$' || TO_CHAR(precio_venta, 'FM999G999G999D00') AS precio_formateado
FROM productos
WHERE estado = 1
ORDER BY precio_venta DESC;

-- 7️⃣ RESUMEN DE CANASTA CON IVA
-- Cálculo de subtotal, IVA 19% y total por compra

SELECT 
    co.id_compra,
    co.id_cliente,
    co.fecha,
    SUM(cp.total) AS subtotal,
    ROUND(SUM(cp.total) * 0.19, 2) AS iva_19_porciento,
    ROUND(SUM(cp.total) * 1.19, 2) AS total_con_iva
FROM compras co
JOIN compras_productos cp USING (id_compra)
WHERE cp.estado = 1
GROUP BY co.id_compra, co.id_cliente, co.fecha
ORDER BY co.fecha;

-- 8️⃣ PARTICIPACIÓN POR CATEGORÍA EN VENTAS
-- Porcentaje de participación de cada categoría

SELECT 
    cat.descripcion AS categoria,
    SUM(cp.total) AS ventas_categoria,
    ROUND(
        (SUM(cp.total) * 100.0) / SUM(SUM(cp.total)) OVER (), 
        2
    ) AS porcentaje_participacion
FROM categorias cat
JOIN productos p USING (id_categoria)
JOIN compras_productos cp USING (id_producto)
WHERE cp.estado = 1
GROUP BY cat.id_categoria, cat.descripcion
ORDER BY ventas_categoria DESC;

-- 9️⃣ CLASIFICACIÓN DE STOCK DE PRODUCTOS
-- Clasifica productos por nivel de stock usando CASE

SELECT 
    nombre,
    cantidad_stock,
    CASE 
        WHEN cantidad_stock <= 250 THEN 'CRÍTICO'
        WHEN cantidad_stock <= 300 THEN 'BAJO'
        ELSE 'OK'
    END AS nivel_stock
FROM productos
WHERE estado = 1
ORDER BY cantidad_stock ASC;

-- 🔟 ÚLTIMA COMPRA POR CLIENTE
-- Obtiene la compra más reciente de cada cliente

SELECT DISTINCT ON (co.id_cliente)
    co.id_cliente,
    CONCAT(c.nombre, ' ', c.apellidos) AS cliente,
    co.fecha AS fecha_ultima_compra,
    SUM(cp.total) AS total_ultima_compra
FROM compras co
JOIN clientes c USING (id_cliente)
JOIN compras_productos cp USING (id_compra)
WHERE cp.estado = 1
GROUP BY co.id_compra, co.id_cliente, c.nombre, c.apellidos, co.fecha
ORDER BY co.id_cliente, co.fecha DESC;


