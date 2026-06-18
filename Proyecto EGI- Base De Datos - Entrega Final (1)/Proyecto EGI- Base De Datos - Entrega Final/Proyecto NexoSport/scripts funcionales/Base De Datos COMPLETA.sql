/* EGI BASE DE DATOS Punto 1 
NEXOSPORT 
Integrantes: Alejandro Diaz, Josue Aguirre, Leonardo Milow, Mateo Lujan, Rocio Avezon
*/

/* Comienzo Bloque 1: Base de datos principal, tablas y entidades */

DROP DATABASE IF EXISTS nexosport;
CREATE DATABASE nexosport;
USE nexosport;

CREATE TABLE roles (
    id_rol INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion TEXT,
    imagen_url TEXT,
    activo BOOLEAN DEFAULT TRUE
);

CREATE TABLE proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    cuit VARCHAR(20) UNIQUE,
    telefono VARCHAR(30),
    email VARCHAR(150),
    direccion TEXT,
    estado VARCHAR(20) DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo', 'suspendido')),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE metodos_pago (
    id_metodo INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    requiere_datos_extra BOOLEAN DEFAULT FALSE
);

-- Tabla de Logistica
CREATE TABLE empresas_transporte (
    id_empresa INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    telefono VARCHAR(30),
    email_contacto VARCHAR(150),
    estado VARCHAR(20) DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo')),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Promociones
CREATE TABLE cupones_descuento (
    id_cupon INT AUTO_INCREMENT PRIMARY KEY,
    codigo_promocional VARCHAR(50) UNIQUE NOT NULL,
    porcentaje_descuento DECIMAL(5,2) NOT NULL CHECK (porcentaje_descuento > 0 AND porcentaje_descuento <= 100),
    fecha_inicio DATE DEFAULT (CURRENT_DATE),
    fecha_vencimiento DATE NOT NULL,
    estado VARCHAR(20) DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo')),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX cupones_codigo ON cupones_descuento(codigo_promocional);

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    id_rol INT NOT NULL,
    foto_perfil TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo', 'suspendido')),
    FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
);
CREATE INDEX usuarios_email ON usuarios(email);
CREATE INDEX usuarios_id_rol ON usuarios(id_rol);

CREATE TABLE administradores (
    id_admin INT PRIMARY KEY,
    nivel_acceso VARCHAR(20) DEFAULT 'limitado' CHECK (nivel_acceso IN ('total', 'limitado')),
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_admin) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);

CREATE TABLE vendedores (
    id_vendedor INT PRIMARY KEY,
    sucursal VARCHAR(100),
    fecha_ingreso DATE NOT NULL DEFAULT (CURRENT_DATE),
    comision DECIMAL(5,2) DEFAULT 0.00,
    FOREIGN KEY (id_vendedor) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);

CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY,
    tipo_cliente VARCHAR(20) DEFAULT 'minorista' CHECK (tipo_cliente IN ('mayorista', 'minorista')),
    direccion TEXT,
    telefono VARCHAR(30),
    localidad VARCHAR(100),
    provincia VARCHAR(100),
    cuit VARCHAR(20),
    razon_social VARCHAR(200),
    limite_credito DECIMAL(12,2) DEFAULT 0.00,
    FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);
CREATE INDEX clientes_tipo ON clientes(tipo_cliente);

CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    marca VARCHAR(100),
    color VARCHAR(50),
    talla VARCHAR(20),
    precio_base DECIMAL(12,2) NOT NULL,
    imagen_url TEXT,
    estado VARCHAR(20) DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo', 'agotado')),
    id_categoria INT NOT NULL,
    id_proveedor INT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria),
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor)
);
CREATE INDEX productos_categoria ON productos(id_categoria);
CREATE INDEX productos_proveedor ON productos(id_proveedor);
CREATE INDEX productos_estado ON productos(estado);

CREATE TABLE precios_por_tipo (
    id_precio INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    tipo_cliente VARCHAR(20) NOT NULL CHECK (tipo_cliente IN ('mayorista', 'minorista')),
    precio DECIMAL(12,2) NOT NULL,
    cantidad_minima INT DEFAULT 1,
    fecha_vigencia_desde DATE DEFAULT (CURRENT_DATE),
    fecha_vigencia_hasta DATE,
    UNIQUE KEY (id_producto, tipo_cliente, cantidad_minima),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
);
CREATE INDEX precios_producto ON precios_por_tipo(id_producto);

