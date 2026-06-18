/*
INSERCION DE DATOS, PRUEBA DE FUNCIONALIDAD (DATOS REALISTAS)
*/ 

USE nexosport;

-- Tabla 1. Roles 
INSERT INTO roles (nombre, descripcion) VALUES
('admin', 'Administrador del sistema con acceso total'),
('vendedor', 'Vendedor de salón o sucursal con acceso a ventas e inventario'),
('cliente', 'Cliente final que compra online o en sucursal');

-- Tabla 2. Métodos de pago 
INSERT INTO metodos_pago (nombre, descripcion, activo, requiere_datos_extra) VALUES
('efectivo', 'Pago en efectivo billete en el local', TRUE, FALSE),
('transferencia', 'Transferencia bancaria o saldo virtual (CBU/CVU)', TRUE, TRUE),
('mercado_pago', 'Pago con saldo o tarjetas vía Mercado Pago', TRUE, TRUE),
('tarjeta_credito', 'Tarjeta de crédito bancaria (Visa/Mastercard/Amex)', TRUE, TRUE),
('tarjeta_debito', 'Tarjeta de débito de cuentas de ahorro', TRUE, TRUE),
('cuenta_corriente', 'Compra a crédito para clientes mayoristas habilitados', TRUE, FALSE);

-- Tabla 3. Empresas de Transporte 
INSERT INTO empresas_transporte (nombre, telefono, email_contacto, estado) VALUES
('Andreani S.A.', '0810-122-1111', 'empresas@andreani.com', 'activo'),
('Correo Argentino', '0810-777-7787', 'comercial@correoargentino.com.ar', 'activo'),
('OCA', '0800-999-7700', 'ventas@oca.com.ar', 'activo'),
('Andesmar Cargas', '0810-122-4567', 'logistica@andesmarcargas.com', 'activo'),
('Cata Cargo', '0800-123-2282', 'envios@catacargo.com.ar', 'activo'),
('Vía Cargo', '0810-222-7722', 'contacto@viacargo.com.ar', 'activo'),
('Urbano Express', '11 4786-9921', 'info@urbano.com.ar', 'activo'),
('Cruz del Sur', '11 5032-4412', 'comercial@cruzdelsur.com', 'activo'),
('OCASA', '11 4363-2211', 'ventas@ocasa.com.ar', 'activo'),
('SendBox', '0810-888-5522', 'contacto@sendbox.com.ar', 'activo');

-- Tabla 4. Cupones de Descuento 
INSERT INTO cupones_descuento (codigo_promocional, porcentaje_descuento, fecha_inicio, fecha_vencimiento, estado) VALUES
('BIENVENIDA26', 10.00, '2026-01-01', '2026-12-31', 'activo'),
('HOTSALE26', 25.00, '2026-05-10', '2026-05-20', 'activo'),
('CYBER26', 30.00, '2026-11-01', '2026-11-10', 'activo'),
('INVIERNO20', 20.00, '2026-06-01', '2026-08-31', 'activo'),
('VERANO15', 15.00, '2026-12-01', '2027-03-01', 'activo'),
('CUMPLE10', 10.00, '2026-01-01', '2026-12-31', 'activo'),
('SOCIOCLUB', 15.00, '2026-01-01', '2026-12-31', 'activo'),
('FLASH50', 50.00, '2026-03-10', '2026-03-15', 'inactivo'),
('PRIMAVERA', 15.00, '2026-09-21', '2026-10-21', 'activo'),
('VIP20', 20.00, '2026-01-01', '2026-12-31', 'activo');

