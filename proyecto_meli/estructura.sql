
-- =============================================
-- PROYECTO MELI
-- Analisis de ingresos de mercaderia y facturacion
-- =============================================


-- 1. TABLA SELLERS

CREATE TABLE sellers (
    seller_id SERIAL PRIMARY KEY,
    nombre_seller VARCHAR(100) NOT NULL,
    ciudad VARCHAR(80),
    fecha_registro DATE NOT NULL
);


-- 2. TABLA DEPOSITOS

CREATE TABLE depositos (
    deposito_id SERIAL PRIMARY KEY,
    nombre_deposito VARCHAR(100) NOT NULL,
    ciudad VARCHAR(80) NOT NULL,
    capacidad_unidades INTEGER NOT NULL
);


-- 3. TABLA PRODUCTOS

CREATE TABLE productos (
    producto_id SERIAL PRIMARY KEY,
    seller_id INTEGER NOT NULL REFERENCES sellers(seller_id),
    nombre_producto VARCHAR(120) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    precio_referencial NUMERIC(12,2) NOT null --precio que tiene registrado el producto en su catálogo--
);


-- 4. TABLA INGRESOS

CREATE TABLE ingresos (
    ingreso_id SERIAL PRIMARY KEY,
    seller_id INTEGER NOT NULL REFERENCES sellers(seller_id),
    deposito_id INTEGER NOT NULL REFERENCES depositos(deposito_id),
    fecha_ingreso DATE,
    estado_ingreso VARCHAR(30) NOT NULL
);


-- 5. TABLA DETALLE_INGRESOS

CREATE TABLE detalle_ingresos (
    detalle_id SERIAL PRIMARY KEY,
    ingreso_id INTEGER NOT NULL REFERENCES ingresos(ingreso_id),
    producto_id INTEGER NOT NULL REFERENCES productos(producto_id),
    cantidad_recibida INTEGER NOT NULL, --unidades aceptadas por el depósito--
    cantidad_rechazada INTEGER NOT NULL, --unidades que no fueron aceptadas--
    precio_unitario_aplicado NUMERIC(12,2), --precio utilizado al momento de recibir la mercadería. Puede ser NULL para practicar la limpieza.--
    porcentaje_servicio NUMERIC(5,2) NOT null --porcentaje que cobra la empresa por la recepción--
);


-- INSERCION DE DATOS --


-- =============================================
-- INSERT DE SELLERS
-- =============================================

INSERT INTO sellers (nombre_seller, ciudad, fecha_registro)
VALUES
('TecnoShop', 'Buenos Aires', '2023-02-15'),
('ElectroMax', 'Cordoba', '2022-08-10'),
('HogarPlus', 'Rosario', '2023-05-20'),
('ModaUrbana', 'Buenos Aires', '2024-01-12'),
('DeportesTotal', 'Mendoza', '2022-11-03'),
('MegaStore', 'Cordoba', '2023-07-18'),
('CasaIdeal', 'Rosario', '2024-03-25'),
('GamerZone', 'Buenos Aires', '2022-04-09'),
('AccesoriosYA', 'La Plata', '2023-09-14'),
('MundoFitness', 'Mendoza', '2024-02-08'),
('TechWorld', 'Buenos Aires', '2022-06-21'),
('DecoHogar', 'Cordoba', '2023-12-05'),
('UrbanStyle', 'Rosario', '2024-04-17'),
('FullElectro', 'Buenos Aires', '2022-09-30'),
('SportMarket', 'La Plata', '2023-03-11'),
('BazarCentral', 'Cordoba', '2024-05-22'),
('DigitalHouse', 'Buenos Aires', '2023-01-19'),
('ConfortHome', 'Rosario', '2022-12-14'),
('FashionPoint', 'Mendoza', '2024-06-02'),
('MegaDeportes', 'Buenos Aires', '2023-08-27'),
('TodoComputacion', 'Cordoba', '2022-03-16'),
('MueblesExpress', 'Rosario', '2024-07-09'),
('OutletUrbano', 'Buenos Aires', '2023-10-04'),
('ElectroHogar', 'La Plata', '2022-05-13'),
('FitLife', 'Mendoza', '2024-08-19'),
('GadgetStore', 'Buenos Aires', '2023-04-23'),
('DecoDesign', 'Cordoba', '2022-10-07'),
('SportHouse', 'Rosario', '2024-09-11'),
('ModaExpress', 'Buenos Aires', '2023-06-29'),
('ImportadoraSur', 'Mendoza', '2022-07-25');


