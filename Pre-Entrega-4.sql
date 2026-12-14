USE Ventas_Tech_DB;

-- Consulta 1 - Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio por mes.
-- Cada fila de la tabla ventas se considera un pedido.
-- Con los datos de M3 (todo marzo 2024) devuelve una sola fila.

SELECT
    MONTH(fecha_venta)                          AS mes,
    SUM(cantidad * precio_unitario)             AS total_facturado,
    COUNT(*)                                    AS cantidad_pedidos,
    ROUND(AVG(cantidad * precio_unitario), 2)   AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- Consulta 2 - Ranking de productos
-- Top 5 de productos por total facturado, con unidades vendidas.
-- Nota: la consigna menciona TOP 5 (sintaxis de SQL Server);
-- en MySQL el equivalente es LIMIT 5 al final de la consulta.

SELECT
    id_producto,
    SUM(cantidad)                       AS unidades_vendidas,
    SUM(cantidad * precio_unitario)     AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC
LIMIT 5;


-- Consulta 3 - Clientes recurrentes
-- Clientes con mas de un pedido, con cantidad de pedidos y total gastado.

SELECT
    id_cliente,
    COUNT(*)                            AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)     AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- Consulta 4 - Productos por encima / por debajo del promedio
-- Se compara el total de cada producto contra el PROMEDIO DE LOS
-- TOTALES POR PRODUCTO (no contra el promedio de las filas de ventas).
-- El CTE calcula el total por producto y la subconsulta su promedio.

WITH totales_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM totales_por_producto
ORDER BY total_facturado DESC;


-- Consulta auxiliar (opcional) - Participacion de cada producto
-- Sirve para redactar los hallazgos con porcentajes concretos.

SELECT
    id_producto,
    SUM(cantidad * precio_unitario) AS total_facturado,
    ROUND(
        SUM(cantidad * precio_unitario) * 100.0
        / (SELECT SUM(cantidad * precio_unitario) FROM ventas), 2
    ) AS porcentaje_facturacion
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- HALLAZGOS

-- 1. El producto 1 (Laptop Pro 15) concentra el 55,87% de la
--    facturacion de marzo 2024 ($3.600 de un total de $6.444) con solo
--    3 unidades vendidas. Depender tanto de un solo producto es un
--    riesgo comercial.
-- 2. Solo 2 de los 6 productos (1 y 3, ambos de Computacion) quedan por
--    encima del promedio de facturacion por producto ($1.074): entre
--    los dos suman el 76,82% de lo facturado.
-- 3. El producto 2 (Mouse Inalambrico) es el que mas unidades vende
--    (13) pero queda 5to en facturacion ($364). Ademas, los 5 clientes
--    compraron 2 veces cada uno; el cliente 1 es el de mayor gasto
--    ($2.640, el 41% del total).
