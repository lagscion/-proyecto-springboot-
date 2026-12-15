-- =====================================================================
-- LogiTrack - Datos de prueba
-- Credenciales:  admin@logitrack.com / Admin123*
--                empleados (carlos, laura, andres @logitrack.com) / Empleado123*
-- El stock de productos es coherente con los movimientos registrados
-- (ENTRADAS - SALIDAS; las TRANSFERENCIAS no alteran el stock total).
-- =====================================================================
USE logitrack_db;

-- Usuarios
INSERT INTO usuarios (id, nombre, email, password_hash, rol, activo, creado_en) VALUES
(1, 'Administrador General', 'admin@logitrack.com',  '$2a$10$zHoUYSnVv7Kf.MnsWqC42.4VGB7YeDMEXGctMDly3nrrPeE.Tscim', 'ADMIN',    TRUE,  '2026-01-05 08:00:00'),
(2, 'Carlos Ramírez',        'carlos@logitrack.com', '$2a$10$PLtBKbyjbhVJNyc4b2bSieYt0GCkqEsYkMxvhA5Cexu3vUQF44VIG', 'EMPLEADO', TRUE,  '2026-01-06 08:30:00'),
(3, 'Laura Gómez',           'laura@logitrack.com',  '$2a$10$PLtBKbyjbhVJNyc4b2bSieYt0GCkqEsYkMxvhA5Cexu3vUQF44VIG', 'EMPLEADO', TRUE,  '2026-01-06 08:45:00'),
(4, 'Andrés Pardo',          'andres@logitrack.com', '$2a$10$PLtBKbyjbhVJNyc4b2bSieYt0GCkqEsYkMxvhA5Cexu3vUQF44VIG', 'EMPLEADO', FALSE, '2026-01-07 09:00:00');

-- Bodegas
INSERT INTO bodegas (id, nombre, ubicacion, capacidad, encargado) VALUES
(1, 'Bodega Central Bucaramanga', 'Parque Industrial Girón, Bucaramanga, Santander', 5000, 'Carlos Ramírez'),
(2, 'Bodega Norte Bogotá',        'Zona Industrial Puente Aranda, Bogotá D.C.',      8000, 'Laura Gómez'),
(3, 'Bodega Occidente Medellín',  'Itagüí, Antioquia',                               3500, 'Andrés Pardo');

-- Productos (stock final = entradas - salidas)
INSERT INTO productos (id, nombre, categoria, stock, precio) VALUES
(1,  'Laptop Lenovo IdeaPad 3',          'Electrónica', 35,  2199000.00),
(2,  'Mouse inalámbrico Logitech M170',  'Accesorios',  250,   45000.00),
(3,  'Teclado mecánico Redragon K552',   'Accesorios',  80,   150000.00),
(4,  'Monitor Samsung 24 pulgadas',      'Electrónica', 60,   650000.00),
(5,  'Silla ergonómica de oficina',      'Mobiliario',  32,   480000.00),
(6,  'Escritorio de madera 120 cm',      'Mobiliario',  30,   390000.00),
(7,  'Resma de papel carta 500 hojas',   'Papelería',   380,   14000.00),
(8,  'Impresora HP LaserJet Pro',        'Electrónica', 25,   890000.00),
(9,  'Cable HDMI 2 metros',              'Accesorios',  250,   18000.00),
(10, 'Caja de cartón corrugado mediana', 'Embalaje',    800,    3500.00);

-- Movimientos
INSERT INTO movimientos (id, fecha, tipo, usuario_id, bodega_origen_id, bodega_destino_id, observacion) VALUES
(1, '2026-02-02 09:15:00', 'ENTRADA',       1, NULL, 1, 'Compra inicial de equipos de cómputo'),
(2, '2026-02-03 10:30:00', 'ENTRADA',       2, NULL, 2, 'Ingreso de mobiliario y papelería'),
(3, '2026-02-04 14:00:00', 'ENTRADA',       3, NULL, 3, 'Ingreso de accesorios y embalaje'),
(4, '2026-02-10 11:20:00', 'TRANSFERENCIA', 1, 1,    3, 'Reabastecimiento sede Medellín'),
(5, '2026-02-15 16:45:00', 'SALIDA',        2, 1,    NULL, 'Despacho a cliente corporativo'),
(6, '2026-02-18 09:05:00', 'SALIDA',        3, 2,    NULL, 'Venta a oficina regional'),
(7, '2026-02-20 13:30:00', 'TRANSFERENCIA', 1, 2,    1, 'Traslado de escritorios a Bucaramanga'),
(8, '2026-02-25 15:10:00', 'SALIDA',        2, 3,    NULL, 'Despacho de embalaje y cables');

-- Detalle de movimientos
INSERT INTO movimiento_detalles (movimiento_id, producto_id, cantidad) VALUES
(1, 1, 50), (1, 2, 200), (1, 3, 100), (1, 4, 60),
(2, 5, 40), (2, 6, 30),  (2, 7, 500), (2, 8, 25),
(3, 9, 300), (3, 10, 1000), (3, 2, 100),
(4, 1, 10), (4, 4, 5),
(5, 1, 15), (5, 2, 50), (5, 3, 20),
(6, 5, 8),  (6, 7, 120),
(7, 6, 5),
(8, 10, 200), (8, 9, 50);

-- Auditoría
INSERT INTO auditorias (tipo_operacion, fecha_hora, usuario_id, usuario_email, entidad_afectada, entidad_id, valores_anteriores, valores_nuevos) VALUES
('INSERT', '2026-01-10 09:00:00', 1, 'admin@logitrack.com', 'Bodega', '1', NULL,
  JSON_OBJECT('nombre','Bodega Central Bucaramanga','capacidad',5000,'encargado','Carlos Ramírez')),
('INSERT', '2026-02-02 09:15:00', 1, 'admin@logitrack.com', 'Movimiento', '1', NULL,
  JSON_OBJECT('tipo','ENTRADA','bodegaDestinoId',1)),
('UPDATE', '2026-02-12 10:00:00', 1, 'admin@logitrack.com', 'Producto', '4',
  JSON_OBJECT('precio',620000.00), JSON_OBJECT('precio',650000.00)),
('UPDATE', '2026-02-22 08:30:00', 1, 'admin@logitrack.com', 'Bodega', '3',
  JSON_OBJECT('capacidad',3000), JSON_OBJECT('capacidad',3500)),
('DELETE', '2026-02-27 17:00:00', 1, 'admin@logitrack.com', 'Producto', '99',
  JSON_OBJECT('nombre','Producto descontinuado','categoria','Otros','stock',0,'precio',1000.00), NULL);
