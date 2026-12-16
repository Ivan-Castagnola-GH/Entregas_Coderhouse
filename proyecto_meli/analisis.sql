
--Combinamos las 5 tablas para visualizar toda la informacion y verificar que los datos esten cargados correctamente
SELECT
    i.ingreso_id,
    s.nombre_seller,
    dep.nombre_deposito,
    i.fecha_ingreso,
    i.estado_ingreso,
    p.nombre_producto,
    p.categoria,
    d.cantidad_recibida,
    d.cantidad_rechazada,
    d.precio_unitario_aplicado,
    d.porcentaje_servicio
FROM ingresos i
	INNER JOIN sellers s
    	ON i.seller_id = s.seller_id
	INNER JOIN depositos dep
	    ON i.deposito_id = dep.deposito_id
	INNER JOIN detalle_ingresos d
	    ON i.ingreso_id = d.ingreso_id
	INNER JOIN productos p
	    ON d.producto_id = p.producto_id
ORDER BY i.ingreso_id;

--Identificar valores NULL en columnas críticas

SELECT
    COUNT(*) AS total_ingresos,
    COUNT(fecha_ingreso) AS ingresos_con_fecha,
    COUNT(*) - COUNT(fecha_ingreso) AS ingresos_sin_fecha
FROM ingresos;

SELECT
    COUNT(*) AS total_detalles,
    COUNT(precio_unitario_aplicado) AS detalles_con_precio,
    COUNT(*) - COUNT(precio_unitario_aplicado) AS detalles_sin_precio
FROM detalle_ingresos;

--Limpieza de precios utilizando COALESCE
--Si el precio aplicado es NULL, utilizamos el precio referencial del producto.

SELECT
    d.detalle_id,
    i.ingreso_id,
    p.nombre_producto,
    d.precio_unitario_aplicado,
    p.precio_referencial,
    COALESCE(
        d.precio_unitario_aplicado,
        p.precio_referencial
    ) AS precio_final
FROM detalle_ingresos d
INNER JOIN ingresos i
    ON d.ingreso_id = i.ingreso_id
INNER JOIN productos p
    ON d.producto_id = p.producto_id
ORDER BY d.detalle_id;

--Calculamos la facturación por cada detalle de ingreso
--Se utiliza COALESCE para reemplazar precios aplicados NULL por el precio referencial del producto.
--Solamente se facturan las unidades efectivamente recibidas.
--El porcentaje de servicio es 3% para todos los casos.

SELECT
    d.detalle_id,
    i.ingreso_id,
    s.nombre_seller,
    p.nombre_producto,
    d.cantidad_recibida,
    COALESCE(
        d.precio_unitario_aplicado, p.precio_referencial) AS precio_final,
    d.porcentaje_servicio,
    (
        d.cantidad_recibida *
        COALESCE(d.precio_unitario_aplicado, p.precio_referencial) *
        d.porcentaje_servicio / 100
    ) AS facturacion
FROM detalle_ingresos d
INNER JOIN ingresos i
    ON d.ingreso_id = i.ingreso_id
INNER JOIN sellers s
    ON i.seller_id = s.seller_id
INNER JOIN productos p
    ON d.producto_id = p.producto_id
ORDER BY d.detalle_id;

--ETAPA DE ANALISIS DE NEGOCIO--

-- TOP 5 SELLERS POR FACTURACIÓN TOTAL
--
-- El objetivo de esta consulta es identificar cuáles son los cinco
-- sellers que generan mayores ingresos para la empresa por el
-- servicio de recepción de mercadería en los depósitos.
--
-- Para calcular la facturación, multiplicamos la cantidad de unidades
-- recibidas por su precio unitario y por el porcentaje del servicio.
--
-- Utilizamos COALESCE para contemplar los casos en los que el precio
-- aplicado sea NULL. En esos casos tomamos el precio referencial
-- registrado en la tabla productos.
--
-- Relacionamos las tablas ingresos, sellers, detalle_ingresos y
-- productos mediante INNER JOIN para obtener la información necesaria.
--
-- Finalmente, agrupamos por seller, sumamos su facturación total
-- y ordenamos los resultados de mayor a menor para obtener los
-- cinco sellers con mayor facturación.
--
-- En esta consulta no filtramos los ingresos por estado. Esto es intencional
-- los ingresos rechazados tienen cantidad recibida igual a cero, por lo que no generan facturación. 
-- Los ingresos parciales, en cambio, facturan solamente las unidades aceptadas.
--
-- Además, como tenemos dos ingresos sin fecha, esta consulta los incluye
-- Podemos calcular su facturación porque conocemos sus cantidades y precios, aunque no podamos ubicarlos temporalmente.

SELECT
    s.seller_id,
    s.nombre_seller,
    SUM(
        d.cantidad_recibida *
        COALESCE(d.precio_unitario_aplicado, p.precio_referencial) *
        d.porcentaje_servicio / 100
    ) AS facturacion_total
FROM ingresos i
INNER JOIN sellers s
    ON i.seller_id = s.seller_id
INNER JOIN detalle_ingresos d
    ON i.ingreso_id = d.ingreso_id
INNER JOIN productos p
    ON d.producto_id = p.producto_id
GROUP BY
    s.seller_id,
    s.nombre_seller
ORDER BY facturacion_total DESC
LIMIT 5;

