# Análisis de ingresos de mercadería y facturación logística de sellers con PostgreSQL

Proyecto final (MELI) del curso de SQL con PostgreSQL inspirado en la logística de Mercado Libre. Se analiza un conjunto de operaciones ficticias de recepción de mercadería durante 2025 para estudiar la facturación generada por el servicio logístico de los depósitos.

El objetivo es identificar qué sellers generan mayores ingresos, cómo evoluciona la facturación mensualmente, qué productos tienen menor volumen de recepción y qué depósitos presentan mejor rendimiento según la categoría de los productos.

> **Aclaración:** los datos utilizados son sintéticos y fueron creados con fines educativos. Los resultados no representan operaciones ni información real de Mercado Libre ni de ninguna otra empresa.

## 1. Problema de negocio

La recepción de mercadería es una operación logística mediante la cual los sellers envían sus productos a los depósitos para que sean recibidos y almacenados.

Este servicio representa una fuente de ingresos para la empresa. Por eso, resulta importante analizar qué sellers generan mayor facturación, cómo se distribuyen los ingresos a lo largo del año y qué diferencias existen entre los depósitos según las categorías de productos que reciben.

Las preguntas que guían el análisis son:

1. ¿Qué sellers generan mayor facturación por el servicio de recepción?
2. ¿Cómo evoluciona la facturación mes a mes?
3. ¿Qué productos registran el menor volumen de recepción?
4. ¿Qué depósitos generan mayor facturación dentro de cada categoría?

## 2. Dataset

La base de datos se creó en PostgreSQL con el nombre `proyecto_meli` y está compuesta por cinco tablas relacionadas.

### Modelo de datos

```mermaid
erDiagram
    sellers ||--o{ productos : ofrece
    sellers ||--o{ ingresos : realiza
    depositos ||--o{ ingresos : recibe
    ingresos ||--o{ detalle_ingresos : contiene
    productos ||--o{ detalle_ingresos : identifica

    sellers {
        int seller_id PK
        varchar nombre_seller
        varchar ciudad
        date fecha_registro
    }

    depositos {
        int deposito_id PK
        varchar nombre_deposito
        varchar ciudad
        int capacidad_unidades
    }

    productos {
        int producto_id PK
        int seller_id FK
        varchar nombre_producto
        varchar categoria
        numeric precio_referencial
    }

    ingresos {
        int ingreso_id PK
        int seller_id FK
        int deposito_id FK
        date fecha_ingreso
        varchar estado_ingreso
    }

    detalle_ingresos {
        int detalle_id PK
        int ingreso_id FK
        int producto_id FK
        int cantidad_recibida
        int cantidad_rechazada
        numeric precio_unitario_aplicado
        numeric porcentaje_servicio
    }
```

### Composición del dataset

| Tabla              | Registros | Contenido                                                      |
| ------------------ | --------: | -------------------------------------------------------------- |
| `sellers`          |        30 | Sellers que utilizan el servicio de recepción.                 |
| `depositos`        |         5 | Depósitos donde se recibe la mercadería.                       |
| `productos`        |        72 | Productos asociados a los sellers, clasificados por categoría. |
| `ingresos`         |        36 | Operaciones de recepción de mercadería durante 2025.           |
| `detalle_ingresos` |        72 | Productos, cantidades y valores asociados a cada ingreso.      |

El conjunto de datos contempla distintas categorías, entre ellas Electrónica, Hogar, Deportes, Indumentaria, Accesorios e Informática.

## 3. Estructura del repositorio

El repositorio contiene tres archivos principales:

| Archivo          | Contenido                                                                             |
| ---------------- | ------------------------------------------------------------------------------------- |
| `estructura.sql` | Creación de las tablas e inserción de los datos ficticios.                            |
| `analisis.sql`   | Consultas de control, limpieza y análisis de los datos, con comentarios explicativos. |
| `README.md`      | Descripción del proyecto, metodología, resultados y conclusiones.                     |

## 4. Cómo ejecutar

