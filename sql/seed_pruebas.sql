-- ==========================================================
-- TRAVELINK - SEED DE DATOS SINTÉTICOS PARA PRUEBAS DE SEGURIDAD
-- Entorno local exclusivamente. Datos 100% ficticios.
-- Estructura alineada exactamente con sql/travelink_schema.sql
-- ==========================================================

USE DBTravelink;

SET FOREIGN_KEY_CHECKS = 0;

-- 1. Personas sintéticas (IDs a partir de 100 para no chocar con datos_minimos)
INSERT INTO Persona (idPersona, nombre, apellidoPaterno, apellidoMaterno, nroDocumento, telefono, email) VALUES
(100, 'Turista', 'Alfa', 'Prueba', '10000001', '900000001', 'turista_a@test.local'),
(101, 'Turista', 'Beta', 'Prueba', '10000002', '900000002', 'turista_b@test.local'),
(102, 'Representante', 'Agencia', 'Demo', '10000003', '900000003', 'agencia_demo@test.local'),
(103, 'Admin', 'Seguro', 'Local', '10000004', '900000004', 'admin_seguro@test.local')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre), email = VALUES(email);

-- 2. Usuarios sintéticos con hashes BCrypt generados por Spring Security
-- Contraseñas reales:
-- turista_a@test.local   -> TestTurista#2026
-- turista_b@test.local   -> TestTurista#2027
-- agencia_demo@test.local -> TestAgencia#2026
-- admin_seguro@test.local -> TestAdmin#2026
INSERT INTO Usuario (idUsuario, idPersona, idRol, nombreUsuario, contrasena, estado) VALUES
(100, 100, 1, 'turista_a@test.local', '$2a$10$CrJmkehOIC2FYa/BKn9DHOAfa66sHxCTpp/BUCNS4BvD9bg7nMdGS', 'ACTIVO'),
(101, 101, 1, 'turista_b@test.local', '$2a$10$Dt8Z8dXSlhqTRG7l8sa/ZONMS1gVhuUII8bmuc9CUbaCNSmgtrTa.', 'ACTIVO'),
(102, 102, 2, 'agencia_demo@test.local', '$2a$10$mrKLcGFE3gRgcbfpxkLW5OKAnjtIgeUn1g0lz8nndDs0tudhC3HAy', 'ACTIVO'),
(103, 103, 3, 'admin_seguro@test.local', '$2a$10$XeHmUgMXoQseIKl0nXAX8etkY8zwe7oshdWgcrJEAeVhSdDPI9AZO', 'ACTIVO')
ON DUPLICATE KEY UPDATE contrasena = VALUES(contrasena), estado = 'ACTIVO';

-- 3. Agencia sintética vinculada al usuario 102
INSERT INTO Agencia (idAgencia, idUsuario, ruc, razonSocial, nombreComercial, direccion, telefono, email, estado, promedioCalificacion) VALUES
(10, 102, '20999999991', 'Agencia Demo S.A.C.', 'Agencia Demo Tours', 'Av. Las Pruebas 123, Lima', '900000003', 'agencia_demo@test.local', 'ACTIVO', 5.0)
ON DUPLICATE KEY UPDATE nombreComercial = VALUES(nombreComercial), estado = 'ACTIVO';

-- Solicitud de agencia aprobada (requerida por AuthApiController para permitir el login de agencia)
INSERT INTO SolicitudAgencia (idSolicitud, idUsuario, ruc, razonSocial, representanteLegal, telefonoContacto, correoContacto, estado, fechaSolicitud) VALUES
(10, 102, '20999999991', 'Agencia Demo S.A.C.', 'Representante Agencia Demo', '900000003', 'agencia_demo@test.local', 'Aceptado', NOW())
ON DUPLICATE KEY UPDATE estado = 'Aceptado';

