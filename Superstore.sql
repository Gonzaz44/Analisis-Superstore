USE superstore;

-- CONTROL DE BASE DE DATOS

-- 1 - SE CONTROLA QUE NO HAYA NI RESULTADOS NULOS NI VACIOS

SELECT SUM(row_id IS NULL OR TRIM(row_id) = '') AS row_id,
       SUM(order_id IS NULL OR TRIM(order_id) = '') AS order_id,
       SUM(order_date IS NULL OR TRIM(order_date) = '') AS order_date,
       SUM(ship_date IS NULL OR TRIM(ship_date) = '') AS ship_date,
       SUM(ship_mode IS NULL OR TRIM(ship_mode) = '') AS ship_mode,
       SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS customer_id,
       SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS customer_name,
       SUM(Segment IS NULL OR TRIM(Segment) = '') AS Segment,
       SUM(Country IS NULL OR TRIM(Country) = '') AS Country,
       SUM(City IS NULL OR TRIM(City) = '') AS City,
       SUM(State IS NULL OR TRIM(State) = '') AS State,
       SUM(postal_code IS NULL OR TRIM(postal_code) = '') AS postal_code,
       SUM(Region IS NULL OR TRIM(Region) = '') AS Region,
       SUM(product_id IS NULL OR TRIM(product_id) = '') AS product_id,
       SUM(Category IS NULL OR TRIM(Category) = '') AS Category,
       SUM(sub_category IS NULL OR TRIM(sub_category) = '') AS sub_category,
       SUM(product_name IS NULL OR TRIM(product_name) = '') AS product_name,
       SUM(Sales IS NULL OR TRIM(Sales) = '') AS sales,
       SUM(Quantity IS NULL OR TRIM(Quantity) = '') AS quantity,
       SUM(Discount IS NULL OR TRIM(Discount) = '') AS discount,
       SUM(Profit IS NULL OR TRIM(Profit) = '') AS profit,
       SUM(order_date_ok IS NULL OR TRIM(order_date_ok) = '') AS order_date_ok,
       SUM(ship_date_ok IS NULL OR TRIM(ship_date_ok) = '') AS ship_date_ok
FROM superstore; 

-- TODO OK!



-- 2 -  SE CONTROLA QUE NO HAYA REPETIDOS



SELECT order_id, product_id, COUNT(*) AS cantidad
FROM superstore
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

SELECT order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
       segment, country, city, state, postal_code, region, product_id,
       category, sub_category, product_name, sales, quantity, discount, profit,
       order_date_ok, ship_date_ok,
       COUNT(*) AS cantidad
FROM superstore
GROUP BY order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
         segment, country, city, state, postal_code, region, product_id,
         category, sub_category, product_name, sales, quantity, discount, profit,
         order_date_ok, ship_date_ok
HAVING COUNT(*) > 1;


-- LA ORDER_ID US-2014-150119 ESTA REPETIDA; 



-- 3 - CONTROL DE VALORES DISTINTOS


SELECT ship_mode,  COUNT(*) AS cantidad
FROM superstore
GROUP BY ship_mode
ORDER BY cantidad DESC;

-- TODO OK

SELECT segment,  COUNT(*) AS cantidad
FROM superstore
GROUP BY segment
ORDER BY cantidad DESC;

-- TODO OK

SELECT country,  COUNT(*) AS cantidad
FROM superstore
GROUP BY country
ORDER BY cantidad DESC;

-- TODO OK

SELECT region,  COUNT(*) AS cantidad
FROM superstore
GROUP BY region
ORDER BY cantidad DESC;

-- TODO OK

SELECT category,  COUNT(*) AS cantidad
FROM superstore
GROUP BY category
ORDER BY cantidad DESC;

-- TODO OK

SELECT sub_category,  COUNT(*) AS cantidad
FROM superstore
GROUP BY sub_category
ORDER BY cantidad DESC;

-- TODO OK



-- 4 -  CONTROL DE MAXIMOS Y MINIMOS

SELECT MIN(sales) AS min_sales,
       MAX(sales) AS max_sales,
       min(quantity) AS min_quantity,
       max(quantity) AS max_quantity,
       min(discount) AS min_discount,
       max(discount) AS max_discount,
       min(profit) AS min_profit,
       max(profit) AS max_profit
       FROM superstore;

-- TODO OK




-- 5 -  CONTROL DE ESPACIOS