CREATE TABLE inventario (
    id_inventario INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL UNIQUE,
    stock_actual INT NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
    stock_minimo INT NOT NULL DEFAULT 5,
    ubicacion VARCHAR(100),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
);
CREATE INDEX inventario_producto ON inventario(id_producto);

CREATE TABLE movimientos_stock (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    tipo_movimiento VARCHAR(20) NOT NULL CHECK (tipo_movimiento IN ('entrada', 'salida_venta', 'ajuste_positivo', 'ajuste_negativo', 'devolucion')),
    cantidad INT NOT NULL,
    stock_anterior INT NOT NULL,
    stock_posterior INT NOT NULL,
    referencia TEXT,
    id_usuario INT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);
CREATE INDEX movstock_producto ON movimientos_stock(id_producto);
CREATE INDEX movstock_fecha ON movimientos_stock(fecha);
CREATE INDEX movstock_tipo ON movimientos_stock(tipo_movimiento);

CREATE TABLE carritos (
    id_carrito INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'activo' CHECK (estado IN ('activo', 'convertido', 'abandonado')),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);

CREATE TABLE items_carrito (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_carrito INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    precio_unitario DECIMAL(12,2) NOT NULL,
    fecha_agregado TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY (id_carrito, id_producto),
    FOREIGN KEY (id_carrito) REFERENCES carritos(id_carrito) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_vendedor INT,
    numero_pedido VARCHAR(30) UNIQUE NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'confirmado', 'en_preparacion', 'enviado', 'entregado', 'cancelado')),
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    descuento DECIMAL(12,2) DEFAULT 0,
    total DECIMAL(12,2) NOT NULL DEFAULT 0,
    metodo_envio VARCHAR(30) CHECK (metodo_envio IN ('retiro_local', 'envio_domicilio', 'correo_argentino')),
    direccion_envio TEXT,
    notas TEXT,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_vendedor) REFERENCES vendedores(id_vendedor)
);
CREATE INDEX pedidos_cliente ON pedidos(id_cliente);
CREATE INDEX pedidos_vendedor ON pedidos(id_vendedor);
CREATE INDEX pedidos_estado ON pedidos(estado);
CREATE INDEX pedidos_fecha ON pedidos(fecha);

CREATE TABLE detalle_pedido (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    descuento DECIMAL(12,2) DEFAULT 0,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);
CREATE INDEX detalle_pedido_id ON detalle_pedido(id_pedido);
CREATE INDEX detalle_producto_id ON detalle_pedido(id_producto);

CREATE TABLE pagos (
    id_pago INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_metodo INT NOT NULL,
    monto DECIMAL(12,2) NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'aprobado', 'rechazado', 'reembolsado')),
    referencia_externa VARCHAR(200),
    datos_extra JSON,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_metodo) REFERENCES metodos_pago(id_metodo)
);
CREATE INDEX pagos_pedido ON pagos(id_pedido);
CREATE INDEX pagos_estado ON pagos(estado);
CREATE INDEX pagos_metodo ON pagos(id_metodo);

CREATE TABLE opiniones (
    id_opinion INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    id_usuario INT NOT NULL,
    calificacion INT NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    comentario TEXT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'visible' CHECK (estado IN ('visible', 'oculta', 'reportada')),
    UNIQUE KEY (id_producto, id_usuario),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);
CREATE INDEX opiniones_producto ON opiniones(id_producto);
CREATE INDEX opiniones_usuario ON opiniones(id_usuario);

CREATE TABLE cuenta_corriente (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    tipo_movimiento VARCHAR(20) NOT NULL CHECK (tipo_movimiento IN ('cargo', 'pago')),
    monto DECIMAL(12,2) NOT NULL,
    saldo_anterior DECIMAL(12,2) NOT NULL,
    saldo_posterior DECIMAL(12,2) NOT NULL,
    id_pedido INT,
    id_pago INT,
    descripcion TEXT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_pago) REFERENCES pagos(id_pago)
);
CREATE INDEX ctacte_cliente ON cuenta_corriente(id_cliente);
CREATE INDEX ctacte_fecha ON cuenta_corriente(fecha);