**Requisitos:** PostgreSQL y una herramienta para ejecutar consultas SQL, como DBeaver.

### Con DBeaver

1. Conectarse a PostgreSQL.
2. Crear una base de datos llamada `proyecto_meli`.
3. Seleccionar la nueva base de datos.
4. Abrir el archivo `estructura.sql` y ejecutarlo como script.
5. Abrir el archivo `analisis.sql` y ejecutar las consultas para visualizar los resultados.

El archivo `estructura.sql` contiene la creación de las cinco tablas y la carga de los datos necesarios para reproducir el análisis.

## 5. Limpieza y control de datos

Antes de realizar los análisis se verificaron los valores nulos presentes en columnas importantes para los cálculos y la agrupación temporal.

Se identificaron los siguientes casos:

| Problema detectado              |   Cantidad | Tratamiento                                                          | Justificación                                                                                     |
| ------------------------------- | ---------: | -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `fecha_ingreso` nula            | 2 ingresos | Se excluyen de los análisis mensuales.                               | Sin una fecha no es posible determinar a qué mes corresponde cada operación.                      |
| `precio_unitario_aplicado` nulo | 2 detalles | Se utiliza `COALESCE(precio_unitario_aplicado, precio_referencial)`. | Permite calcular la facturación utilizando el precio referencial cuando falta el precio aplicado. |

### Otros criterios utilizados

- **Tipos de datos:** se utilizaron `DATE` para las fechas y `NUMERIC` para los importes y porcentajes, evitando trabajar con tipos inadecuados para valores monetarios.
- **Relaciones:** se utilizaron claves primarias y foráneas para relacionar sellers, depósitos, productos e ingresos.
- **Fechas:** los análisis mensuales y los análisis de productos y depósitos consideran el período comprendido entre el 1 de enero y el 31 de diciembre de 2025, excluyendo los ingresos sin fecha.
- **Precios:** se utiliza `COALESCE()` para evitar que los precios nulos impidan calcular la facturación.

### Criterio de facturación

Para estimar los ingresos generados por el servicio de recepción se definió una tarifa porcentual sobre el valor de las unidades efectivamente recibidas.

La fórmula utilizada es:

**Facturación = Cantidad recibida × Precio unitario × Porcentaje del servicio / 100**

Por ejemplo, si se reciben 10 unidades de un producto cuyo precio unitario es de $500.000 y el porcentaje del servicio es del 3%, la facturación correspondiente es de $150.000.

Se consideran únicamente las unidades aceptadas durante la recepción. Las unidades rechazadas no generan facturación.

Además, el precio aplicado se conserva en el detalle de cada operación para representar el valor utilizado al momento de la recepción. Si este dato no está disponible, se utiliza el precio referencial del catálogo.

## 6. Hallazgos

### 6.1 Los cinco sellers con mayor facturación

Se identificaron los cinco sellers que generaron mayores ingresos mediante el servicio de recepción de mercadería.

| Puesto | Seller       | Facturación |
| -----: | ------------ | ----------: |
|      1 | ElectroMax   |    $587.250 |
|      2 | TecnoShop    |    $424.800 |
|      3 | GamerZone    |    $347.550 |
|      4 | FullElectro  |    $303.720 |
|      5 | MegaDeportes |    $265.050 |

ElectroMax ocupa el primer puesto, con una facturación de $587.250, seguido por TecnoShop, con $424.800. La diferencia entre ambos es de $162.450.

Estos resultados permiten identificar cuáles son los sellers que generan mayores ingresos para la empresa a través del servicio de recepción.

**Criterio temporal:** esta consulta contempla todos los ingresos registrados, incluso aquellos que no tienen fecha de recepción. Por ese motivo, su alcance temporal no es exactamente igual al de los análisis que requieren una fecha válida.

### 6.2 Facturación total por mes

Se calculó la facturación correspondiente a cada mes de 2025, agrupando las operaciones según su fecha de ingreso.