SELECT COUNT(*) AS con_espacios
FROM superstore
WHERE product_name <> TRIM(product_name);  -- HAY 16 PROUCTOS CON ESPACIOS AL INICIO O AL FINAL

SELECT COUNT(*) AS con_espacios_dobles
FROM superstore
WHERE product_name LIKE '%  %'; -- HAY 32 PRODUCTOS QUE TIENEN ESPACIOS DOBLES ADENTRO DE LA DESCRIPCION.





-- 6 -  CONTROL DE PRODUCT_ID Y PRODUCT_NAME 



SELECT product_id,
       COUNT(DISTINCT product_name) AS cant_nombres,
       GROUP_CONCAT(DISTINCT CONCAT('[', product_name, ']') SEPARATOR ' | ') AS nombres
FROM superstore
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1; -- HAY 32 PRODUCT_ID QUE TIENEN 2 NOMBRES EN EL MISMO PRODUCT_ID O TIENEN MALOS CARACTERES (SIMBOLOS)






-- 7 - CUANTAS FILAS TIENEN EL CARACTER RARO EN product_name


SELECT COUNT(*) AS con_caracteres_raros
FROM superstore
WHERE product_name LIKE '%�%';

-- HAY 278 CON CARACTERES RAROS



-- 8 - QUE NOMBRES LOS TIENEN 


SELECT DISTINCT product_name
FROM superstore
WHERE product_name LIKE '%�%';

-- CREACIÓN DE UNA NUEVA TABLA CON LOS DATOS CORREGIDOS

CREATE TABLE superstore_clean AS
SELECT * FROM superstore;


-- CANTIDAD DE FILAS

SELECT COUNT(*) FROM superstore; -- 9.994
SELECT COUNT(*) FROM superstore_clean; -- 9.994


--                         CORRECCIÓN



UPDATE superstore_clean
SET product_name = REPLACE(product_name, 'R�sum�', 'Resume')
WHERE product_name LIKE '%R�sum�%';

SELECT DISTINCT product_name
FROM superstore_clean
WHERE product_name LIKE '%Resume Paper%'; -- CONTROL OK


UPDATE superstore_clean
SET product_name = REPLACE(product_name, 'Im�ge', 'Image')
WHERE product_name LIKE '%Im�ge%';

SELECT DISTINCT product_name
FROM superstore_clean
WHERE product_name LIKE '%Image%'; -- CONTROL OK


UPDATE superstore_clean
SET product_name = REPLACE(product_name, '� x 11�', '" x 11"')
WHERE product_name LIKE '%� x 11�%';

SELECT DISTINCT product_name
FROM superstore_clean
WHERE product_name LIKE '%" x 11"%'; -- CONTROL OK


UPDATE superstore_clean
SET product_name = REPLACE(product_name, '5 �"', '5"')
WHERE product_name LIKE '%5 �"%';

SELECT DISTINCT product_name
FROM superstore_clean
WHERE product_name LIKE '%5"%'; -- CONTROL OK


UPDATE superstore_clean
SET product_name = REPLACE(product_name, ' �', ' "')
WHERE product_name LIKE '% �%';

UPDATE superstore_clean
SET product_name = REPLACE(product_name, '� ', '" ')
WHERE product_name LIKE '%� %';


SELECT DISTINCT product_name
FROM superstore_clean
WHERE product_name LIKE '%Important Message%'
   OR product_name LIKE '%Pillow Soft%'
   OR product_name LIKE '%Snap%Scratch%'
   OR product_name LIKE '%Just In Time%'
   OR product_name LIKE '%While You Were Out%';  -- CONTROL OK

UPDATE superstore_clean
SET product_name = REPLACE(product_name, '�', ' ')
WHERE product_name LIKE '%�%';

SELECT COUNT(*) AS con_caracteres_raros
FROM superstore_clean
WHERE product_name LIKE '%�%'; -- CONTROL OK


-- CORRECCIÓN DE LOS ESPACIOS


SELECT COUNT(*) AS con_espacios
FROM superstore_clean
WHERE product_name <> TRIM(product_name); -- DA 16 CON ESPACIOS

SELECT COUNT(*) AS con_espacios_dobles
FROM superstore_clean
WHERE product_name LIKE '%  %'; -- DA 32 CON ESPACIOS DOBLES


UPDATE superstore_clean
SET product_name = TRIM(product_name)
WHERE product_name <> TRIM(product_name);

UPDATE superstore_clean
SET product_name = REPLACE(product_name, '  ', ' ')
WHERE product_name LIKE '%  %';



