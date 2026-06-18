-- ============================================================================
-- ARCHIVO: 03_objetos.sql (Versión MySQL)
-- BASE DE DATOS: NexoSport (Versión Final 23 Tablas)
-- DESCRIPCIÓN: Creación de 5 Vistas, 5 Triggers y 5 Procedimientos Almacenados
--              Integrando lógica de negocio para Cupones y Logística.
-- ============================================================================

USE nexosport;

-- ============================================================================
-- SECCIÓN 1: 5 VISTAS (Reportes y Consultas Frecuentes)
-- ============================================================================

-- Vista 1: Catálogo Activo con Precios y Stock (Multitabla básica)
CREATE OR REPLACE VIEW vw_catalogo_activo AS
SELECT 
    p.id_producto,
    p.nombre AS producto,
    p.marca,
    c.nombre AS categoria,
    p.precio_base,
    i.stock_actual,
    i.ubicacion
FROM productos p
INNER JOIN categorias c ON p.id_categoria = c.id_categoria
INNER JOIN inventario i ON p.id_producto = i.id_producto
WHERE p.estado = 'activo';

-- Vista 2: Estado de Envíos de Logística (Uso de nueva mejora)
CREATE OR REPLACE VIEW vw_logistica_envios AS
SELECT 
    ped.numero_pedido,
    CONCAT(u.nombre, ' ', u.apellido) AS cliente,
    emp.nombre AS empresa_transporte,
    seg.codigo_tracking,
    seg.estado_envio,
    seg.fecha_actualizacion
FROM seguimiento_envios seg
INNER JOIN pedidos ped ON seg.id_pedido = ped.id_pedido
INNER JOIN empresas_transporte emp ON seg.id_empresa = emp.id_empresa
INNER JOIN clientes cl ON ped.id_cliente = cl.id_cliente
INNER JOIN usuarios u ON cl.id_cliente = u.id_usuario
ORDER BY seg.fecha_actualizacion DESC;

-- Vista 3: Rendimiento de Cupones de Descuento (Uso de nueva mejora)
CREATE OR REPLACE VIEW vw_rendimiento_cupones AS
SELECT 
    cup.codigo_promocional,
    cup.porcentaje_descuento,
    COUNT(uso.id_uso) AS cantidad_usos,
    COALESCE(SUM(ped.descuento), 0) AS total_dinero_descontado,
    cup.estado
FROM cupones_descuento cup
LEFT JOIN uso_cupones uso ON cup.id_cupon = uso.id_cupon
LEFT JOIN pedidos ped ON uso.id_pedido = ped.id_pedido
GROUP BY cup.id_cupon, cup.codigo_promocional, cup.porcentaje_descuento, cup.estado
ORDER BY cantidad_usos DESC;

-- Vista 4: Ranking de Productos Más Vendidos (Consultas Agrupadas)
CREATE OR REPLACE VIEW vw_ranking_productos AS
SELECT 
    p.id_producto,
    p.nombre,
    c.nombre AS categoria,
    COALESCE(SUM(dp.cantidad), 0) AS total_unidades_vendidas,
    COALESCE(SUM(dp.subtotal), 0) AS total_dinero_generado,
    ROUND(AVG(o.calificacion), 1) AS rating_promedio
FROM productos p
INNER JOIN categorias c ON c.id_categoria = p.id_categoria
LEFT JOIN detalle_pedido dp ON dp.id_producto = p.id_producto
LEFT JOIN pedidos ped ON ped.id_pedido = dp.id_pedido AND ped.estado IN ('confirmado', 'enviado', 'entregado')
LEFT JOIN opiniones o ON o.id_producto = p.id_producto AND o.estado = 'visible'
GROUP BY p.id_producto, p.nombre, c.nombre
ORDER BY total_unidades_vendidas DESC;

-- Vista 5: Saldo Actualizado de Cuenta Corriente Mayorista (Subconsultas/CTE)
CREATE OR REPLACE VIEW vw_saldo_ctacte_mayorista AS
WITH UltimosMovimientos AS (
    SELECT id_cliente, saldo_posterior,
           ROW_NUMBER() OVER (PARTITION BY id_cliente ORDER BY fecha DESC, id_movimiento DESC) as rn
    FROM cuenta_corriente
)
SELECT 
    cl.id_cliente,
    cl.razon_social,
    cl.cuit,
    cl.limite_credito,
    COALESCE(um.saldo_posterior, 0) AS saldo_deuda_actual,
    (cl.limite_credito - COALESCE(um.saldo_posterior, 0)) AS credito_disponible
FROM clientes cl
LEFT JOIN UltimosMovimientos um ON um.id_cliente = cl.id_cliente AND um.rn = 1
WHERE cl.tipo_cliente = 'mayorista';


