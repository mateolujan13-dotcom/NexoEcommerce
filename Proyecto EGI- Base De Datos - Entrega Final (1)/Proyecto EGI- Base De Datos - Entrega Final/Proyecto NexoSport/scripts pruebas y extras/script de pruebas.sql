/*
Script para probar la funcionalidad de todas las vistas, triggers y procedure
*/

USE nexosport;

-- 1. PRUEBA DE VISTAS 
-- se debe ejecutar cada select individualmente para ver los resultados (descomentar cada que queramos usarlo para visualizarlo

-- SELECT '--- PRUEBA DE VISTAS ---' AS Fase;

-- 1 Ver catálogo con todos los joins aplicados (precios, stock y proveedor)
-- SELECT * FROM catalogo_integral LIMIT 5;

-- 2 Ver el estado de envíos cruzando logística con pedidos
-- SELECT * FROM trazabilidad_logistica;

-- 3 Ver qué cupones han tenido más éxito y cuánto dinero descontaron
-- SELECT * FROM analisis_cupones_clientes;

-- 4 Ver el desempeño comercial de los productos
-- SELECT * FROM desempeno_comercial_productos LIMIT 5;

-- 5 Ver el riesgo crediticio de los clientes mayoristas
-- SELECT * FROM panel_financiero_ctacte;


-- 2. PRUEBA DE PROCEDIMIENTOS 

 -- SELECT '--- PRUEBA DE PROCEDIMIENTOS ---' AS Fase;

-- 1 Probar: registrar_entrada_mercaderia
-- Acción: Ingresamos 50 unidades del producto 1 (Botines)
-- CALL registrar_entrada_mercaderia(1, 50, 1, 1, 'REMITO-TEST-1001');
-- Comprobación: Ver el nuevo stock y el movimiento generado
-- SELECT stock_actual FROM inventario WHERE id_producto = 1;
-- SELECT * FROM movimientos_stock ORDER BY id_movimiento DESC LIMIT 1;


-- 2 Probar: aplicar_cupon_promocional
-- Acción: Aplicar cupón 'INVIERNO20' al Pedido 6 (Cliente 6)
-- CALL aplicar_cupon_promocional(6, 'INVIERNO20', 6);

-- Comprobación: Ver el descuento aplicado en el pedido y el registro de uso
-- SELECT id_pedido, subtotal, descuento, total FROM pedidos WHERE id_pedido = 6;
-- SELECT * FROM uso_cupones ORDER BY id_uso DESC LIMIT 1;


-- 3 Probar: generar_despacho_logistico
--  Despachar el Pedido 9 con la empresa 4 (Andesmar)
-- CALL generar_despacho_logistico(9, 4);
-- Comprobación: Ver el estado del pedido y el nuevo registro de tracking
-- SELECT id_pedido, estado FROM pedidos WHERE id_pedido = 9;
-- SELECT * FROM seguimiento_envios WHERE id_pedido = 9;


-- 4 Probar: amortizar_deuda_ctacte
-- Acción: El Cliente Mayorista 10 abona $50,000 a su cuenta
-- CALL amortizar_deuda_ctacte(10, 50000.00, 'TRANSFERENCIA BANCARIA TEST');
-- Comprobación: Ver el nuevo saldo en cuenta corriente
-- SELECT * FROM cuenta_corriente WHERE id_cliente = 10 ORDER BY fecha DESC LIMIT 2;


-- 5 Probar: convertir_carrito_a_pedido
-- Acción: Convertir el carrito activo del usuario 6 en un pedido formal
-- Ejecutar la conversión para el cliente 8
-- CALL convertir_carrito_a_pedido(8, 3, 'envio_domicilio', 'Paso de los Andes 815');

-- Ver el nuevo pedido generado mágicamente
-- SELECT id_pedido, numero_pedido, estado, total FROM pedidos WHERE id_cliente = 8 ORDER BY id_pedido DESC LIMIT 1;



-- 3. PRUEBA DE TRIGGERS 

 SELECT '--- PRUEBA DE TRIGGERS ---' AS Fase;

-- 1 Probar: validacion_detalle_pedido Y descontar_stock_venta_estricto
-- Acción: Insertar un detalle en el Pedido 8 (El trigger calculará el subtotal solo y descontará stock)
-- Nota: Solo pasamos cantidad y precio, el trigger hace el resto.
-- SELECT stock_actual AS stock_antes FROM inventario WHERE id_producto = 4;
-- INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario) 
-- VALUES (8, 4, 2, 35000.00);
-- Comprobación: Ver el subtotal autocalculado y el stock descontado
-- SELECT subtotal FROM detalle_pedido WHERE id_pedido = 8 AND id_producto = 4;
-- SELECT stock_actual AS stock_despues FROM inventario WHERE id_producto = 4;


-- 2 Probar: control_estado_por_stock
-- Acción: Simular que el producto 7 se queda sin stock
-- UPDATE inventario SET stock_actual = 0 WHERE id_producto = 7;
-- Comprobación: El producto 7 debió cambiar su estado a 'agotado' automáticamente
-- SELECT id_producto, nombre, estado FROM productos WHERE id_producto = 7;


-- 3 Probar: sincronizacion_logistica_pedidos
-- Acción: El correo urbano (Tracking URB-11223344) marca el envío como entregado
-- UPDATE seguimiento_envios SET estado_envio = 'entregado' WHERE codigo_tracking = 'URB-11223344';
-- Comprobación: El Pedido 4 debe haber cambiado automáticamente a 'entregado'
-- SELECT id_pedido, estado FROM pedidos WHERE id_pedido = 4;


-- 4 Probar: validacion_items_carrito
-- Acción: Intentar agregar 5000 unidades de un producto a un carrito activo (Carrito 10)
-- Comprobación: Debería fallar con el error "Error: La cantidad solicitada supera el stock físico disponible."
-- Descomentar la siguiente línea para probar el error en vivo:
 INSERT INTO items_carrito (id_carrito, id_producto, cantidad, precio_unitario) VALUES (10, 1, 5000, 180000.00);