-- MEJORA ADAPTADA: Tabla Transaccional de Logística
CREATE TABLE seguimiento_envios (
    id_seguimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_empresa INT NOT NULL,
    codigo_tracking VARCHAR(100) UNIQUE,
    estado_envio VARCHAR(50) DEFAULT 'en_preparacion' CHECK (estado_envio IN ('en_preparacion', 'despachado', 'en_transito', 'entregado')),
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_empresa) REFERENCES empresas_transporte(id_empresa)
);
CREATE INDEX seguimiento_pedido ON seguimiento_envios(id_pedido);
CREATE INDEX seguimiento_empresa ON seguimiento_envios(id_empresa);

-- MEJORA ADAPTADAS: Tabla Transaccional de Promociones
CREATE TABLE uso_cupones (
    id_uso INT AUTO_INCREMENT PRIMARY KEY,
    id_cupon INT NOT NULL,
    id_pedido INT NOT NULL,
    id_cliente INT NOT NULL,
    fecha_uso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cupon) REFERENCES cupones_descuento(id_cupon),
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente) ON DELETE CASCADE
);
CREATE INDEX uso_cupones_cupon ON uso_cupones(id_cupon);
CREATE INDEX uso_cupones_cliente ON uso_cupones(id_cliente);


/* Comienzo Bloque 2: Insercion de datos de prueba */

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


/* Comienzo Bloque 3: Operaciones */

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


/* Comienzo Bloque 4: Vistas, triggers y procedure */

USE nexosport;

-- SECCIÓN 1 Vistas

-- Vista 1
CREATE OR REPLACE VIEW catalogo_integral AS
SELECT 
    p.id_producto,
    p.nombre AS producto,
    c.nombre AS categoria,
    prov.nombre AS proveedor,
    p.precio_base AS precio_lista_minorista,
    COALESCE(pm.precio, p.precio_base) AS precio_lista_mayorista,
    i.stock_actual,
    i.stock_minimo,
    CASE 
        WHEN i.stock_actual = 0 THEN 'Sin Stock'
        WHEN i.stock_actual <= i.stock_minimo THEN 'Alerta Reposición'
        ELSE 'Stock Óptimo'
    END AS estado_inventario,
    i.ubicacion
FROM productos p
INNER JOIN categorias c ON p.id_categoria = c.id_categoria
INNER JOIN proveedores prov ON p.id_proveedor = prov.id_proveedor
INNER JOIN inventario i ON p.id_producto = i.id_producto
LEFT JOIN precios_por_tipo pm ON pm.id_producto = p.id_producto AND pm.tipo_cliente = 'mayorista'
WHERE p.estado != 'inactivo';

-- Vista 2
CREATE OR REPLACE VIEW trazabilidad_logistica AS
SELECT 
    ped.numero_pedido,
    ped.fecha AS fecha_compra,
    CONCAT(u.nombre, ' ', u.apellido) AS cliente_final,
    cl.provincia AS destino_provincia,
    emp.nombre AS empresa_transporte,
    seg.codigo_tracking,
    seg.estado_envio,
    seg.fecha_actualizacion AS ultima_novedad_logistica,
    pag.estado AS estado_pago,
    ped.metodo_envio
FROM seguimiento_envios seg
INNER JOIN pedidos ped ON seg.id_pedido = ped.id_pedido
INNER JOIN empresas_transporte emp ON seg.id_empresa = emp.id_empresa
INNER JOIN clientes cl ON ped.id_cliente = cl.id_cliente
INNER JOIN usuarios u ON cl.id_cliente = u.id_usuario
LEFT JOIN pagos pag ON pag.id_pedido = ped.id_pedido
ORDER BY seg.fecha_actualizacion DESC;

-- Vista 3
CREATE OR REPLACE VIEW analisis_cupones_clientes AS
SELECT 
    cup.codigo_promocional,
    cup.porcentaje_descuento,
    cup.estado AS estado_cupon,
    cl.tipo_cliente,
    COUNT(uso.id_uso) AS cantidad_redenciones,
    COALESCE(SUM(ped.subtotal), 0) AS total_ventas_brutas,
    COALESCE(SUM(ped.descuento), 0) AS capital_descontado,
    COALESCE(SUM(ped.total), 0) AS ingresos_netos_generados