-- ============================================================================
-- SECCIÓN 2: 5 TRIGGERS (Automatizaciones DML)
-- ============================================================================

DELIMITER $$

-- Trigger 1: Calcular subtotal de la línea de pedido automáticamente
CREATE TRIGGER trg_calc_subtotal_detalle
BEFORE INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
    SET NEW.subtotal = NEW.cantidad * NEW.precio_unitario;
END$$

-- Trigger 2: Descontar stock e insertar movimiento histórico al vender
CREATE TRIGGER trg_descontar_stock_venta
AFTER INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
    DECLARE v_stock_anterior INT;
    DECLARE v_stock_posterior INT;
    DECLARE v_id_cliente INT;

    -- Obtener stock actual
    SELECT stock_actual INTO v_stock_anterior
    FROM inventario WHERE id_producto = NEW.id_producto;

    SET v_stock_posterior = v_stock_anterior - NEW.cantidad;

    -- Actualizar tabla de inventario
    UPDATE inventario
    SET stock_actual = v_stock_posterior
    WHERE id_producto = NEW.id_producto;

    -- Obtener cliente para la trazabilidad
    SELECT id_cliente INTO v_id_cliente
    FROM pedidos WHERE id_pedido = NEW.id_pedido;

    -- Registrar en el historial de movimientos
    INSERT INTO movimientos_stock (
        id_producto, tipo_movimiento, cantidad, stock_anterior, stock_posterior, referencia, id_usuario
    ) VALUES (
        NEW.id_producto, 'salida_venta', NEW.cantidad, v_stock_anterior, v_stock_posterior, 
        CONCAT('Venta automática - Pedido #', NEW.id_pedido), v_id_cliente
    );
END$$

-- Trigger 3: Cambiar producto a 'agotado' si el stock llega a cero
CREATE TRIGGER trg_alerta_stock_agotado
AFTER UPDATE ON inventario
FOR EACH ROW
BEGIN
    IF NEW.stock_actual <= 0 AND OLD.stock_actual > 0 THEN
        UPDATE productos
        SET estado = 'agotado'
        WHERE id_producto = NEW.id_producto;
    END IF;
END$$

-- Trigger 4: Sincronizar estado de envío con el estado del pedido (Mejora Logística)
CREATE TRIGGER trg_sync_estado_pedido_envio
AFTER UPDATE ON seguimiento_envios
FOR EACH ROW
BEGIN
    -- Si la empresa de transporte marca el paquete como entregado, el pedido se completa
    IF NEW.estado_envio = 'entregado' AND OLD.estado_envio != 'entregado' THEN
        UPDATE pedidos 
        SET estado = 'entregado' 
        WHERE id_pedido = NEW.id_pedido;
    END IF;
END$$

-- Trigger 5: Actualizar la fecha del carrito cuando se agrega un ítem
CREATE TRIGGER trg_upd_fecha_carrito
AFTER INSERT ON items_carrito
FOR EACH ROW
BEGIN
    UPDATE carritos 
    SET fecha_actualizacion = CURRENT_TIMESTAMP 
    WHERE id_carrito = NEW.id_carrito;
END$$


-- ============================================================================
-- SECCIÓN 3: 5 PROCEDIMIENTOS ALMACENADOS (Lógica Transaccional Compleja)
-- ============================================================================

-- Procedimiento 1: Ingreso de nueva mercadería al depósito
CREATE PROCEDURE sp_registrar_entrada_stock(
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_id_usuario INT,
    IN p_referencia TEXT
)
BEGIN
    DECLARE v_stock_ant INT;
    DECLARE v_stock_post INT;

    IF p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad a ingresar debe ser mayor a cero.';
    END IF;

    SELECT stock_actual INTO v_stock_ant FROM inventario WHERE id_producto = p_id_producto;
    SET v_stock_post = v_stock_ant + p_cantidad;

    UPDATE inventario SET stock_actual = v_stock_post WHERE id_producto = p_id_producto;

    INSERT INTO movimientos_stock (id_producto, tipo_movimiento, cantidad, stock_anterior, stock_posterior, referencia, id_usuario) 
    VALUES (p_id_producto, 'entrada', p_cantidad, v_stock_ant, v_stock_post, p_referencia, p_id_usuario);

    -- Si estaba agotado, lo vuelve a activar
    IF v_stock_ant = 0 THEN
        UPDATE productos SET estado = 'activo' WHERE id_producto = p_id_producto AND estado = 'agotado';
    END IF;
END$$