| Mes        | Facturación |
| ---------- | ----------: |
| Enero      |    $562.500 |
| Febrero    |    $369.750 |
| Marzo      |    $292.650 |
| Abril      |    $412.050 |
| Mayo       |    $291.450 |
| Junio      |    $407.400 |
| Julio      |    $316.530 |
| Agosto     |    $292.050 |
| Septiembre |    $113.100 |
| Octubre    |    $325.950 |
| Noviembre  |    $512.550 |
| Diciembre  |    $370.050 |

Enero fue el mes con mayor facturación, alcanzando $562.500. Por otro lado, septiembre registró el valor más bajo, con $113.100.

También se observa una recuperación importante durante noviembre, cuando la facturación alcanzó $512.550, convirtiéndose en el segundo mes con mayor ingreso del período.

Estos resultados muestran que la facturación presentó variaciones a lo largo del año. La caída registrada en septiembre y la posterior recuperación de noviembre podrían ser puntos de partida para investigar cambios en el volumen de mercadería recibida o en la actividad de los sellers.

Los dos ingresos sin fecha fueron excluidos de este análisis, ya que no es posible asignarlos a un mes determinado.

### 6.3 Productos con menor volumen de recepción

Se identificaron los tres productos con menor cantidad de unidades efectivamente recibidas durante 2025.

| Producto           | Categoría   | Unidades recibidas |
| ------------------ | ----------- | -----------------: |
| Cinta para correr  | Deportes    |                  3 |
| Sillón dos cuerpos | Hogar       |                  4 |
| Heladera           | Electrónica |                  4 |

La Cinta para correr fue el producto con menor volumen de recepción, con apenas 3 unidades aceptadas durante el período. Por su parte, el Sillón dos cuerpos y la Heladera registraron 4 unidades cada uno.

Para realizar este análisis se utilizó la condición `HAVING SUM(cantidad_recibida) > 0`, con el objetivo de excluir los productos que no registraron unidades aceptadas.

**Aclaración sobre el criterio utilizado:** sin esta condición, la consulta también incluiría productos con cero unidades recibidas. En nuestro conjunto de datos, esos productos están asociados a ingresos completamente rechazados. Ese enfoque permitiría investigar los rechazos totales, mientras que el análisis seleccionado se concentra en los productos que sí tuvieron recepción efectiva.

Es importante aclarar que un bajo volumen de recepción no implica necesariamente una baja demanda comercial, ya que el proyecto no contempla las ventas posteriores de los productos.

### 6.4 Ranking de depósitos por categoría

Se utilizó la función de ventana `RANK()` para ordenar los depósitos según la facturación generada dentro de cada categoría de productos.

Los resultados obtenidos fueron:

| Categoría    | Depósito           | Facturación | Ranking |
| ------------ | ------------------ | ----------: | ------: |
| Accesorios   | Buenos Aires Norte |    $117.600 |       1 |
| Accesorios   | Buenos Aires Sur   |     $37.500 |       2 |
| Deportes     | Mendoza            |    $489.900 |       1 |
| Deportes     | Buenos Aires Sur   |     $85.500 |       2 |
| Deportes     | Rosario            |     $54.750 |       3 |
| Electrónica  | Córdoba            |    $514.800 |       1 |
| Electrónica  | Buenos Aires Norte |    $370.800 |       2 |
| Electrónica  | Buenos Aires Sur   |    $351.000 |       3 |
| Electrónica  | Mendoza            |    $206.400 |       4 |
| Hogar        | Rosario            |    $457.050 |       1 |
| Hogar        | Córdoba            |    $206.850 |       2 |
| Hogar        | Buenos Aires Sur   |          $0 |       3 |
| Indumentaria | Buenos Aires Sur   |    $173.550 |       1 |
| Indumentaria | Buenos Aires Norte |    $140.250 |       2 |
| Indumentaria | Mendoza            |     $69.480 |       3 |
| Indumentaria | Rosario            |     $35.250 |       4 |
| Informática  | Buenos Aires Norte |    $793.800 |       1 |
| Informática  | Córdoba            |    $161.550 |       2 |