FROM cupones_descuento cup
LEFT JOIN uso_cupones uso ON cup.id_cupon = uso.id_cupon
LEFT JOIN pedidos ped ON uso.id_pedido = ped.id_pedido
LEFT JOIN clientes cl ON uso.id_cliente = cl.id_cliente
GROUP BY cup.id_cupon, cup.codigo_promocional, cup.porcentaje_descuento, cup.estado, cl.tipo_cliente
ORDER BY cantidad_redenciones DESC;

-- Vista 4
CREATE OR REPLACE VIEW desempeno_comercial_productos AS
SELECT 
    p.id_producto,
    p.nombre AS producto,
    p.marca,
    c.nombre AS categoria,
    prov.nombre AS proveedor,
    COALESCE(SUM(dp.cantidad), 0) AS total_unidades_vendidas,
    COALESCE(SUM(dp.subtotal), 0) AS ingresos_totales,
    COUNT(DISTINCT ped.id_pedido) AS presencia_en_pedidos,
    ROUND(AVG(o.calificacion), 2) AS rating_satisfaccion
FROM productos p
INNER JOIN categorias c ON c.id_categoria = p.id_categoria
LEFT JOIN proveedores prov ON prov.id_proveedor = p.id_proveedor
LEFT JOIN detalle_pedido dp ON dp.id_producto = p.id_producto
LEFT JOIN pedidos ped ON ped.id_pedido = dp.id_pedido AND ped.estado IN ('confirmado', 'en_preparacion', 'enviado', 'entregado')
LEFT JOIN opiniones o ON o.id_producto = p.id_producto AND o.estado = 'visible'
GROUP BY p.id_producto, p.nombre, p.marca, c.nombre, prov.nombre
ORDER BY ingresos_totales DESC;

-- Vista 5
CREATE OR REPLACE VIEW panel_financiero_ctacte AS
WITH SaldosHistoricos AS (
    SELECT id_cliente, saldo_posterior, fecha,
           ROW_NUMBER() OVER (PARTITION BY id_cliente ORDER BY fecha DESC, id_movimiento DESC) as fila
    FROM cuenta_corriente
)
SELECT 
    cl.id_cliente,
    cl.razon_social,
    cl.cuit,
    CONCAT(u.nombre, ' ', u.apellido) AS representante,
    cl.limite_credito AS credito_maximo_otorgado,
    COALESCE(sh.saldo_posterior, 0) AS deuda_actual_exigible,
    (cl.limite_credito - COALESCE(sh.saldo_posterior, 0)) AS margen_disponible,
    sh.fecha AS fecha_ultimo_movimiento,
    CASE 
        WHEN COALESCE(sh.saldo_posterior, 0) >= (cl.limite_credito * 0.9) THEN 'Riesgo Alto (Límite casi alcanzado)'
        WHEN COALESCE(sh.saldo_posterior, 0) >= (cl.limite_credito * 0.5) THEN 'Riesgo Medio'
        ELSE 'Línea de Crédito Saludable'
    END AS estado_crediticio
FROM clientes cl
INNER JOIN usuarios u ON u.id_usuario = cl.id_cliente
LEFT JOIN SaldosHistoricos sh ON sh.id_cliente = cl.id_cliente AND sh.fila = 1
WHERE cl.tipo_cliente = 'mayorista';


-- SECCIÓN 2 Triggers

DELIMITER $$

-- Trigger 1
DROP TRIGGER IF EXISTS validacion_detalle_pedido$$
CREATE TRIGGER validacion_detalle_pedido
BEFORE INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estado_producto VARCHAR(20);
    DECLARE v_stock_disponible INT;

    SELECT estado INTO v_estado_producto FROM productos WHERE id_producto = NEW.id_producto;
    SELECT stock_actual INTO v_stock_disponible FROM inventario WHERE id_producto = NEW.id_producto;
    
    IF v_estado_producto = 'inactivo' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: No se puede vender un producto inactivo.';
    END IF;

    IF v_stock_disponible < NEW.cantidad THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Inventario insuficiente para cubrir la cantidad solicitada.';
    END IF;

    SET NEW.subtotal = NEW.cantidad * NEW.precio_unitario;