-- 4. Tour y Fechas de prueba (Catálogo extendido con 8 destinos principales)
INSERT INTO Tour (idTour, idAgencia, idDestino, slug, nombre, descripcion, itinerario, queIncluye, queNoIncluye, precioAdulto, precioNino, precioBebe, estado, aceptaBebes) VALUES
(100, 10, 8, 'tour-machu-picchu', 'Tour Machu Picchu Mágico', 'Maravilla del mundo moderno con vista panorámica y tren turístico', 'Día 1: Recorrido por la ciudadela inca', 'Transporte, tren, guía, entradas', 'Almuerzo buffet', 250.00, 150.00, 0.00, 'ACTIVO', 0),
(101, 10, 15, 'city-tour-lima-colonial', 'City Tour Lima Colonial', 'Tour por el centro histórico, catacumbas y malecón de Miraflores', 'Día 1: Plaza Mayor, convento San Francisco y Barranco', 'Transporte turístico, guía oficial', 'Propinas', 80.00, 50.00, 0.00, 'ACTIVO', 0),
(102, 10, 8, 'montana-7-colores', 'Montaña de 7 Colores Vinicunca', 'Maravilloso paisaje andino a más de 5000 msnm con vistas panorámicas', 'Día 1: Trekking guiado a la cordillera del Vilcanota', 'Transporte, guía, desayuno, almuerzo', 'Boleto de entrada', 140.00, 100.00, 0.00, 'ACTIVO', 0),
(103, 10, 8, 'valle-sagrado-incas', 'Valle Sagrado de los Incas', 'Recorrido tradicional por Pisac, Ollantaytambo y Chinchero', 'Día 1: Historia viva, mercados artesanales y fortalezas incas', 'Transporte turístico, guía oficial, almuerzo', 'Boleto turístico', 160.00, 110.00, 0.00, 'ACTIVO', 1),
(104, 10, 4, 'canon-del-colca', 'Cañón del Colca y Ruta del Cóndor', 'Avistamiento del majestuoso vuelo del cóndor y baños termales', 'Día 1: Chivay, Mirador Cruz del Cóndor y termas', 'Transporte, guía bilingüe, paradas panorámicas', 'Entrada BTC', 180.00, 120.00, 0.00, 'ACTIVO', 0),
(105, 10, 11, 'oasis-huacachina', 'Oasis de Huacachina y Tubulares en el Desierto', 'Aventura extrema en buggies sobre las dunas y sandboarding', 'Día 1: Bodega vitivinícola, dunas y atardecer', 'Buggy arenero, tabla sandboard, degustación', 'Almuerzo a la carta', 120.00, 90.00, 0.00, 'ACTIVO', 1),
(106, 10, 21, 'islas-uros-taquile', 'Islas Flotantes de los Uros y Taquile', 'Navegación en el Lago Titicaca descubriendo la cultura aymara y quechua', 'Día 1: Puerto Puno, islas flotantes de Uros y Taquile', 'Lancha rápida, guía, almuerzo trucha, entradas', 'Paseo balsa totora', 130.00, 95.00, 0.00, 'ACTIVO', 1),
(107, 10, 2, 'laguna-69-huascaran', 'Laguna 69 y Parque Nacional Huascarán', 'Espectacular caminata entre picos nevados hasta la laguna turquesa', 'Día 1: Trekking de alta montaña en Cordillera Blanca', 'Transporte, guía de montaña, botiquín de altura', 'Entrada SERNANP', 150.00, 150.00, 0.00, 'ACTIVO', 0)
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre), estado = 'ACTIVO';

INSERT INTO TourFecha (idTourFecha, idTour, fecha, horaInicio, cupoTotal, cupoDisponible, estado) VALUES
(100, 100, DATE_ADD(CURDATE(), INTERVAL 15 DAY), '08:00:00', 30, 28, 'DISPONIBLE'),
(101, 101, DATE_ADD(CURDATE(), INTERVAL 20 DAY), '09:00:00', 25, 23, 'DISPONIBLE'),
(102, 102, DATE_ADD(CURDATE(), INTERVAL 16 DAY), '04:00:00', 30, 28, 'DISPONIBLE'),
(103, 103, DATE_ADD(CURDATE(), INTERVAL 17 DAY), '08:00:00', 25, 20, 'DISPONIBLE'),
(104, 104, DATE_ADD(CURDATE(), INTERVAL 19 DAY), '03:00:00', 30, 25, 'DISPONIBLE'),
(105, 105, DATE_ADD(CURDATE(), INTERVAL 21 DAY), '09:00:00', 35, 30, 'DISPONIBLE'),
(106, 106, DATE_ADD(CURDATE(), INTERVAL 23 DAY), '07:30:00', 25, 22, 'DISPONIBLE'),
(107, 107, DATE_ADD(CURDATE(), INTERVAL 24 DAY), '05:00:00', 20, 18, 'DISPONIBLE')
ON DUPLICATE KEY UPDATE estado = 'DISPONIBLE';

