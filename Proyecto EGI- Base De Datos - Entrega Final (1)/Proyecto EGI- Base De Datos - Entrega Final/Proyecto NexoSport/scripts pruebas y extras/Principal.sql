/* EGI BASE DE DATOS Punto 1 
NEXOSPORT 
Integrantes: Alejandro Diaz, Josue Aguirre, Leonardo Milow, Mateo Lujan, Rocio Avezon
*/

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