END$$

-- Trigger 2
DROP TRIGGER IF EXISTS descontar_stock_venta_estricto$$
CREATE TRIGGER descontar_stock_venta_estricto
AFTER INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
    DECLARE v_stock_anterior INT;
    DECLARE v_stock_posterior INT;
    DECLARE v_id_cliente INT;
    DECLARE v_numero_pedido VARCHAR(30);

    SELECT stock_actual INTO v_stock_anterior FROM inventario WHERE id_producto = NEW.id_producto;
    SET v_stock_posterior = v_stock_anterior - NEW.cantidad;

    UPDATE inventario SET stock_actual = v_stock_posterior WHERE id_producto = NEW.id_producto;

    SELECT id_cliente, numero_pedido INTO v_id_cliente, v_numero_pedido 
    FROM pedidos WHERE id_pedido = NEW.id_pedido;

    INSERT INTO movimientos_stock (
        id_producto, tipo_movimiento, cantidad, stock_anterior, stock_posterior, referencia, id_usuario
    ) VALUES (
        NEW.id_producto, 'salida_venta', NEW.cantidad, v_stock_anterior, v_stock_posterior, 
        CONCAT('Salida automática por Venta - Pedido N° ', v_numero_pedido), v_id_cliente
    );
END$$

-- Trigger 3
DROP TRIGGER IF EXISTS control_estado_por_stock$$
CREATE TRIGGER control_estado_por_stock
AFTER UPDATE ON inventario
FOR EACH ROW
BEGIN
    DECLARE v_estado_actual VARCHAR(20);
    SELECT estado INTO v_estado_actual FROM productos WHERE id_producto = NEW.id_producto;

    IF NEW.stock_actual <= 0 AND v_estado_actual = 'activo' THEN
        UPDATE productos SET estado = 'agotado' WHERE id_producto = NEW.id_producto;
    END IF;

    IF NEW.stock_actual > 0 AND v_estado_actual = 'agotado' THEN
        UPDATE productos SET estado = 'activo' WHERE id_producto = NEW.id_producto;
    END IF;
END$$

-- Trigger 4
DROP TRIGGER IF EXISTS sincronizacion_logistica_pedidos$$
CREATE TRIGGER sincronizacion_logistica_pedidos
AFTER UPDATE ON seguimiento_envios
FOR EACH ROW
BEGIN
    IF NEW.estado_envio = 'entregado' AND OLD.estado_envio != 'entregado' THEN
        UPDATE pedidos SET estado = 'entregado' WHERE id_pedido = NEW.id_pedido;
    END IF;
    
    IF NEW.estado_envio = 'despachado' AND OLD.estado_envio != 'despachado' THEN
        UPDATE pedidos SET estado = 'enviado' WHERE id_pedido = NEW.id_pedido;
    END IF;
END$$

-- Trigger 5
DROP TRIGGER IF EXISTS validacion_items_carrito$$
CREATE TRIGGER validacion_items_carrito
BEFORE INSERT ON items_carrito
FOR EACH ROW
BEGIN
    DECLARE v_estado_carrito VARCHAR(20);
    DECLARE v_stock_real INT;

    SELECT estado INTO v_estado_carrito FROM carritos WHERE id_carrito = NEW.id_carrito;
    SELECT stock_actual INTO v_stock_real FROM inventario WHERE id_producto = NEW.id_producto;

    IF v_estado_carrito != 'activo' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Solo se pueden agregar ítems a un carrito activo.';
    END IF;
    
    IF v_stock_real < NEW.cantidad THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La cantidad solicitada supera el stock físico disponible.';
    END IF;
END$$


-- SECCION 3 Procedimientos 