-- =============================================
-- INSERT DE DEPOSITOS
-- =============================================

INSERT INTO depositos (nombre_deposito, ciudad, capacidad_unidades)
VALUES
('Deposito Buenos Aires Norte', 'Buenos Aires', 50000),
('Deposito Buenos Aires Sur', 'Buenos Aires', 35000),
('Deposito Cordoba', 'Cordoba', 25000),
('Deposito Rosario', 'Rosario', 20000),
('Deposito Mendoza', 'Mendoza', 15000);

--Verificamos que se vean 30 sellers y 5 depositos--
SELECT COUNT(*) FROM sellers;

SELECT COUNT(*) FROM depositos;


-- =============================================
-- INSERT DE PRODUCTOS
-- =============================================

INSERT INTO productos (seller_id, nombre_producto, categoria, precio_referencial)
VALUES
-- SELLER 1: TecnoShop
(1, 'Notebook Lenovo', 'Informatica', 850000),
(1, 'Mouse Logitech', 'Accesorios', 35000),
(1, 'Tablet Lenovo', 'Electronica', 420000),
(1, 'Camara de seguridad WiFi', 'Electronica', 95000),
-- SELLER 2: ElectroMax
(2, 'Smart TV 55 pulgadas', 'Electronica', 750000),
(2, 'Parlante Bluetooth', 'Electronica', 85000),
(2, 'Notebook Acer', 'Informatica', 780000),
-- SELLER 3: HogarPlus
(3, 'Licuadora', 'Hogar', 95000),
(3, 'Cafetera', 'Hogar', 120000),
(3, 'Espejo decorativo', 'Decoracion', 65000),
-- SELLER 4: ModaUrbana
(4, 'Campera deportiva', 'Indumentaria', 110000),
(4, 'Zapatillas urbanas', 'Indumentaria', 95000),
(4, 'Mochila urbana', 'Accesorios', 55000),
-- SELLER 5: DeportesTotal
(5, 'Bicicleta mountain bike', 'Deportes', 450000),
(5, 'Pelota de futbol', 'Deportes', 45000),
(5, 'Remera deportiva', 'Indumentaria', 32000),
-- SELLER 6: MegaStore
(6, 'Tablet Samsung', 'Electronica', 380000),
(6, 'Auriculares inalambricos', 'Electronica', 65000),
-- SELLER 7: CasaIdeal
(7, 'Sillon dos cuerpos', 'Hogar', 680000),
(7, 'Mesa ratona', 'Hogar', 150000),
-- SELLER 8: GamerZone
(8, 'Teclado gamer', 'Accesorios', 125000),
(8, 'Monitor gamer 27 pulgadas', 'Informatica', 420000),
(8, 'Consola de videojuegos', 'Electronica', 850000),
-- SELLER 9: AccesoriosYA
(9, 'Funda para celular', 'Accesorios', 12000),
(9, 'Cargador USB', 'Accesorios', 18000),
-- SELLER 10: MundoFitness
(10, 'Mancuernas', 'Deportes', 55000),
(10, 'Cinta para correr', 'Deportes', 750000),
(10, 'Calza deportiva', 'Indumentaria', 48000),
-- SELLER 11: TechWorld
(11, 'Smartphone Samsung', 'Electronica', 950000),
(11, 'Smartwatch', 'Electronica', 180000),
-- SELLER 12: DecoHogar
(12, 'Lampara de pie', 'Hogar', 85000),
(12, 'Estanteria', 'Hogar', 175000),
(12, 'Reloj de pared', 'Decoracion', 38000),
-- SELLER 13: UrbanStyle
(13, 'Remera deportiva', 'Indumentaria', 35000),
(13, 'Buzo de algodon', 'Indumentaria', 65000),
-- SELLER 14: FullElectro
(14, 'Heladera', 'Electronica', 1100000),
(14, 'Microondas', 'Electronica', 220000),
(14, 'Mouse inalambrico', 'Informatica', 28000),
-- SELLER 15: SportMarket
(15, 'Pelota de basquet', 'Deportes', 65000),
(15, 'Raqueta de tenis', 'Deportes', 145000),
-- SELLER 16: BazarCentral
(16, 'Juego de ollas', 'Hogar', 180000),
(16, 'Vajilla completa', 'Hogar', 95000),
-- SELLER 17: DigitalHouse
(17, 'Notebook HP', 'Informatica', 920000),
(17, 'Disco SSD 1TB', 'Informatica', 110000),
-- SELLER 18: ConfortHome
(18, 'Colchon dos plazas', 'Hogar', 480000),
(18, 'Almohada viscoelastica', 'Hogar', 45000),
-- SELLER 19: FashionPoint
(19, 'Pantalon jean', 'Indumentaria', 75000),
(19, 'Camisa formal', 'Indumentaria', 68000),
-- SELLER 20: MegaDeportes
(20, 'Bicicleta fija', 'Deportes', 380000),
(20, 'Set de pesas', 'Deportes', 95000),
-- SELLER 21: TodoComputacion
(21, 'Monitor 24 pulgadas', 'Informatica', 280000),
(21, 'Teclado mecanico', 'Informatica', 135000),
-- SELLER 22: MueblesExpress
(22, 'Escritorio de oficina', 'Hogar', 320000),
(22, 'Silla ergonomica', 'Hogar', 250000),
-- SELLER 23: OutletUrbano
(23, 'Campera de invierno', 'Indumentaria', 145000),
(23, 'Zapatillas running', 'Indumentaria', 125000),
-- SELLER 24: ElectroHogar
(24, 'Aspiradora', 'Hogar', 195000),
(24, 'Ventilador de pie', 'Hogar', 85000),
-- SELLER 25: FitLife
(25, 'Banda elastica', 'Deportes', 18000),
(25, 'Colchoneta fitness', 'Deportes', 32000),
(25, 'Botella deportiva', 'Accesorios', 18000),
-- SELLER 26: GadgetStore
(26, 'Camara web', 'Accesorios', 75000),
(26, 'Hub USB', 'Accesorios', 28000),
(26, 'Parlante inteligente', 'Electronica', 125000),
-- SELLER 27: DecoDesign
(27, 'Cuadro decorativo', 'Hogar', 45000),
(27, 'Espejo de pared', 'Hogar', 110000),
-- SELLER 28: SportHouse
(28, 'Guantes de boxeo', 'Deportes', 85000),
(28, 'Bolso deportivo', 'Deportes', 65000),
-- SELLER 29: ModaExpress
(29, 'Vestido casual', 'Indumentaria', 95000),
(29, 'Campera de cuero', 'Indumentaria', 280000),
-- SELLER 30: ImportadoraSur
(30, 'Smart TV 43 pulgadas', 'Electronica', 580000),
(30, 'Consola de videojuegos', 'Electronica', 850000);