-- FILA DUPLICADA order_id = 'US-2014-150119'

SELECT *
FROM superstore_clean
WHERE order_id = 'US-2014-150119'; -- Las filas 3406 y 3407 son idénticas en todo menos en el row_id

DELETE FROM superstore_clean
WHERE row_id = 3407;


-- PUNTO 6 CONTROL DE PRODUCT_ID Y PRODUCT_NAME DABA (HAY 32 PRODUCT_ID QUE TIENEN 2 NOMBRES EN EL MISMO PRODUCT_ID O TIENEN MALOS CARACTERES (SIMBOLOS))


SELECT product_id,
       COUNT(DISTINCT product_name) AS cant_nombres,
       GROUP_CONCAT(DISTINCT CONCAT('[', product_name, ']') SEPARATOR ' | ') AS nombres
FROM superstore_clean
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1;

-- EN LA NUEVA TABLA DETERMINO QUE LOS 32 product_id con dos productos distintos; no se corrige; se va a agrupa por product_name”.






-- -- 2 -  SE CONTROLA QUE NO HAYA REPETIDOS en la tabla nueva superstore_clean


SELECT order_id, product_id, COUNT(*) AS cantidad
FROM superstore_clean
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;


SELECT order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
       segment, country, city, state, postal_code, region, product_id,
       category, sub_category, product_name, sales, quantity, discount, profit,
       order_date_ok, ship_date_ok,
       COUNT(*) AS cantidad
FROM superstore_clean
GROUP BY order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
         segment, country, city, state, postal_code, region, product_id,
         category, sub_category, product_name, sales, quantity, discount, profit,
         order_date_ok, ship_date_ok
HAVING COUNT(*) > 1;

-- CONTROL OK




--                                     ANALISIS DE SUPERSTORE_CLEAN



SELECT *
FROM superstore_clean;


--       VENTAS Y REANTABILIDAD GENERAL

-- 1. ¿Cuál fue la facturación anual?

SELECT YEAR(order_date_ok) AS año,
ROUND(SUM(Sales), 0)  AS facturación_por_añO
FROM superstore_clean
GROUP BY año
ORDER BY año asc;


-- 2. ¿Qué ganancia se obtuvo por año?

SELECT YEAR(order_date_ok) AS año,
round(sum(Profit), 0) AS ganancia_por_año
FROM superstore_clean
GROUP BY año
ORDER BY año asc;

-- 3. ¿Cuál es la facturación de cada segmento por año?


SELECT YEAR(order_date_ok) AS año,
Segment AS segmento,
ROUND(SUM(Sales), 0) AS facturación
FROM superstore_clean
GROUP BY año, Segment
ORDER BY año ASC, Segment ASC;


-- 4. ¿Que cantidad de clientes hubo por año y cuál fue su evolución?

SELECT year(order_date_ok) AS año,
count(DISTINCT customer_id) AS cantidad_de_clientes
FROM superstore_clean sc 
GROUP BY año;

-- 5. ¿Evolución de los pedidos por año?

SELECT year(order_date_ok) AS año,
count(DISTINCT order_id) AS cantidad_de_pedidos
FROM superstore_clean
GROUP BY año;

-- 6. ¿Cuál es el ticket promedio por pedido por año?


SELECT year(order_date_ok) AS año,
ROUND( sum(sales) / count(DISTINCT order_id), 0) AS ticket_promedio
FROM superstore_clean
GROUP BY año
ORDER BY año ASC;




--                   Evolución en el tiempo


-- 7. ¿Hay estacionalidad? ¿Qué meses venden más y cuáles menos?

SELECT month(order_date_ok) AS meses,
MONTHNAME(order_date_ok) AS nombre_meses,
ROUND( sum(sales), 0) AS Facturacion_x_mes
FROM superstore_clean
GROUP BY meses, nombre_meses
ORDER BY meses ASC;



--                    Productos y categorías


-- 8. ¿Qué cantidad total hay de productos en cada categoría? Se realiza el recuento sobre product_name y no sobre product_id porque éste útimo en el archivo
-- original tenía códigos duplicados pero NO así los nombres


SELECT COALESCE(category, 'Total') AS categoria,
COUNT(DISTINCT product_name) AS cantidad_de_productos
FROM superstore_clean
GROUP BY category WITH ROLLUP
ORDER BY GROUPING(category), category;