-- Procedure 1
DROP PROCEDURE IF EXISTS registrar_entrada_mercaderia$$
CREATE PROCEDURE registrar_entrada_mercaderia(
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_id_proveedor INT,
    IN p_id_usuario INT,
    IN p_referencia_remito TEXT
)
BEGIN
    DECLARE v_stock_ant INT;
    DECLARE v_stock_post INT;
    DECLARE v_existe_prod INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error en la transacción. Se deshicieron los cambios.';
    END;

    IF p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad de ingreso debe ser estrictamente positiva.';
    END IF;

    SELECT COUNT(*) INTO v_existe_prod FROM productos WHERE id_producto = p_id_producto AND id_proveedor = p_id_proveedor;
    IF v_existe_prod = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Inconsistencia: El producto no pertenece al proveedor indicado.';
    END IF;

    START TRANSACTION;

    SELECT stock_actual INTO v_stock_ant FROM inventario WHERE id_producto = p_id_producto FOR UPDATE;
    SET v_stock_post = v_stock_ant + p_cantidad;

    UPDATE inventario SET stock_actual = v_stock_post WHERE id_producto = p_id_producto;

    INSERT INTO movimientos_stock (id_producto, tipo_movimiento, cantidad, stock_anterior, stock_posterior, referencia, id_usuario) 
    VALUES (p_id_producto, 'entrada', p_cantidad, v_stock_ant, v_stock_post, p_referencia_remito, p_id_usuario);

    COMMIT;
END$$

-- Procedure 2
DROP PROCEDURE IF EXISTS aplicar_cupon_promocional$$
CREATE PROCEDURE aplicar_cupon_promocional(
    IN p_id_pedido INT,
    IN p_codigo VARCHAR(50),
    IN p_id_cliente INT
)
BEGIN
    DECLARE v_id_cupon INT;
    DECLARE v_porcentaje DECIMAL(5,2);
    DECLARE v_subtotal DECIMAL(12,2);
    DECLARE v_descuento DECIMAL(12,2);
    DECLARE v_usos_previos INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; END;

    SELECT id_cupon, porcentaje_descuento INTO v_id_cupon, v_porcentaje
    FROM cupones_descuento 
    WHERE codigo_promocional = p_codigo AND estado = 'activo' AND fecha_vencimiento >= CURRENT_DATE;

    IF v_id_cupon IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cupón inválido, inactivo o vencido.';
    END IF;

    SELECT COUNT(*) INTO v_usos_previos FROM uso_cupones WHERE id_cupon = v_id_cupon AND id_cliente = p_id_cliente;
    IF v_usos_previos > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente ya ha redimido este código promocional previamente.';
    END IF;

    START TRANSACTION;

    SELECT subtotal INTO v_subtotal FROM pedidos WHERE id_pedido = p_id_pedido FOR UPDATE;
    SET v_descuento = ROUND((v_subtotal * v_porcentaje) / 100, 2);

    UPDATE pedidos 
    SET descuento = v_descuento, total = subtotal - v_descuento 
    WHERE id_pedido = p_id_pedido;

    INSERT INTO uso_cupones (id_cupon, id_pedido, id_cliente) VALUES (v_id_cupon, p_id_pedido, p_id_cliente);

    COMMIT;
END$$

-- Procedure 3
DROP PROCEDURE IF EXISTS generar_despacho_logistico$$
CREATE PROCEDURE generar_despacho_logistico(
    IN p_id_pedido INT,
    IN p_id_empresa INT
)
BEGIN
    DECLARE v_estado_pedido VARCHAR(20);
    DECLARE v_estado_pago VARCHAR(20);
    DECLARE v_codigo_tracking VARCHAR(100);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; END;

    SELECT estado INTO v_estado_pedido FROM pedidos WHERE id_pedido = p_id_pedido;
    SELECT estado INTO v_estado_pago FROM pagos WHERE id_pedido = p_id_pedido LIMIT 1;

    IF v_estado_pedido IN ('cancelado', 'entregado') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido se encuentra en un estado final que no admite despacho.';
    END IF;

    IF v_estado_pago != 'aprobado' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Logística bloqueada: El pago del pedido aún no se encuentra aprobado.';
    END IF;

    START TRANSACTION;

    SET v_codigo_tracking = CONCAT('TRACK-', p_id_empresa, '-', YEAR(CURRENT_DATE), '-', LPAD(p_id_pedido, 6, '0'));

    INSERT INTO seguimiento_envios (id_pedido, id_empresa, codigo_tracking, estado_envio)
    VALUES (p_id_pedido, p_id_empresa, v_codigo_tracking, 'en_preparacion');

    UPDATE pedidos SET estado = 'en_preparacion' WHERE id_pedido = p_id_pedido;

    COMMIT;
