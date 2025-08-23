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

-- 1️⃣1️⃣ TOP 2 PRODUCTOS MÁS VENDIDOS POR CATEGORÍA
-- Ranking de productos por categoría usando ROW_NUMBER

SELECT 
    categoria,
    nombre,
    unidades_vendidas,
    ranking
FROM (
    SELECT 
        cat.descripcion AS categoria,
        p.nombre,
        SUM(cp.cantidad) AS unidades_vendidas,
        ROW_NUMBER() OVER (
            PARTITION BY cat.id_categoria 
            ORDER BY SUM(cp.cantidad) DESC
        ) AS ranking
    FROM categorias cat
    JOIN productos p USING (id_categoria)
    JOIN compras_productos cp USING (id_producto)
    WHERE cp.estado = 1
    GROUP BY cat.id_categoria, cat.descripcion, p.id_producto, p.nombre
) ranked
WHERE ranking <= 2
ORDER BY categoria, ranking;

-- 1️⃣2️⃣ VENTAS MENSUALES AGREGADAS
-- Análisis mensual usando DATE_TRUNC

SELECT 
    DATE_TRUNC('month', co.fecha) AS mes,
    COUNT(DISTINCT co.id_compra) AS numero_compras,
    SUM(cp.total) AS total_ventas
FROM compras co
JOIN compras_productos cp USING (id_compra)
WHERE cp.estado = 1
GROUP BY DATE_TRUNC('month', co.fecha)
ORDER BY mes;

-- 1️⃣3️⃣ PRODUCTOS QUE NUNCA SE HAN VENDIDO
-- Anti-join usando NOT EXISTS

SELECT 
    p.nombre,
    p.precio_venta,
    p.cantidad_stock
FROM productos p
WHERE p.estado = 1
  AND NOT EXISTS (
    SELECT 1
    FROM compras_productos cp
    WHERE cp.id_producto = p.id_producto
      AND cp.estado = 1
);

-- 1️⃣4️⃣ CLIENTES QUE COMPRAN CAFÉ Y PAN JUNTOS
-- Subconsulta correlacionada con EXISTS

SELECT DISTINCT
    c.id,
    CONCAT(c.nombre, ' ', c.apellidos) AS cliente
FROM clientes c
JOIN compras co ON c.id = co.id_cliente
JOIN compras_productos cp1 ON co.id_compra = cp1.id_compra
JOIN productos p1 ON cp1.id_producto = p1.id_producto
WHERE p1.nombre ILIKE '%café%'
  AND cp1.estado = 1
  AND EXISTS (
    SELECT 1
    FROM compras_productos cp2
    JOIN productos p2 ON cp2.id_producto = p2.id_producto
    WHERE cp2.id_compra = co.id_compra
      AND p2.nombre ILIKE '%pan%'
      AND cp2.estado = 1
);

-- 1️⃣5️⃣ MARGEN PORCENTUAL SIMULADO
-- Estimación de margen usando operadores aritméticos
-- (Asumiendo que el costo es 60% del precio de venta)

SELECT 
    nombre,
    precio_venta,
    ROUND(precio_venta * 0.6, 2) AS costo_estimado,
    ROUND(((precio_venta - (precio_venta * 0.6)) / precio_venta) * 100, 1) AS margen_porcentual
FROM productos
WHERE estado = 1
ORDER BY margen_porcentual DESC;

-- 1️⃣6️⃣ FILTRAR CLIENTES POR DOMINIO EMAIL
-- Expresiones regulares case-insensitive

SELECT 
    TRIM(correo_electronico) AS email,
    CONCAT(nombre, ' ', apellidos) AS cliente
FROM clientes
WHERE TRIM(correo_electronico) ~* '@example\.com$'
ORDER BY correo_electronico;

-- 1️⃣7️⃣ NORMALIZACIÓN DE NOMBRES DE CLIENTES
-- Limpieza y formato de nombres

SELECT 
    id,
    INITCAP(TRIM(nombre)) AS nombre_normalizado,
    INITCAP(TRIM(apellidos)) AS apellidos_normalizados,
    TRIM(correo_electronico) AS email_limpio
FROM clientes
ORDER BY apellidos_normalizados, nombre_normalizado;

-- 1️⃣8️⃣ PRODUCTOS CON ID PAR
-- Filtro usando operador módulo

SELECT 
    id_producto,
    nombre,
    precio_venta
FROM productos
WHERE id_producto % 2 = 0
  AND estado = 1
ORDER BY id_producto;

-- 1️⃣9️⃣ VISTA VENTAS POR COMPRA
-- Creación de vista consolidada

CREATE OR REPLACE VIEW ventas_por_compra AS
SELECT 
    co.id_compra,
    co.id_cliente,
    co.fecha,
    SUM(cp.total) AS total_compra
FROM compras co
JOIN compras_productos cp USING (id_compra)
WHERE cp.estado = 1
GROUP BY co.id_compra, co.id_cliente, co.fecha;

-- Consulta de la vista
SELECT * FROM ventas_por_compra ORDER BY fecha DESC;