-- 9. ¿Qué categoría vende más y cuál genera más ganancia?


SELECT category,
round(sum(sales), 0) AS facturación,
round(sum(profit), 0) AS Ganancia,
round((sum(profit) / sum(sales)) *100, 2 ) AS porcentaje
FROM superstore_clean 
GROUP BY category
ORDER BY Ganancia desc;

-- 10 . ¿Qué sub categoría vende más y cual deja mayor ganancia?

SELECT sub_category,
round(sum(sales), 0) AS facturación,
round(sum(profit), 0) AS Ganancia,
round((sum(profit) / sum(sales)) * 100, 2) AS porcentaje
FROM superstore_clean 
GROUP BY sub_category 
ORDER BY Ganancia desc;

-- 10.1 Análisis de los 3 productos que dan pérdida

SELECT YEAR(order_date_ok) AS Año,
       MONTH(order_date_ok) AS Mes,
       sub_category,
       round(sum(profit), 0) AS Ganancia
FROM superstore_clean 
WHERE sub_category in('Supplies', 'Bookcases', 'Tables')
GROUP BY sub_category, Año, Mes
ORDER BY sub_category, Año, Mes;

-- 10.2 Top ten de los productos más vendidos

SELECT 
       sub_category,
       round(sum(CASE WHEN YEAR(order_date_ok) = 2014 THEN profit ELSE 0 END), 0) AS año_2014,
       round(sum(CASE WHEN YEAR(order_date_ok) = 2015 THEN profit ELSE 0 END), 0) AS año_2015,
       round(sum(CASE WHEN YEAR(order_date_ok) = 2016 THEN profit ELSE 0 END), 0) AS año_2016,
       round(sum(CASE WHEN YEAR(order_date_ok) = 2017 THEN profit ELSE 0 END), 0) AS año_2017,
       ROUND(SUM(profit), 0) AS total
FROM superstore_clean 
GROUP BY sub_category 
ORDER BY total desc;




-- 11. ¿Qué descuento se aplica en promedio por categoría?

SELECT category,
round(avg(discount) * 100, 1 )AS Descuento_promedio
FROM superstore_clean sc 
GROUP BY category 
ORDER BY category ASC;

-- 12. ¿Qué categoría de producto  se vende mas por región?


SELECT region,
       ROUND(SUM(CASE WHEN category = 'Furniture' THEN sales ELSE 0 END), 0) AS furniture,
       ROUND(SUM(CASE WHEN category = 'Office Supplies' THEN sales ELSE 0 END), 0) AS office_supplies,
       ROUND(SUM(CASE WHEN category = 'Technology' THEN sales ELSE 0 END), 0) AS technology
FROM superstore_clean
GROUP BY region
ORDER BY region;

-- 13. ¿Qué categoría de producto  se vende mas por estado?

SELECT State,
       ROUND(SUM(CASE WHEN category = 'Furniture' THEN sales ELSE 0 END), 0) AS furniture,
       ROUND(SUM(CASE WHEN category = 'Office Supplies' THEN sales ELSE 0 END), 0) AS office_supplies,
       ROUND(SUM(CASE WHEN category = 'Technology' THEN sales ELSE 0 END), 0) AS technology,
       ROUND(SUM(sales), 0) AS total
FROM superstore_clean
GROUP BY State
ORDER BY total desc;

-- 14. ¿Qué producto es el más rentable?

SELECT product_name, sub_category,
round(sum(profit), 0) AS ganancia,
round(sum(sales), 0) AS facturacion
FROM superstore_clean sc 
GROUP BY product_name, sub_category
ORDER BY ganancia DESC
LIMIT 15;


-- 14. Rancking de productos por año

SELECT sub_category,
round(sum(CASE WHEN YEAR(order_date_ok) = 2014  THEN profit else 0 end), 0) AS ganancia
FROM superstore_clean 
GROUP BY sub_category;


--                                                          CLIENTES Y SEGMENTOS




--                              15. ¿QUE SEGMENTO (CONSUMER, CORPORATE, HOME OFFICE) VENDE MÁS Y CUÁL ES EL MÁS RENTABLE?

SELECT COALESCE(segment, 'Total') AS segmento,
round(sum(sales), 0) AS ventas,
round(sum(profit), 0) AS ganancia
FROM superstore_clean
GROUP BY segment WITH ROLLUP;

--                                     15.1 FACTURACIÓN PROMEDIO POR SEGMENTO