INSERT INTO TourImagen (idImagen, idTour, url, esPrincipal, orden) VALUES
(100, 100, 'img/machupicchu.jpg', 1, 1),
(101, 101, 'img/lima.jpg', 1, 1),
(102, 102, 'img/7colores.jpg', 1, 1),
(103, 103, 'img/cusco.jpg', 1, 1),
(104, 104, 'img/colca.jpg', 1, 1),
(105, 105, 'img/ica.jpg', 1, 1),
(106, 106, 'img/uros.jpg', 1, 1),
(107, 107, 'img/huaraz.jpg', 1, 1)
ON DUPLICATE KEY UPDATE url = VALUES(url), esPrincipal = 1;

-- 5. Reservas distintas para Turista A y Turista B (Fundamental para la prueba de IDOR)
-- Reserva #500 -> Pertenece al Turista A (ID 100)
INSERT INTO Reserva (idReserva, idUsuario, idAgencia, idTour, idTourFecha, nombreTour, codigoReserva, fechaRegistro, fechaInicio, fechaFin, estado, total) VALUES
(500, 100, 10, 100, 100, 'Tour Sintético Machu Picchu Mágico', 'TRV-A100-TEST', NOW(), DATE_ADD(CURDATE(), INTERVAL 15 DAY), DATE_ADD(CURDATE(), INTERVAL 15 DAY), 'Confirmada', 500.00)
ON DUPLICATE KEY UPDATE codigoReserva = VALUES(codigoReserva);

INSERT INTO DetalleReserva (idDetalle, idReserva, idTourFecha, cantAdultos, cantNinos, cantBebes, subtotal) VALUES
(500, 500, 100, 2, 0, 0, 500.00)
ON DUPLICATE KEY UPDATE subtotal = VALUES(subtotal);

INSERT INTO Pasajero (idPasajero, idReserva, nroDocumento, nombre, apellidoPaterno, apellidoMaterno, esTitular, tipo) VALUES
(500, 500, '10000001', 'Turista', 'Alfa', 'Prueba', 1, 'ADULTO'),
(501, 500, '10000099', 'Acompañante', 'Alfa', 'Prueba', 0, 'ADULTO')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

INSERT INTO MetodoPago (idMetodoPago, idReserva, tipoPago, monto, esAdelanto, estadoPago, numeroOperacion, fechaPago) VALUES
(500, 500, 'Tarjeta', 500.00, 0, 'Completado', 'OP-SINT-A500', NOW())
ON DUPLICATE KEY UPDATE estadoPago = 'Completado';

INSERT INTO Pago (idPago, idReserva, monto, fechaPago, metodoPago, estado, numeroOperacion) VALUES
(500, 500, 500.00, NOW(), 'Tarjeta', 'COMPLETADO', 'OP-SINT-A500')
ON DUPLICATE KEY UPDATE estado = 'COMPLETADO';

-- Reserva #501 -> Pertenece al Turista B (ID 101)
INSERT INTO Reserva (idReserva, idUsuario, idAgencia, idTour, idTourFecha, nombreTour, codigoReserva, fechaRegistro, fechaInicio, fechaFin, estado, total) VALUES
(501, 101, 10, 101, 101, 'City Tour Lima Colonial Sintético', 'TRV-B101-TEST', NOW(), DATE_ADD(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), 'Confirmada', 160.00)
ON DUPLICATE KEY UPDATE codigoReserva = VALUES(codigoReserva);

INSERT INTO DetalleReserva (idDetalle, idReserva, idTourFecha, cantAdultos, cantNinos, cantBebes, subtotal) VALUES
(501, 501, 101, 2, 0, 0, 160.00)
ON DUPLICATE KEY UPDATE subtotal = VALUES(subtotal);

INSERT INTO Pasajero (idPasajero, idReserva, nroDocumento, nombre, apellidoPaterno, apellidoMaterno, esTitular, tipo) VALUES
(502, 501, '10000002', 'Turista', 'Beta', 'Prueba', 1, 'ADULTO'),
(503, 501, '10000098', 'Acompañante', 'Beta', 'Prueba', 0, 'ADULTO')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

INSERT INTO MetodoPago (idMetodoPago, idReserva, tipoPago, monto, esAdelanto, estadoPago, numeroOperacion, fechaPago) VALUES
(501, 501, 'Tarjeta', 160.00, 0, 'Completado', 'OP-SINT-B501', NOW())
ON DUPLICATE KEY UPDATE estadoPago = 'Completado';

INSERT INTO Pago (idPago, idReserva, monto, fechaPago, metodoPago, estado, numeroOperacion) VALUES
(501, 501, 160.00, NOW(), 'Tarjeta', 'COMPLETADO', 'OP-SINT-B501')
ON DUPLICATE KEY UPDATE estado = 'COMPLETADO';

SET FOREIGN_KEY_CHECKS = 1;