-- 2️⃣0️⃣ VISTA MATERIALIZADA MENSUAL
-- Vista materializada para ventas mensuales

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_ventas_mensuales AS
SELECT 
    DATE_TRUNC('month', co.fecha) AS mes,
    COUNT(DISTINCT co.id_compra) AS compras_mes,
    SUM(cp.total) AS ventas_mes,
    ROUND(AVG(cp.total), 2) AS ticket_promedio_mes
FROM compras co
JOIN compras_productos cp USING (id_compra)
WHERE cp.estado = 1
GROUP BY DATE_TRUNC('month', co.fecha);

-- Refrescar vista materializada
REFRESH MATERIALIZED VIEW mv_ventas_mensuales;

-- Consultar vista materializada
SELECT * FROM mv_ventas_mensuales ORDER BY mes;

-- 2️⃣1️⃣ UPSERT DE PRODUCTO POR CÓDIGO DE BARRAS
-- INSERT con ON CONFLICT para actualizar o insertar

INSERT INTO productos (nombre, id_categoria, codigo_barras, precio_venta, cantidad_stock)
VALUES (
    'Café Premium Nuevo 300g', 
    (SELECT id_categoria FROM categorias WHERE descripcion = 'Café'),
    '7701234567999',
    35000.00,
    100
)
ON CONFLICT (codigo_barras) 
DO UPDATE SET 
    nombre = EXCLUDED.nombre,
    precio_venta = EXCLUDED.precio_venta;

-- 2️⃣2️⃣ RECÁLCULO DE STOCK DESCONTANDO VENTAS
-- UPDATE con subconsulta y funciones de protección

UPDATE productos 
SET cantidad_stock = GREATEST(
    COALESCE(cantidad_stock, 0) - COALESCE(vendidos.total_vendido, 0),
    0
)
FROM (
    SELECT 
        id_producto,
        SUM(cantidad) AS total_vendido
    FROM compras_productos
    WHERE estado = 1
    GROUP BY id_producto
) vendidos
WHERE productos.id_producto = vendidos.id_producto;

-- 2️⃣3️⃣ FUNCIÓN PL/PGSQL PARA TOTAL DE COMPRA
-- Función que calcula el total de una compra específica

CREATE OR REPLACE FUNCTION miscompras.fn_total_compra(p_id_compra INT)
RETURNS NUMERIC(16,2) AS $$
DECLARE
    v_total NUMERIC(16,2);
BEGIN
    SELECT COALESCE(SUM(total), 0)
    INTO v_total
    FROM compras_productos
    WHERE id_compra = p_id_compra
      AND estado = 1;
    
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- Ejemplo de uso de la función
SELECT 
    id_compra,
    miscompras.fn_total_compra(id_compra) AS total_calculado
FROM compras
LIMIT 5;

-- 2️⃣4️⃣ TRIGGER PARA DESCUENTO AUTOMÁTICO DE STOCK
-- Trigger que actualiza stock al insertar compra

-- Función del trigger
CREATE OR REPLACE FUNCTION miscompras.fn_actualizar_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE productos
    SET cantidad_stock = GREATEST(cantidad_stock - NEW.cantidad, 0)
    WHERE id_producto = NEW.id_producto;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Crear el trigger
DROP TRIGGER IF EXISTS trg_actualizar_stock ON compras_productos;
CREATE TRIGGER trg_actualizar_stock
    AFTER INSERT ON compras_productos
    FOR EACH ROW
    EXECUTE FUNCTION miscompras.fn_actualizar_stock();

-- 2️⃣5️⃣ RANKING DE PRECIOS POR CATEGORÍA
-- Posición de cada producto por precio dentro de su categoría

SELECT 
    cat.descripcion AS categoria,
    p.nombre,
    p.precio_venta,
    DENSE_RANK() OVER (
        PARTITION BY cat.id_categoria 
        ORDER BY p.precio_venta DESC
    ) AS posicion_precio
FROM categorias cat
JOIN productos p USING (id_categoria)
WHERE p.estado = 1
ORDER BY categoria, posicion_precio;

-- 2️⃣6️⃣ ANÁLISIS TEMPORAL CON LAG
-- Compara gastos entre compras consecutivas por cliente

WITH gastos_por_dia AS (
    SELECT 
        co.id_cliente,
        co.fecha::date AS dia,
        SUM(cp.total) AS gasto_dia
    FROM compras co
    JOIN compras_productos cp USING (id_compra)
    WHERE cp.estado = 1
    GROUP BY co.id_cliente, co.fecha::date
),
analisis_temporal AS (
    SELECT 
        id_cliente,
        dia,
        gasto_dia,
        LAG(gasto_dia) OVER (
            PARTITION BY id_cliente 
            ORDER BY dia
        ) AS gasto_anterior,
        gasto_dia - LAG(gasto_dia) OVER (
            PARTITION BY id_cliente 
            ORDER BY dia
        ) AS delta_gasto
    FROM gastos_por_dia
)
SELECT 
    c.nombre || ' ' || c.apellidos AS cliente,
    at.dia,
    at.gasto_dia,
    COALESCE(at.gasto_anterior, 0) AS gasto_anterior,
    COALESCE(at.delta_gasto, 0) AS diferencia
FROM analisis_temporal at
JOIN clientes c ON at.id_cliente = c.id
ORDER BY c.apellidos, at.dia;



