/*Script Prueba punto 5 y 6 Sentencias */
USE nexosport;


-- Uso Sentencias DDL

-- 1 ALTER TABLE
-- Agregar una columna para registrar la fecha de la última compra del cliente
ALTER TABLE clientes ADD COLUMN fecha_ultima_compra DATE;

-- Agregar una restriccion para asegurar que el limite de credito no sea negativo
ALTER TABLE clientes ADD CONSTRAINT chk_limite_credito_positivo CHECK (limite_credito >= 0);

ALTER TABLE productos COMMENT = 'Catalogo centralizado de articulos deportivos de NexoSport';
ALTER TABLE productos MODIFY COLUMN precio_base DECIMAL(12,2) NOT NULL COMMENT 'Precio base minorista sin descuentos';

-- 2. CREATE INDEX
-- Crear un indice en la tabla pedidos para busquedas rapidas
CREATE INDEX pedidos_fecha_estado ON pedidos(fecha, estado);

-- Crear indice para agilizar la busqueda de codigos de seguimiento en logistica
CREATE INDEX seguimiento_codigo ON seguimiento_envios(codigo_tracking);

-- 3 DROP TABLE (Demostración)
-- Crear una tabla temporal para reportes y luego eliminarla
CREATE TABLE tmp_reporte_mensual (
    id_reporte INT AUTO_INCREMENT PRIMARY KEY,
    fecha_generado TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_ventas DECIMAL(12,2)
);
DROP TABLE tmp_reporte_mensual;

-- 4 TRUNCATE 
-- Crear y vaciar una tabla de logs rapidamente
CREATE TABLE log_auditoria (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    descripcion TEXT
);
INSERT INTO log_auditoria (descripcion) VALUES ('Inicio de mantenimiento'), ('Actualizacion de catálogo');
TRUNCATE TABLE log_auditoria;
DROP TABLE log_auditoria;


-- SECCIÓN 2: DEMOSTRACIONES DE OPERACIONES DML

-- 1 SELECT 
-- A: Estado de envios en tiempo real 
SELECT 
    ped.numero_pedido,
    CONCAT(u.nombre, ' ', u.apellido) AS cliente,
    emp.nombre AS empresa_transporte,
    seg.codigo_tracking,
    seg.estado_envio,
    ped.metodo_envio
FROM pedidos ped
INNER JOIN clientes cl ON ped.id_cliente = cl.id_cliente
INNER JOIN usuarios u ON cl.id_cliente = u.id_usuario
INNER JOIN seguimiento_envios seg ON ped.id_pedido = seg.id_pedido
INNER JOIN empresas_transporte emp ON seg.id_empresa = emp.id_empresa
WHERE ped.estado NOT IN ('entregado', 'cancelado')
ORDER BY ped.fecha DESC;

-- B: Impacto de cupones de descuento en ventas 
SELECT 
    cup.codigo_promocional,
    cup.porcentaje_descuento,
    COUNT(uso.id_uso) AS veces_utilizado,
    SUM(ped.descuento) AS total_dinero_descontado,
    SUM(ped.total) AS total_ingresos_generados
FROM cupones_descuento cup
LEFT JOIN uso_cupones uso ON cup.id_cupon = uso.id_cupon
LEFT JOIN pedidos ped ON uso.id_pedido = ped.id_pedido
GROUP BY cup.id_cupon, cup.codigo_promocional, cup.porcentaje_descuento
ORDER BY veces_utilizado DESC;

-- C: Productos activos con su stock y categoría
SELECT 
    p.nombre AS producto,
    c.nombre AS categoria,
    prov.nombre AS proveedor,
    i.stock_actual,
    p.precio_base
FROM productos p
INNER JOIN categorias c ON p.id_categoria = c.id_categoria
LEFT JOIN proveedores prov ON p.id_proveedor = prov.id_proveedor
INNER JOIN inventario i ON p.id_producto = i.id_producto
WHERE p.estado = 'activo' AND i.stock_actual < i.stock_minimo;


-- 2 INSERT

-- Insertar una nueva empresa de logística
-- Insertar una nueva empresa de logística
INSERT INTO empresas_transporte (nombre, telefono, email_contacto)
VALUES ('Transportes Cuyo Express', '0810-555-8899', 'contacto@cuyoexpress.com.ar');

-- Insertar un nuevo producto y su inventario
INSERT INTO productos (nombre, descripcion, marca, color, precio_base, estado, id_categoria, id_proveedor)
VALUES ('Zapatillas Running', 'Calzado ligero', 'Nike', 'Negro', 145000.00, 'activo', 1, 1);

INSERT INTO inventario (id_producto, stock_actual, stock_minimo, ubicacion)
VALUES (LAST_INSERT_ID(), 15, 3, 'Góndola A3');


-- 3 UPDATE

-- actualizar precios base por ajuste inflacionario (12%) para la categoría 5
UPDATE productos
SET precio_base = ROUND(precio_base * 1.12, 2)
WHERE id_categoria = 5;

-- avanzar el estado de un envio logistico a "en tránsito"
UPDATE seguimiento_envios
SET estado_envio = 'en_transito'
WHERE codigo_tracking = 'AND-9988776655' AND estado_envio = 'despachado';


-- 4 DELETE
-- 4 DELETE

-- Apagar Safe Updates temporalmente
SET SQL_SAFE_UPDATES = 0;

-- Eliminar carritos abandonados antiguos
DELETE FROM carritos
WHERE estado = 'abandonado' 
  AND fecha_actualizacion < NOW() - INTERVAL 30 DAY;



-- Eliminar cupones de descuento inactivos que ya han vencido
DELETE FROM cupones_descuento
WHERE estado = 'inactivo' 
  AND fecha_vencimiento < CURRENT_DATE;
  
-- Volver a encender Safe Updates por seguridad
SET SQL_SAFE_UPDATES = 1;