-- Procedimiento 2: Aplicar cupón de descuento a un pedido (Mejora Cupones)
CREATE PROCEDURE sp_aplicar_cupon_descuento(
    IN p_id_pedido INT,
    IN p_codigo VARCHAR(50),
    IN p_id_cliente INT
)
BEGIN
    DECLARE v_id_cupon INT;
    DECLARE v_porcentaje DECIMAL(5,2);
    DECLARE v_subtotal DECIMAL(12,2);
    DECLARE v_monto_descuento DECIMAL(12,2);
    DECLARE v_fecha_vencimiento DATE;
    DECLARE v_estado_cupon VARCHAR(20);

    -- Validar existencia y estado del cupón
    SELECT id_cupon, porcentaje_descuento, fecha_vencimiento, estado 
    INTO v_id_cupon, v_porcentaje, v_fecha_vencimiento, v_estado_cupon
    FROM cupones_descuento WHERE codigo_promocional = p_codigo;

    IF v_id_cupon IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cupón no encontrado.';
    END IF;

    IF v_estado_cupon = 'inactivo' OR v_fecha_vencimiento < CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cupón está inactivo o vencido.';
    END IF;

    -- Obtener subtotal del pedido
    SELECT subtotal INTO v_subtotal FROM pedidos WHERE id_pedido = p_id_pedido;

    -- Calcular y aplicar descuento
    SET v_monto_descuento = (v_subtotal * v_porcentaje) / 100;

    UPDATE pedidos 
    SET descuento = v_monto_descuento, 
        total = subtotal - v_monto_descuento 
    WHERE id_pedido = p_id_pedido;

    -- Registrar el uso para métricas
    INSERT INTO uso_cupones (id_cupon, id_pedido, id_cliente) 
    VALUES (v_id_cupon, p_id_pedido, p_id_cliente);
END$$

-- Procedimiento 3: Generar despacho logístico (Mejora Logística)
CREATE PROCEDURE sp_despachar_pedido_logistica(
    IN p_id_pedido INT,
    IN p_id_empresa INT
)
BEGIN
    DECLARE v_codigo_tracking VARCHAR(100);
    DECLARE v_estado_pedido VARCHAR(20);

    SELECT estado INTO v_estado_pedido FROM pedidos WHERE id_pedido = p_id_pedido;

    IF v_estado_pedido = 'cancelado' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede despachar un pedido cancelado.';
    END IF;

    -- Generar código de tracking simulado (Prefijo TRK + Año + ID)
    SET v_codigo_tracking = CONCAT('TRK-', YEAR(CURRENT_DATE), '-', LPAD(p_id_pedido, 6, '0'));

    INSERT INTO seguimiento_envios (id_pedido, id_empresa, codigo_tracking, estado_envio)
    VALUES (p_id_pedido, p_id_empresa, v_codigo_tracking, 'despachado');

    -- Actualizar estado general del pedido
    UPDATE pedidos SET estado = 'enviado' WHERE id_pedido = p_id_pedido;
END$$

-- Procedimiento 4: Procesar pago en Cuenta Corriente (Mayoristas)
CREATE PROCEDURE sp_procesar_pago_ctacte(
    IN p_id_cliente INT,
    IN p_monto DECIMAL(12,2),
    IN p_descripcion TEXT
)
BEGIN
    DECLARE v_saldo_anterior DECIMAL(12,2);
    DECLARE v_saldo_posterior DECIMAL(12,2);

    IF p_monto <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pago debe ser mayor a cero.';
    END IF;

    -- Buscar último saldo
    SELECT saldo_posterior INTO v_saldo_anterior
    FROM cuenta_corriente WHERE id_cliente = p_id_cliente
    ORDER BY fecha DESC, id_movimiento DESC LIMIT 1;

    SET v_saldo_anterior = COALESCE(v_saldo_anterior, 0);
    SET v_saldo_posterior = v_saldo_anterior - p_monto;

    IF v_saldo_posterior < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pago excede la deuda actual.';
    END IF;

    INSERT INTO cuenta_corriente (id_cliente, tipo_movimiento, monto, saldo_anterior, saldo_posterior, descripcion) 
    VALUES (p_id_cliente, 'pago', p_monto, v_saldo_anterior, v_saldo_posterior, p_descripcion);
END$$

-- Procedimiento 5: Vaciar carrito de compras de un usuario
CREATE PROCEDURE sp_vaciar_carrito(
    IN p_id_usuario INT
)
BEGIN
    DECLARE v_id_carrito INT;

    SELECT id_carrito INTO v_id_carrito
    FROM carritos WHERE id_usuario = p_id_usuario AND estado = 'activo' LIMIT 1;

    IF v_id_carrito IS NOT NULL THEN
        -- Eliminar items físicos del carrito
        DELETE FROM items_carrito WHERE id_carrito = v_id_carrito;
        -- Actualizar estado y fecha
        UPDATE carritos 
        SET estado = 'abandonado', fecha_actualizacion = CURRENT_TIMESTAMP 
        WHERE id_carrito = v_id_carrito;
    END IF;
END$$

DELIMITER ;