-- FACTURACIÓN TOTAL POR MES
--
-- El objetivo de esta consulta es analizar la evolución de la
-- facturación del servicio de recepción de mercadería durante 2025.
--
-- Para calcular la facturación multiplicamos las cantidades recibidas
-- por el precio unitario y por el porcentaje del servicio.
--
-- Utilizamos COALESCE para reemplazar los precios aplicados que sean
-- NULL por el precio referencial del producto.
--
-- Relacionamos las tablas ingresos, detalle_ingresos y productos
-- mediante INNER JOIN para obtener los datos necesarios.
--
-- Utilizamos DATE_TRUNC para agrupar las fechas por mes, evitando
-- que cada día genere un grupo diferente.
--
-- Excluimos los ingresos cuya fecha sea NULL, ya que no podemos
-- determinar a qué mes corresponde su facturación.
--
-- Finalmente, agrupamos por mes y ordenamos cronológicamente
-- para observar la evolución de los ingresos durante el año.

SELECT
    DATE_TRUNC('month', i.fecha_ingreso)::DATE AS mes,
    SUM(
        d.cantidad_recibida *
        COALESCE(d.precio_unitario_aplicado, p.precio_referencial) *
        d.porcentaje_servicio / 100
    	) AS facturacion_total
FROM ingresos i
INNER JOIN detalle_ingresos d
    ON i.ingreso_id = d.ingreso_id
INNER JOIN productos p
    ON d.producto_id = p.producto_id
WHERE i.fecha_ingreso IS NOT NULL
  AND i.fecha_ingreso >= '2025-01-01'
  AND i.fecha_ingreso < '2026-01-01'
GROUP BY DATE_TRUNC('month', i.fecha_ingreso)
ORDER BY mes ASC;

-- TRES PRODUCTOS CON MENOR CANTIDAD RECIBIDA
--
-- El objetivo de esta consulta es identificar cuáles son los tres
-- productos que registraron la menor cantidad de unidades recibidas
-- en los depósitos durante 2025.
--
-- Relacionamos las tablas productos, detalle_ingresos e ingresos
-- para conocer qué productos fueron recibidos y en qué fecha.
--
-- Utilizamos SUM para acumular las cantidades recibidas de cada
-- producto, considerando todos sus ingresos durante el período.
--
-- No sumamos las cantidades rechazadas, ya que el análisis busca
-- conocer exclusivamente las unidades que fueron aceptadas.
--
-- Excluimos los ingresos sin fecha y limitamos el análisis al año 2025.
--
-- Finalmente, agrupamos por producto, ordenamos de menor a mayor
-- cantidad recibida y utilizamos LIMIT 3 para mostrar los tres
-- productos con menor recepción.

SELECT
    p.producto_id,
    p.nombre_producto,
    p.categoria,
    SUM(d.cantidad_recibida) AS total_unidades_recibidas
FROM productos p
INNER JOIN detalle_ingresos d
    ON p.producto_id = d.producto_id
INNER JOIN ingresos i
    ON d.ingreso_id = i.ingreso_id
WHERE i.fecha_ingreso IS NOT NULL
  AND i.fecha_ingreso >= '2025-01-01'
  AND i.fecha_ingreso < '2026-01-01'
GROUP BY
    p.producto_id,
    p.nombre_producto,
    p.categoria
HAVING SUM(d.cantidad_recibida) > 0    
ORDER BY total_unidades_recibidas ASC
LIMIT 3;

-- RANKING DE DEPÓSITOS POR CATEGORÍA
-- Objetivo: identificar qué depósitos generan mayor facturación
-- por cada categoría de productos.
-- Primero calculamos la facturación total agrupada por depósito y categoría.
-- Luego utilizamos RANK() para ordenar los depósitos dentro de cada categoría.
-- PARTITION BY reinicia el ranking para cada categoría.
-- ORDER BY DESC asigna el puesto 1 al depósito con mayor facturación.

-- Interpretación:
-- El ranking permite comparar el rendimiento de los depósitos
-- según la facturación generada en cada categoría.
-- Se observa que Córdoba lidera en Electrónica, Rosario en Hogar,
-- Mendoza en Deportes y Buenos Aires Norte en Accesorios.
-- Esto permite identificar qué depósitos generan mayores ingresos
-- para cada categoría dentro del período analizado.

WITH facturacion_por_deposito_categoria AS (
    SELECT
        dep.deposito_id,
        dep.nombre_deposito,
        p.categoria,
        SUM(
            d.cantidad_recibida *
            COALESCE(d.precio_unitario_aplicado, p.precio_referencial) *
            d.porcentaje_servicio / 100
        ) AS facturacion_total
    FROM ingresos i
    INNER JOIN depositos dep ON i.deposito_id = dep.deposito_id
    INNER JOIN detalle_ingresos d ON i.ingreso_id = d.ingreso_id
    INNER JOIN productos p ON d.producto_id = p.producto_id
    WHERE i.fecha_ingreso IS NOT NULL
      AND i.fecha_ingreso >= '2025-01-01'
      AND i.fecha_ingreso < '2026-01-01'
    GROUP BY
        dep.deposito_id,
        dep.nombre_deposito,
        p.categoria
)
SELECT
    categoria,
    nombre_deposito,
    facturacion_total,
    RANK() OVER (
        PARTITION BY categoria
        ORDER BY facturacion_total DESC
    ) AS ranking
FROM facturacion_por_deposito_categoria
ORDER BY categoria, ranking;