--Verificamos la cantidad de productos y categorias de cada seller
SELECT
    s.nombre_seller,
    COUNT(p.producto_id) AS cantidad_productos,
    COUNT(DISTINCT p.categoria) AS cantidad_categorias
FROM sellers s
INNER JOIN productos p
    ON s.seller_id = p.seller_id
GROUP BY s.seller_id, s.nombre_seller
ORDER BY cantidad_categorias DESC, cantidad_productos DESC;

SELECT COUNT(*) AS total_productos
FROM productos;

--El ingreso de la mercaderia puede ser recibido, parcial o rechazado
--Algunas fechas de ingreso contienen NULL a proposito para posteriormente utilizar coalesce en la limpieza de datos
INSERT INTO ingresos (seller_id, deposito_id, fecha_ingreso, estado_ingreso)
VALUES
(1, 1, '2025-01-10', 'Recibido'),
(2, 3, '2025-01-18', 'Recibido'),
(3, 4, '2025-01-25', 'Parcial'),
(4, 2, '2025-02-05', 'Recibido'),
(5, 5, '2025-02-14', 'Recibido'),
(6, 3, '2025-02-22', 'Parcial'),
(7, 4, '2025-03-03', 'Recibido'),
(8, 1, '2025-03-12', 'Recibido'),
(9, 2, '2025-03-20', 'Rechazado'),
(10, 5, '2025-04-02', 'Recibido'),
(11, 1, '2025-04-11', 'Recibido'),
(12, 3, '2025-04-19', 'Parcial'),
(13, 4, '2025-05-04', 'Recibido'),
(14, 2, '2025-05-13', 'Recibido'),
(15, 5, '2025-05-21', 'Recibido'),
(16, 3, '2025-06-06', 'Parcial'),
(17, 1, '2025-06-15', 'Recibido'),
(18, 4, '2025-06-24', 'Recibido'),
(19, 5, '2025-07-03', 'Recibido'),
(20, 2, '2025-07-12', 'Parcial'),
(21, 3, '2025-07-20', 'Recibido'),
(22, 4, '2025-08-05', 'Recibido'),
(23, 1, '2025-08-14', 'Recibido'),
(24, 2, '2025-08-23', 'Rechazado'),
(25, 5, '2025-09-02', 'Recibido'),
(26, 1, '2025-09-11', 'Parcial'),
(27, 3, '2025-09-20', 'Recibido'),
(28, 4, '2025-10-04', 'Recibido'),
(29, 2, '2025-10-13', 'Recibido'),
(30, 5, '2025-10-22', 'Parcial'),
(1, 3, '2025-11-05', 'Recibido'),
(2, 1, '2025-11-14', 'Recibido'),
(3, 4, NULL, 'Parcial'),
(8, 2, '2025-12-06', 'Recibido'),
(14, 3, NULL, 'Recibido'),
(20, 5, '2025-12-18', 'Recibido');