END$$

-- Procedure 4
DROP PROCEDURE IF EXISTS amortizar_deuda_ctacte$$
CREATE PROCEDURE amortizar_deuda_ctacte(
    IN p_id_cliente INT,
    IN p_monto_abonado DECIMAL(12,2),
    IN p_referencia_bancaria TEXT
)
BEGIN
    DECLARE v_tipo_cliente VARCHAR(20);
    DECLARE v_saldo_anterior DECIMAL(12,2);
    DECLARE v_saldo_posterior DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; END;

    SELECT tipo_cliente INTO v_tipo_cliente FROM clientes WHERE id_cliente = p_id_cliente;
    IF v_tipo_cliente != 'mayorista' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Operación exclusiva para clientes con perfil Mayorista.';
    END IF;

    IF p_monto_abonado <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El abono debe ser mayor a 0.';
    END IF;

    START TRANSACTION;

    SELECT saldo_posterior INTO v_saldo_anterior
    FROM cuenta_corriente WHERE id_cliente = p_id_cliente
    ORDER BY fecha DESC, id_movimiento DESC LIMIT 1 FOR UPDATE;

    SET v_saldo_anterior = COALESCE(v_saldo_anterior, 0);
    SET v_saldo_posterior = v_saldo_anterior - p_monto_abonado;

    IF v_saldo_posterior < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pago es superior a la deuda. No se gestionan saldos a favor en este módulo.';
    END IF;

    INSERT INTO cuenta_corriente (id_cliente, tipo_movimiento, monto, saldo_anterior, saldo_posterior, descripcion) 
    VALUES (p_id_cliente, 'pago', p_monto_abonado, v_saldo_anterior, v_saldo_posterior, p_referencia_bancaria);

    COMMIT;
END$$

-- Procedure 5
DROP PROCEDURE IF EXISTS convertir_carrito_a_pedido$$
CREATE PROCEDURE convertir_carrito_a_pedido(
    IN p_id_usuario INT,
    IN p_id_metodo_pago INT,
    IN p_metodo_envio VARCHAR(30),
    IN p_direccion TEXT
)
BEGIN
    DECLARE v_id_carrito INT;
    DECLARE v_id_pedido INT;
    DECLARE v_subtotal_global DECIMAL(12,2);
    DECLARE v_nro_pedido VARCHAR(30);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN 
        ROLLBACK; 
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error al convertir el carrito. Transacción abortada.';
    END;

    START TRANSACTION;

    SELECT id_carrito INTO v_id_carrito FROM carritos 
    WHERE id_usuario = p_id_usuario AND estado = 'activo' ORDER BY fecha_creacion DESC LIMIT 1 FOR UPDATE;

    IF v_id_carrito IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El usuario no posee un carrito de compras activo.';
    END IF;

    SELECT COALESCE(SUM(cantidad * precio_unitario), 0) INTO v_subtotal_global
    FROM items_carrito WHERE id_carrito = v_id_carrito;

    IF v_subtotal_global = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El carrito no posee ítems cargados.';
    END IF;

    SET v_nro_pedido = CONCAT('NS-', DATE_FORMAT(CURRENT_DATE, '%Y'), '-', FLOOR(RAND() * 99999));
    
    INSERT INTO pedidos (id_cliente, numero_pedido, estado, subtotal, descuento, total, metodo_envio, direccion_envio) 
    VALUES (p_id_usuario, v_nro_pedido, 'pendiente', v_subtotal_global, 0, v_subtotal_global, p_metodo_envio, p_direccion);
    
    SET v_id_pedido = LAST_INSERT_ID();

    INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario, subtotal, descuento)
    SELECT v_id_pedido, id_producto, cantidad, precio_unitario, (cantidad * precio_unitario), 0
    FROM items_carrito WHERE id_carrito = v_id_carrito;

    INSERT INTO pagos (id_pedido, id_metodo, monto, estado) 
    VALUES (v_id_pedido, p_id_metodo_pago, v_subtotal_global, 'pendiente');

    UPDATE carritos SET estado = 'convertido', fecha_actualizacion = CURRENT_TIMESTAMP WHERE id_carrito = v_id_carrito;

    COMMIT;
END$$

DELIMITER ;