-- Tabla 5. Usuarios (Se usan hashes bcrypt realistas de 60 caracteres)
INSERT INTO usuarios (nombre, apellido, email, password_hash, id_rol, estado) VALUES
-- Administradores (2)
('Alejandro', 'Diaz', 'adiaz.admin@nexosport.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 1, 'activo'),
('Rocio', 'Avezon', 'ravezon.admin@nexosport.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 1, 'activo'),
-- Vendedores (3)
('Josue', 'Aguirre', 'jaguirre.vende@nexosport.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 2, 'activo'),
('Leonardo', 'Milow', 'lmilow.vende@nexosport.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 2, 'activo'),
('Mateo', 'Lujan', 'mlujan.vende@nexosport.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 2, 'activo'),
-- Clientes (5)
('Joaquin', 'Gómez', 'joaquin.gomez92@gmail.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 3, 'activo'),
('Valentino', 'Rossi', 'v.rossi.mza@hotmail.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 3, 'activo'),
('Alvaro', 'Martínez', 'alvaro.martinez.run@yahoo.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 3, 'activo'),
('Guadalupe', 'Pérez', 'guada_perez_1998@gmail.com', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 3, 'activo'),
('Club', 'Godoy Cruz Antonio Tomba', 'compras@clubgodoycruz.com.ar', '$2b$10$EpI7J3Ff9G1X1Ks8L8Z3uO0T4vP9yN5bA1cW6xY2zQ7hR4jD6G123', 3, 'activo');

-- Tabla 6. Administradores 
INSERT INTO administradores (id_admin, nivel_acceso) VALUES
(1, 'total'),
(2, 'limitado');

-- Tabla 7. Vendedores 
INSERT INTO vendedores (id_vendedor, sucursal, fecha_ingreso, comision) VALUES
(3, 'Sucursal Peatonal Centro', '2026-01-15', 3.50),
(4, 'Sucursal Palmares', '2026-02-01', 3.00),
(5, 'Sucursal Plaza Shopping', '2026-03-10', 4.00);

-- Tabla 8. Clientes 
INSERT INTO clientes (id_cliente, tipo_cliente, direccion, telefono, localidad, provincia, cuit, razon_social, limite_credito) VALUES
(6, 'minorista', 'San Martín 1540', '2615438921', 'Mendoza Capital', 'Mendoza', NULL, NULL, 0.00),
(7, 'minorista', 'Belgrano 452, Depto 2', '2615998234', 'Godoy Cruz', 'Mendoza', NULL, NULL, 0.00),
(8, 'minorista', 'Paso de los Andes 815', '2614723948', 'Mendoza Capital', 'Mendoza', NULL, NULL, 0.00),
(9, 'minorista', 'Sarmiento 129, PB', '2616881234', 'Guaymallén', 'Mendoza', NULL, NULL, 0.00),
(10, 'mayorista', 'Balcarce 477', '2614240033', 'Godoy Cruz', 'Mendoza', '30-54641123-8', 'Club Deportivo Godoy Cruz', 1500000.00);

-- Tabla 9. Categorías 
INSERT INTO categorias (nombre, descripcion, imagen_url, activo) VALUES
('Fútbol', 'Botines, pelotas y camisetas', 'https://cdn.nexosport.com/img/categorias/futbol.webp', TRUE),
('Running', 'Calzado especial y ropa ligera', 'https://cdn.nexosport.com/img/categorias/running.webp', TRUE),
('Básquet', 'Zapatillas de caña alta y musculosas', 'https://cdn.nexosport.com/img/categorias/basquet.webp', TRUE),
('Tenis', 'Raquetas, muñequeras y calzado', 'https://cdn.nexosport.com/img/categorias/tenis.webp', TRUE),
('Natación', 'Mallas, antiparras y gorras', 'https://cdn.nexosport.com/img/categorias/natacion.webp', TRUE),
('Entrenamiento', 'Ropa de gimnasio y pesas', 'https://cdn.nexosport.com/img/categorias/entrenamiento.webp', TRUE),
('Ciclismo', 'Calzas con badana y cascos', 'https://cdn.nexosport.com/img/categorias/ciclismo.webp', TRUE),
('Outdoor', 'Indumentaria térmica y trekking', 'https://cdn.nexosport.com/img/categorias/outdoor.webp', TRUE),
('Rugby', 'Protectores, guindas y camisetas', 'https://cdn.nexosport.com/img/categorias/rugby.webp', TRUE),
('Vóley', 'Rodilleras y zapatillas de agarre', 'https://cdn.nexosport.com/img/categorias/voley.webp', TRUE);

-- Tabla 10. Proveedores 
INSERT INTO proveedores (nombre, cuit, telefono, email, direccion, estado) VALUES
('Nike Argentina', '30-67813833-2', '11 4858-9000', 'ventas@nike.com.ar', 'Arias 1639, CABA', 'activo'),
('Adidas Group', '30-68514022-1', '11 4756-8000', 'info@adidas.com.ar', 'San Martín 344, CABA', 'activo'),
('Puma Sports', '30-54668997-5', '11 4455-6677', 'contacto@puma.com.ar', 'Panamericana Km 31, Bs As', 'activo'),
('Under Armour AR', '30-71456291-3', '11 5263-7485', 'ventas@underarmour.ar', 'Av. del Libertador 2341, CABA', 'activo'),
('Topper SA', '30-50123456-8', '381 423-5566', 'ventas@topper.com.ar', 'Ruta 38 Km 734, Tucumán', 'activo'),
('Fila Argentina', '30-63451298-6', '11 4312-9090', 'comercial@fila.com.ar', 'Florida 123, CABA', 'activo'),
('Asics Sudamérica', '30-70983412-4', '11 4890-1234', 'pedidos@asics.com.ar', 'Av. Santa Fe 3210, CABA', 'activo'),
('Salomon AR', '30-65481239-0', '261 423-8877', 'outdoor@salomon.com.ar', 'Las Heras 456, Mendoza', 'activo'),
('Speedo Water', '30-72134567-9', '11 5566-7788', 'natacion@speedo.com.ar', 'Av. Cabildo 1500, CABA', 'activo'),
('Gilbert Rugby', '30-69875432-1', '11 4788-9900', 'rugby@gilbert.com.ar', 'Belgrano 800, CABA', 'activo');

-- Tabla 11. Productos 
INSERT INTO productos (nombre, descripcion, marca, color, talla, precio_base, id_categoria, id_proveedor) VALUES
('Botines Mercurial', 'Para césped natural', 'Nike', 'Naranja', '42', 180000.00, 1, 1),
('Zapatillas Ultraboost', 'Máxima amortiguación', 'Adidas', 'Negro', '41', 165000.00, 2, 2),
('Pelota LaLiga', 'Oficial N5', 'Puma', 'Blanco', '5', 45000.00, 1, 3),
('Calza Compression', 'Minerales activos', 'Under Armour', 'Gris', 'M', 35000.00, 6, 4),
('Remera Térmica', 'Primera piel', 'Salomon', 'Negro', 'L', 28000.00, 8, 8),
('Antiparras FastSkin', 'Competición', 'Speedo', 'Azul', 'Única', 22000.00, 5, 9),
('Raqueta Pro Staff', 'Grafito', 'Wilson', 'Negro', 'L3', 250000.00, 4, 1), 
('Zapatillas Gel Kayano', 'Pronadores', 'Asics', 'Verde', '43', 190000.00, 2, 7),
('Casco Ruta', 'Aerodinámico', 'Specialized', 'Rojo', 'M', 85000.00, 7, 1),
('Rodilleras Pro', 'Gel de impacto', 'Topper', 'Blanco', 'L', 15000.00, 10, 5);

-- Tabla 12. Precios por Tipo 
INSERT INTO precios_por_tipo (id_producto, tipo_cliente, precio, cantidad_minima) VALUES
(1, 'minorista', 180000.00, 1),
(1, 'mayorista', 140000.00, 10),
(2, 'minorista', 165000.00, 1),
(2, 'mayorista', 130000.00, 10),
(3, 'minorista', 45000.00, 1),
(3, 'mayorista', 30000.00, 12),
(5, 'minorista', 28000.00, 1),
(5, 'mayorista', 20000.00, 20),
(10, 'minorista', 15000.00, 1),
(10, 'mayorista', 10000.00, 50);

-- Tabla 13. Inventario 
INSERT INTO inventario (id_producto, stock_actual, stock_minimo, ubicacion) VALUES
(1, 25, 5, 'Depósito 1'),
(2, 40, 10, 'Depósito 1'),
(3, 100, 20, 'Salón Central'),
(4, 50, 10, 'Salón Central'),
(5, 15, 5, 'Depósito 2'),
(6, 30, 10, 'Góndola 4'),
(7, 8, 2, 'Vitrina 1'),
(8, 20, 5, 'Depósito 1'),
(9, 12, 3, 'Góndola 5'),
(10, 200, 50, 'Depósito 2');

-- Tabla 14. Movimientos de Stock 
INSERT INTO movimientos_stock (id_producto, tipo_movimiento, cantidad, stock_anterior, stock_posterior, id_usuario) VALUES
(1, 'entrada', 25, 0, 25, 1),
(2, 'entrada', 40, 0, 40, 1),
(3, 'entrada', 100, 0, 100, 2),
(4, 'entrada', 50, 0, 50, 2),
(1, 'salida_venta', -1, 26, 25, 3),
(2, 'salida_venta', -2, 42, 40, 3),
(3, 'ajuste_negativo', -1, 101, 100, 1),
(7, 'entrada', 8, 0, 8, 2),
(10, 'entrada', 200, 0, 200, 1),
(5, 'entrada', 15, 0, 15, 1);

-- Tabla 15. Carritos 
INSERT INTO carritos (id_usuario, estado) VALUES
(6, 'convertido'), 
(7, 'convertido'), 
(8, 'activo'), 
(9, 'abandonado'), 
(10, 'convertido'),
(6, 'activo'), 
(7, 'abandonado'), 
(8, 'convertido'), 
(9, 'convertido'), 
(10, 'activo');

-- Tabla 16. Ítems de Carrito
INSERT INTO items_carrito (id_carrito, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 180000.00), 
(2, 2, 1, 165000.00),
(3, 3, 2, 45000.00), 
(4, 4, 1, 35000.00), 
(5, 10, 20, 10000.00),
(6, 5, 1, 28000.00), 
(7, 6, 2, 22000.00), 
(8, 7, 1, 250000.00), 
(9, 8, 1, 190000.00), 
(10, 3, 10, 30000.00);

-- Tabla 17. Pedidos 
INSERT INTO pedidos (id_cliente, id_vendedor, numero_pedido, estado, subtotal, total, metodo_envio) VALUES
(6, 3, 'PED-001', 'entregado', 180000.00, 180000.00, 'retiro_local'),
(7, NULL, 'PED-002', 'enviado', 165000.00, 165000.00, 'envio_domicilio'),
(10, 4, 'PED-003', 'confirmado', 200000.00, 200000.00, 'envio_domicilio'),
(8, NULL, 'PED-004', 'en_preparacion', 250000.00, 250000.00, 'correo_argentino'),
(9, 5, 'PED-005', 'entregado', 190000.00, 190000.00, 'retiro_local'),
(6, NULL, 'PED-006', 'pendiente', 28000.00, 28000.00, 'envio_domicilio'),
(7, 3, 'PED-007', 'cancelado', 44000.00, 44000.00, 'retiro_local'),
(8, NULL, 'PED-008', 'entregado', 35000.00, 35000.00, 'envio_domicilio'),
(10, 5, 'PED-009', 'en_preparacion', 300000.00, 300000.00, 'envio_domicilio'),
(9, NULL, 'PED-010', 'pendiente', 85000.00, 85000.00, 'correo_argentino');

-- Tabla 18. Detalle de Pedidos 
INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(1, 1, 1, 180000.00, 180000.00),
(2, 2, 1, 165000.00, 165000.00),
(3, 10, 20, 10000.00, 200000.00),
(4, 7, 1, 250000.00, 250000.00),
(5, 8, 1, 190000.00, 190000.00),
(6, 5, 1, 28000.00, 28000.00),
(7, 6, 2, 22000.00, 44000.00),
(8, 4, 1, 35000.00, 35000.00),
(9, 3, 10, 30000.00, 300000.00),
(10, 9, 1, 85000.00, 85000.00);

-- Tabla 19. Pagos 
INSERT INTO pagos (id_pedido, id_metodo, monto, estado) VALUES
(1, 1, 180000.00, 'aprobado'),
(2, 4, 165000.00, 'aprobado'),
(3, 6, 200000.00, 'aprobado'),
(4, 3, 250000.00, 'aprobado'),
(5, 5, 190000.00, 'aprobado'),
(6, 2, 28000.00, 'pendiente'),
(7, 1, 44000.00, 'rechazado'),
(8, 3, 35000.00, 'aprobado'),
(9, 6, 300000.00, 'aprobado'),
(10, 2, 85000.00, 'pendiente');

-- Tabla 20. Opiniones 
INSERT INTO opiniones (id_producto, id_usuario, calificacion, comentario) VALUES
(1, 6, 5, 'Excelente agarre en la cancha.'),
(2, 7, 5, 'Muy cómodas para tiradas largas.'),
(3, 10, 4, 'Buena relación precio calidad para el club.'),
(4, 8, 5, 'La tela no hace transpirar nada, de 10.'),
(5, 9, 4, 'Abrigada pero un poco ajustada de mangas.'),
(6, 6, 3, 'Se me empañaron al segundo uso.'),
(7, 8, 5, 'Un lujo de raqueta, despide muchísimo.'),
(8, 9, 5, 'Ideal si sos pronador.'),
(9, 7, 4, 'Liviano y estético.'),
(10, 10, 5, 'Compramos al por mayor, aguantan muy bien el desgaste.');

-- Tabla 21. Cuenta Corriente 
INSERT INTO cuenta_corriente (id_cliente, tipo_movimiento, monto, saldo_anterior, saldo_posterior, id_pedido) VALUES
(10, 'cargo', 200000.00, 0.00, 200000.00, 3),
(10, 'pago', 50000.00, 200000.00, 150000.00, NULL),
(10, 'cargo', 300000.00, 150000.00, 450000.00, 9),
(10, 'pago', 450000.00, 450000.00, 0.00, NULL),
(10, 'cargo', 50000.00, 0.00, 50000.00, NULL),
(10, 'pago', 25000.00, 50000.00, 25000.00, NULL),
(10, 'cargo', 10000.00, 25000.00, 35000.00, NULL),
(10, 'pago', 35000.00, 35000.00, 0.00, NULL),
(10, 'cargo', 100000.00, 0.00, 100000.00, NULL),
(10, 'pago', 100000.00, 100000.00, 0.00, NULL);

-- Tabla 22. Seguimiento Envíos 
INSERT INTO seguimiento_envios (id_pedido, id_empresa, codigo_tracking, estado_envio) VALUES
(2, 1, 'AND-83749281AR', 'entregado'),
(3, 4, 'ANDES-94857391', 'en_transito'),
(4, 2, 'CA-29384756AR', 'despachado'),
(6, 1, 'AND-10293847AR', 'en_preparacion'),
(8, 3, 'OCA-56473829', 'entregado'),
(9, 4, 'ANDES-19283746', 'en_preparacion'),
(10, 2, 'CA-47586930AR', 'en_preparacion'),
(2, 5, 'CATA-99887766', 'entregado'),
(3, 6, 'VIA-55443322', 'entregado'),
(4, 7, 'URB-11223344', 'en_transito');

-- Tabla 23. Uso Cupones 
INSERT INTO uso_cupones (id_cupon, id_pedido, id_cliente) VALUES
(1, 1, 6), 
(2, 2, 7), 
(1, 3, 10), 
(4, 4, 8), 
(5, 5, 9),
(6, 6, 6), 
(1, 8, 8), 
(7, 9, 10),
(9, 10, 9), 
(10, 1, 6);