--Verificamos que 2 ingresos no tengan fecha y el resto si
SELECT
    COUNT(*) AS total_ingresos,
    COUNT(fecha_ingreso) AS ingresos_con_fecha,
    COUNT(*) - COUNT(fecha_ingreso) AS ingresos_sin_fecha
FROM ingresos;

INSERT INTO detalle_ingresos
(ingreso_id, producto_id, cantidad_recibida, cantidad_rechazada,
 precio_unitario_aplicado, porcentaje_servicio)
VALUES
-- INGRESO 1: Seller 1 - Recibido
(1, 1, 10, 0, 850000, 3.00),
(1, 2, 25, 0, 35000, 3.00),
-- INGRESO 2: Seller 2 - Recibido
(2, 5, 8, 0, 750000, 3.00),
(2, 6, 15, 0, 85000, 3.00),
-- INGRESO 3: Seller 3 - Parcial
(3, 8, 12, 2, 95000, 3.00),
(3, 9, 8, 2, 120000, 3.00),
-- INGRESO 4: Seller 4 - Recibido
(4, 11, 20, 0, 110000, 3.00),
(4, 12, 15, 0, 95000, 3.00),
-- INGRESO 5: Seller 5 - Recibido
(5, 14, 5, 0, 450000, 3.00),
(5, 15, 30, 0, 45000, 3.00),
-- INGRESO 6: Seller 6 - Parcial
(6, 17, 10, 3, 380000, 3.00),
(6, 18, 20, 5, 65000, 3.00),
-- INGRESO 7: Seller 7 - Recibido
(7, 19, 4, 0, 680000, 3.00),
(7, 20, 12, 0, 150000, 3.00),
-- INGRESO 8: Seller 8 - Recibido
(8, 21, 15, 0, 125000, 3.00),
(8, 22, 8, 0, 420000, 3.00),
-- INGRESO 9: Seller 9 - Rechazado
(9, 24, 0, 20, 12000, 3.00),
(9, 25, 0, 15, 18000, 3.00),
-- INGRESO 10: Seller 10 - Recibido
(10, 26, 25, 0, 55000, 3.00),
(10, 27, 3, 0, 750000, 3.00),
-- INGRESO 11: Seller 11 - Recibido
(11, 29, 6, 0, 950000, 3.00),
(11, 30, 12, 0, 180000, 3.00),
-- INGRESO 12: Seller 12 - Parcial
(12, 31, 10, 2, 85000, 3.00),
(12, 32, 8, 2, 175000, 3.00),
-- INGRESO 13: Seller 13 - Recibido
(13, 34, 15, 0, 35000, 3.00),
(13, 35, 10, 0, 65000, 3.00),
-- INGRESO 14: Seller 14 - Recibido
(14, 36, 4, 0, 1100000, 3.00),
(14, 37, 10, 0, 220000, 3.00),
-- INGRESO 15: Seller 15 - Recibido
(15, 39, 12, 0, 65000, 3.00),
(15, 40, 8, 0, 145000, 3.00),
-- INGRESO 16: Seller 16 - Parcial
(16, 41, 10, 3, 180000, 3.00),
(16, 42, 15, 5, 95000, 3.00),
-- INGRESO 17: Seller 17 - Recibido
(17, 43, 5, 0, 920000, 3.00),
(17, 44, 20, 0, 110000, 3.00),
-- INGRESO 18: Seller 18 - Recibido
(18, 45, 6, 0, 480000, 3.00),
(18, 46, 15, 0, 45000, 3.00),
-- INGRESO 19: Seller 19 - Recibido
(19, 47, 20, 0, 75000, 3.00),
(19, 48, 12, 0, 68000, 3.00),
-- INGRESO 20: Seller 20 - Parcial
(20, 49, 5, 2, 380000, 3.00),
(20, 50, 10, 4, 95000, 3.00),
-- INGRESO 21: Seller 21 - Recibido
(21, 51, 12, 0, 280000, 3.00),
(21, 52, 15, 0, 135000, 3.00),
-- INGRESO 22: Seller 22 - Recibido
(22, 53, 8, 0, 320000, 3.00),
(22, 54, 10, 0, 250000, 3.00),
-- INGRESO 23: Seller 23 - Recibido
(23, 55, 15, 0, 145000, 3.00),
(23, 56, 20, 0, 125000, 3.00),
-- INGRESO 24: Seller 24 - Rechazado
(24, 57, 0, 12, 195000, 3.00),
(24, 58, 0, 10, 85000, 3.00),
-- INGRESO 25: Seller 25 - Recibido
(25, 59, 30, 0, 18000, 3.00),
(25, 60, 20, 0, 32000, 3.00),
-- INGRESO 26: Seller 26 - Parcial
(26, 62, 10, 3, 75000, 3.00),
(26, 63, 15, 5, 28000, 3.00),
-- INGRESO 27: Seller 27 - Recibido
(27, 65, 12, 0, 45000, 3.00),
(27, 66, 8, 0, 110000, 3.00),
-- INGRESO 28: Seller 28 - Recibido
(28, 67, 10, 0, 85000, 3.00),
(28, 68, 15, 0, 65000, 3.00),
-- INGRESO 29: Seller 29 - Recibido
(29, 69, 8, 0, 95000, 3.00),
(29, 70, 5, 0, 280000, 3.00),
-- INGRESO 30: Seller 30 - Parcial
(30, 71, 6, 2, 580000, 3.00),
(30, 72, 4, 1, 850000, 3.00),
-- INGRESO 31: Seller 1 - Recibido
(31, 3, 8, 0, 420000, 3.00),
(31, 4, 15, 0, 95000, 3.00),
-- INGRESO 32: Seller 2 - Recibido
(32, 5, 6, 0, 750000, 3.00),
(32, 7, 10, 0, 780000, 3.00),
-- INGRESO 33: Seller 3 - Parcial (fecha del ingreso NULL)
(33, 8, 10, 2, NULL, 3.00),
(33, 10, 8, 2, 65000, 3.00),
-- INGRESO 34: Seller 8 - Recibido
(34, 21, 10, 0, 125000, 3.00),
(34, 23, 6, 0, 850000, 3.00),
-- INGRESO 35: Seller 14 - Recibido (fecha del ingreso NULL)
(35, 36, 3, 0, NULL, 3.00),
(35, 38, 8, 0, 28000, 3.00),
-- INGRESO 36: Seller 20 - Recibido
(36, 49, 12, 0, 380000, 3.00),
(36, 50, 15, 0, 95000, 3.00);

--Verificamos la carga de datos
SELECT COUNT(*) AS total_detalles
FROM detalle_ingresos;