Entre los principales resultados se destacan:

- **Informática:** Buenos Aires Norte lidera con $793.800, siendo la mayor facturación registrada entre todas las categorías.
- **Electrónica:** Córdoba ocupa el primer puesto con $514.800.
- **Deportes:** Mendoza lidera con $489.900.
- **Hogar:** Rosario ocupa el primer puesto con $457.050.
- **Accesorios:** Buenos Aires Norte lidera con $117.600.
- **Indumentaria:** Buenos Aires Sur registra la mayor facturación, con $173.550.

Se observa que Buenos Aires Norte lidera en dos categorías: Accesorios e Informática.

Por otro lado, Buenos Aires Sur aparece en la categoría Hogar con una facturación de $0. Esto se debe a que existen registros asociados a esa combinación de depósito y categoría, pero no hubo unidades aceptadas que generaran ingresos.

El uso de `RANK()` permite realizar esta comparación de manera independiente para cada categoría, reiniciando el ranking al comenzar una nueva categoría.

## 7. Conclusiones y recomendaciones

A partir de los análisis realizados se pueden identificar diferencias importantes en la facturación generada por los sellers, los meses del año y los depósitos según las categorías de productos recibidos.

Los principales hallazgos son:

1. **Concentración de facturación en determinados sellers.** ElectroMax lidera el ranking con $587.250, seguido por TecnoShop con $424.800. Identificar a estos sellers permite reconocer cuáles tienen mayor participación en los ingresos del servicio.

2. **Variaciones en la facturación mensual.** Enero fue el mes con mayor facturación, mientras que septiembre registró el valor más bajo. La recuperación observada en noviembre podría justificar un análisis más profundo del volumen de recepciones durante esos meses.

3. **Productos con bajo volumen de recepción.** La Cinta para correr, el Sillón dos cuerpos y la Heladera registraron las menores cantidades de unidades aceptadas entre los productos con recepción positiva. Estos resultados permiten identificar productos que podrían requerir un seguimiento específico.

4. **Diferencias de rendimiento entre depósitos.** Buenos Aires Norte lidera en Accesorios e Informática, mientras que Córdoba, Mendoza, Rosario y Buenos Aires Sur ocupan el primer puesto en otras categorías. Esto permite observar que el rendimiento de cada depósito varía según el tipo de mercadería recibida.

En conjunto, el análisis permite comprender mejor cómo se generan los ingresos del servicio de recepción y proporciona información que puede utilizarse como punto de partida para evaluar el comportamiento de los sellers y el desempeño de los depósitos.

## 8. Limitaciones del análisis

- Los datos son ficticios y se utilizan exclusivamente con fines educativos.
- El período analizado comprende un solo año, por lo que no es posible establecer tendencias de largo plazo ni realizar comparaciones interanuales.
- El proyecto analiza exclusivamente el proceso de recepción de mercadería y la facturación asociada al servicio.
- No se contemplan las ventas posteriores, los egresos de mercadería ni el stock actual de los depósitos.
- No se incluyen costos operativos, por lo que los importes calculados representan facturación estimada y no rentabilidad.
- Los precios referenciales utilizados para reemplazar valores faltantes pueden no coincidir con el precio que se hubiera aplicado efectivamente en cada operación.
- Los ingresos sin fecha no pueden incorporarse a los análisis mensuales.

## 9. Herramientas y conceptos utilizados

**Herramientas:**

- PostgreSQL
- DBeaver
- GitHub

**Conceptos y funciones SQL:**

- `CREATE TABLE` e `INSERT INTO`
- Claves primarias y foráneas
- `INNER JOIN`
- `GROUP BY`
- `SUM()`
- `COALESCE()`
- `DATE_TRUNC()`
- `HAVING`
- CTE (`WITH`)
- Funciones de ventana (`RANK()`)
- `ORDER BY` y `LIMIT`