WITH compra_segmentos AS (
    SELECT Segment,
           ROUND(SUM(sales), 0) AS compras_total
    FROM superstore_clean
    GROUP BY Segment
),
clientes_segmentos AS (
    SELECT Segment,
           COUNT(DISTINCT customer_id) AS clientes
    FROM superstore_clean
    GROUP BY Segment
)
SELECT c.Segment,
       c.compras_total,
       k.clientes,
       ROUND(c.compras_total / k.clientes, 0) AS facturacion_promedio
FROM compra_segmentos c
JOIN clientes_segmentos k ON c.Segment = k.Segment;




--                                           16. ¿QUIÉNES SON LOS 10 MEJORES CLIENTES POR VENTAS? 

SELECT customer_name,
round(sum(sales), 0) AS ventas
FROM superstore_clean
GROUP BY customer_name
ORDER BY ventas desc
LIMIT 10;

--                            16.1 ¿QUÉ CONSUMEN ESTOS CLIENTES DEL TOP 10?

SELECT customer_name, Category,
round(sum(sales), 0) AS ventas
FROM superstore_clean 
WHERE customer_name IN('Sean Miller', 'Tamara Chand', 'Raymond Buch', 'Tom Ashbrook', 'Adrian Barton', 'Ken Lonsdale', 'Sanjit Chand', 'Hunter Lopez', 'Sanjit Engle', 'Christopher Conant')
GROUP BY customer_name, category
ORDER BY customer_name, ventas DESC;




--                                    17. ¿CUÁNTOS CLIENTES COMPRARON UNA SOLA VEZ Y CUANTOS REPITIERON LA COMPRA?



--                                       CLIENTES QUE COMPRARON UNA SOLA VEZ

SELECT COUNT(*) AS clientes_una_compra
FROM (
    SELECT customer_name,
           COUNT(DISTINCT order_id) AS compras
    FROM superstore_clean
    GROUP BY customer_name
    HAVING compras = 1
) AS resumen;

--                                               CLIENTES QUE COMPRARON MÁS DE UNA VEZ

SELECT COUNT(*) AS clientes_mas_de_una_compra
FROM (
    SELECT customer_name,
           COUNT(DISTINCT order_id) AS compras
    FROM superstore_clean
    GROUP BY customer_name
    HAVING compras > 1
) AS resumen;

--                                                   18. FACTURACIÓN Y CANTIDAD DE CLIENTES POR ESTADOS

SELECT State,
       COUNT(DISTINCT customer_id) AS cantidad_de_clientes,
       round(sum(sales), 0) AS facturación
FROM superstore_clean sc 
GROUP BY State
ORDER BY facturación DESC LIMIT 10;




--                                                  19. CANTIDAD DE CLIENTES POR REGIÓN

SELECT region,
       COUNT(*) AS cantidad_de_clientes
FROM (
    SELECT customer_id,
           region,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY SUM(sales) DESC) AS numero
    FROM superstore_clean
    GROUP BY customer_id, region
) AS t
WHERE numero = 1
GROUP BY region
ORDER BY cantidad_de_clientes DESC;



--                                              20. FACTURACIÓN POR CIUDAD Y CANTIDAD DE CLIENTES



SELECT city,
round(sum(sales), 0) AS facturacion,
count(DISTINCT customer_id) AS clientes
FROM superstore_clean sc 
GROUP BY city ORDER BY facturacion DESC LIMIT 10;


--                                                         21. ¿QUE MODO DE ENVÍO SE UTILIZA MÁS?

SELECT ship_mode,
round(count(DISTINCT order_id), 0) AS cantidad_de_envios
FROM superstore_clean sc 
GROUP BY ship_mode;



--                                                       22 DEMORA PROMEDIO EN DÍAS POR TIPO DE ENVÍO


SELECT ship_mode,
       ROUND(AVG(diferencia), 2) AS dias_promedio
FROM (
    SELECT order_id,
           ship_mode,
           MAX(DATEDIFF(ship_date_ok, order_date_ok)) AS diferencia
    FROM superstore_clean
    GROUP BY order_id, ship_mode
) AS calculo
GROUP BY ship_mode
ORDER BY dias_promedio DESC;


--                                                         23. CANTIDAD Y TIPO DE ENVÍO POR SEGMENTO



SELECT Segment, ship_mode,
count(DISTINCT order_id) AS cantidad
FROM superstore_clean
GROUP BY Segment, ship_mode
ORDER BY Segment, cantidad DESC;


