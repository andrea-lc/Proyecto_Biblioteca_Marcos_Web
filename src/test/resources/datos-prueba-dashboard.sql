-- ============================================================================
-- DATOS DE PRUEBA SOLO PARA DESARROLLO (Dashboard y Circulación)
-- Archivo: src/test/resources/datos-prueba-dashboard.sql
-- NO se ejecuta automáticamente en producción ni en pruebas de solo lectura.
--
-- Cómo cargar manualmente (MySQL local de desarrollo):
--   mysql -u root -p gestion_biblioteca < src/test/resources/datos-prueba-dashboard.sql
--
-- Cómo borrar después (elimina SOLO los registros marcados como demo):
--   Ver bloque de limpieza al final de este archivo (descomentar o ejecutar).
-- ============================================================================

-- 1. Categorías (6)
INSERT IGNORE INTO categoria (nombre, descripcion) VALUES
('Literatura latinoamericana', '[DEMO] Narrativa y poesía de América Latina'),
('Ciencia y divulgación', '[DEMO] Física, biología, astronomía y divulgación científica'),
('Historia y memoria', '[DEMO] Historia universal, andina y contemporánea'),
('Tecnología y programación', '[DEMO] Arquitectura de software, bases de datos y sistemas'),
('Filosofía y ensayo', '[DEMO] Pensamiento crítico, ética y ensayo literario'),
('Arte y diseño editorial', '[DEMO] Tipografía, diseño gráfico e historia del arte');

-- 2. Editoriales (5)
INSERT INTO editorial (nombre, pais, sitio_web) VALUES
('Editorial Tierra Firme (Demo)', 'Perú', 'https://demo.bibliot.test/tierra-firme'),
('Ediciones Sur Austral (Demo)', 'Argentina', 'https://demo.bibliot.test/sur-austral'),
('Prensa Andina Académica (Demo)', 'Colombia', 'https://demo.bibliot.test/prensa-andina'),
('Taller Tipográfico Norte (Demo)', 'España', 'https://demo.bibliot.test/taller-norte'),
('Fondo Cultural del Pacífico (Demo)', 'México', 'https://demo.bibliot.test/fondo-pacifico');

-- 3. Autores (10)
INSERT INTO autor (nombres, apellidos, nacionalidad, biografia) VALUES
('Mateo', 'Vargas Paredes', 'Peruana', '[DEMO] Escritor y cronista limeño'),
('Lucía', 'Mendoza Ríos', 'Colombiana', '[DEMO] Investigadora en historia social'),
('Sebastián', 'Alarcón Soto', 'Chilena', '[DEMO] Divulgador científico y físico'),
('Valeria', 'Montesinos Cruz', 'Mexicana', '[DEMO] Ensayista y editora cultural'),
('Joaquín', 'Salazar Quiroga', 'Argentina', '[DEMO] Novelista y dramaturgo'),
('Camila', 'Navarro Delgado', 'Española', '[DEMO] Diseñadora editorial y tipógrafa'),
('Andrés', 'Cárdenas Huamán', 'Peruana', '[DEMO] Historiador del mundo andino'),
('Elena', 'Rojas Benítez', 'Uruguaya', '[DEMO] Ingeniera de sistemas y docente'),
('Diego', 'Peralta Chávez', 'Ecuatoriana', '[DEMO] Filósofo contemporáneo'),
('Mariana', 'Ibarra Figueroa', 'Mexicana', '[DEMO] Crítica literaria y traductora');

-- 4. Libros (30 libros reales en español)
INSERT INTO libro (titulo, isbn, paginas, fecha_publicacion, estado, descripcion, id_editorial) VALUES
('Crónicas del valle húmedo', '9789990000011', 284, '2018-04-12', 'Disponible', 'Relatos en torno a la memoria rural del sur andino.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('La arquitectura de la tinta', '9789990000028', 216, '2020-09-05', 'Disponible', 'Ensayo ilustrado sobre diseño de libros y tipografía clásica.', (SELECT id_editorial FROM editorial WHERE nombre = 'Taller Tipográfico Norte (Demo)' LIMIT 1)),
('Cartografía de las estrellas australes', '9789990000035', 340, '2021-02-18', 'Disponible', 'Introducción accesible a la astronomía del hemisferio sur.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('Estructuras limpias en sistemas distribuidos', '9789990000042', 412, '2022-06-22', 'Disponible', 'Principios prácticos para construir servicios tolerantes a fallos.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('El último invierno en Montevideo', '9789990000059', 260, '2016-11-10', 'Disponible', 'Novela sobre reencuentros y archivos olvidados.', (SELECT id_editorial FROM editorial WHERE nombre = 'Ediciones Sur Austral (Demo)' LIMIT 1)),
('Rutas comerciales de los Andes', '9789990000066', 390, '2017-07-19', 'Disponible', 'Estudio histórico de intercambios entre sierra y costa.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('Ética para tiempos veloces', '9789990000073', 198, '2023-03-14', 'Disponible', 'Reflexiones breves sobre atención, lectura y vida pública.', (SELECT id_editorial FROM editorial WHERE nombre = 'Fondo Cultural del Pacífico (Demo)' LIMIT 1)),
('Fundamentos de bases de datos relacionales', '9789990000080', 465, '2021-08-30', 'Disponible', 'Modelado, normalización y optimización de consultas SQL.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('El oficio del encuadernador', '9789990000097', 176, '2019-05-03', 'Disponible', 'Guía histórica y técnica de encuadernación artesanal.', (SELECT id_editorial FROM editorial WHERE nombre = 'Taller Tipográfico Norte (Demo)' LIMIT 1)),
('Biología de los bosques de neblina', '9789990000103', 312, '2020-10-12', 'Disponible', 'Ecología y conservación de ecosistemas montañosos.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('Vísperas del puerto antiguo', '9789990000110', 248, '2015-03-21', 'Disponible', 'Tres generaciones frente al mar del Pacífico.', (SELECT id_editorial FROM editorial WHERE nombre = 'Fondo Cultural del Pacífico (Demo)' LIMIT 1)),
('Historia breve de la imprenta americana', '9789990000127', 295, '2018-11-08', 'Disponible', 'Desde los primeros talleres virreinales hasta las prensas modernas.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('Algoritmos para lectura y búsqueda textual', '9789990000134', 356, '2023-01-25', 'Disponible', 'Indexación invertida y procesamiento del idioma español.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('Cuadernos de la pampa gris', '9789990000141', 210, '2014-08-17', 'Disponible', 'Cuentos breves escritos durante viajes en ferrocarril.', (SELECT id_editorial FROM editorial WHERE nombre = 'Ediciones Sur Austral (Demo)' LIMIT 1)),
('Mecánica cuántica sin vértigo', '9789990000158', 328, '2022-04-09', 'Disponible', 'Explicación conceptual de experimentos fundamentales.', (SELECT id_editorial FROM editorial WHERE nombre = 'Fondo Cultural del Pacífico (Demo)' LIMIT 1)),
('Diálogos sobre la ciudad letrada', '9789990000165', 234, '2019-09-14', 'Disponible', 'Ensayos acerca de bibliotecas públicas y ciudadanía.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('La proporción áurea en la página impresa', '9789990000172', 188, '2021-12-01', 'Disponible', 'Márgenes, retículas y ritmo tipográfico clásico.', (SELECT id_editorial FROM editorial WHERE nombre = 'Taller Tipográfico Norte (Demo)' LIMIT 1)),
('Memorias del archivo perdido', '9789990000189', 274, '2017-02-11', 'Disponible', 'Investigación novelada en torno a manuscritos desaparecidos.', (SELECT id_editorial FROM editorial WHERE nombre = 'Ediciones Sur Austral (Demo)' LIMIT 1)),
('Patrones de diseño web accesible', '9789990000196', 318, '2023-07-07', 'Disponible', 'Semántica HTML, contraste, teclado y lectores de pantalla.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('El siglo de las independencias vistas desde el sur', '9789990000202', 430, '2016-06-28', 'Disponible', 'Lectura comparada de procesos políticos latinoamericanos.', (SELECT id_editorial FROM editorial WHERE nombre = 'Ediciones Sur Austral (Demo)' LIMIT 1)),
('Botánica útil de la sierra central', '9789990000219', 265, '2019-01-19', 'Disponible', 'Catálogo ilustrado de especies nativas y usos tradicionales.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('Caminos de papel y piedra', '9789990000226', 222, '2020-05-23', 'Disponible', 'Poesía reunida entre 2005 y 2019.', (SELECT id_editorial FROM editorial WHERE nombre = 'Fondo Cultural del Pacífico (Demo)' LIMIT 1)),
('Introducción a la teoría de la ciencia', '9789990000233', 302, '2018-09-30', 'Disponible', 'El método científico, la refutación y el consenso académico.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('Estética del grabado moderno', '9789990000240', 204, '2021-03-16', 'Disponible', 'Técnicas calcográficas y litográficas en América.', (SELECT id_editorial FROM editorial WHERE nombre = 'Taller Tipográfico Norte (Demo)' LIMIT 1)),
('El relojero de Arequipa', '9789990000257', 290, '2022-10-04', 'Disponible', 'Novela histórica ambientada a comienzos del siglo XX.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('Ingeniería de datos reproducibles', '9789990000264', 376, '2024-02-12', 'Disponible', 'Flujos analíticos auditables y agregaciones eficientes.', (SELECT id_editorial FROM editorial WHERE nombre = 'Prensa Andina Académica (Demo)' LIMIT 1)),
('Cartas a un joven bibliotecario', '9789990000271', 164, '2023-05-18', 'Disponible', 'Vocación, curaduría de colecciones y trato al lector.', (SELECT id_editorial FROM editorial WHERE nombre = 'Fondo Cultural del Pacífico (Demo)' LIMIT 1)),
('Clima y civilizaciones precolombinas', '9789990000288', 354, '2019-11-26', 'Disponible', 'Evidencia paleoclimática y adaptación agrícola.', (SELECT id_editorial FROM editorial WHERE nombre = 'Editorial Tierra Firme (Demo)' LIMIT 1)),
('Teoría del color en materiales impresos', '9789990000295', 192, '2020-07-08', 'Disponible', 'Papeles sin blanqueador, tintas cálidas y legibilidad.', (SELECT id_editorial FROM editorial WHERE nombre = 'Taller Tipográfico Norte (Demo)' LIMIT 1)),
('Las horas lentas del observatorio', '9789990000301', 268, '2024-04-02', 'Disponible', 'Crónica literaria sobre astronomía en alta montaña.', (SELECT id_editorial FROM editorial WHERE nombre = 'Ediciones Sur Austral (Demo)' LIMIT 1));

-- 5. Relaciones Libro - Autor (1 autor principal por libro)
INSERT INTO libro_autor (id_libro, id_autor)
SELECT l.id_libro, a.id_autor
FROM (
    SELECT '9789990000011' AS isbn, 'Vargas Paredes' AS ap UNION ALL
    SELECT '9789990000028', 'Navarro Delgado' UNION ALL
    SELECT '9789990000035', 'Alarcón Soto' UNION ALL
    SELECT '9789990000042', 'Rojas Benítez' UNION ALL
    SELECT '9789990000059', 'Salazar Quiroga' UNION ALL
    SELECT '9789990000066', 'Cárdenas Huamán' UNION ALL
    SELECT '9789990000073', 'Peralta Chávez' UNION ALL
    SELECT '9789990000080', 'Rojas Benítez' UNION ALL
    SELECT '9789990000097', 'Navarro Delgado' UNION ALL
    SELECT '9789990000103', 'Alarcón Soto' UNION ALL
    SELECT '9789990000110', 'Ibarra Figueroa' UNION ALL
    SELECT '9789990000127', 'Mendoza Ríos' UNION ALL
    SELECT '9789990000134', 'Rojas Benítez' UNION ALL
    SELECT '9789990000141', 'Salazar Quiroga' UNION ALL
    SELECT '9789990000158', 'Alarcón Soto' UNION ALL
    SELECT '9789990000165', 'Montesinos Cruz' UNION ALL
    SELECT '9789990000172', 'Navarro Delgado' UNION ALL
    SELECT '9789990000189', 'Vargas Paredes' UNION ALL
    SELECT '9789990000196', 'Rojas Benítez' UNION ALL
    SELECT '9789990000202', 'Mendoza Ríos' UNION ALL
    SELECT '9789990000219', 'Cárdenas Huamán' UNION ALL
    SELECT '9789990000226', 'Ibarra Figueroa' UNION ALL
    SELECT '9789990000233', 'Peralta Chávez' UNION ALL
    SELECT '9789990000240', 'Navarro Delgado' UNION ALL
    SELECT '9789990000257', 'Vargas Paredes' UNION ALL
    SELECT '9789990000264', 'Rojas Benítez' UNION ALL
    SELECT '9789990000271', 'Montesinos Cruz' UNION ALL
    SELECT '9789990000288', 'Cárdenas Huamán' UNION ALL
    SELECT '9789990000295', 'Navarro Delgado' UNION ALL
    SELECT '9789990000301', 'Alarcón Soto'
) m
JOIN libro l ON l.isbn = m.isbn
JOIN autor a ON a.apellidos = m.ap AND a.biografia LIKE '[DEMO]%';

-- 6. Relaciones Libro - Categoría
INSERT INTO libro_categoria (id_libro, id_categoria)
SELECT l.id_libro, c.id_categoria
FROM (
    SELECT '9789990000011' AS isbn, 'Literatura latinoamericana' AS cat UNION ALL
    SELECT '9789990000028', 'Arte y diseño editorial' UNION ALL
    SELECT '9789990000035', 'Ciencia y divulgación' UNION ALL
    SELECT '9789990000042', 'Tecnología y programación' UNION ALL
    SELECT '9789990000059', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000066', 'Historia y memoria' UNION ALL
    SELECT '9789990000073', 'Filosofía y ensayo' UNION ALL
    SELECT '9789990000080', 'Tecnología y programación' UNION ALL
    SELECT '9789990000097', 'Arte y diseño editorial' UNION ALL
    SELECT '9789990000103', 'Ciencia y divulgación' UNION ALL
    SELECT '9789990000110', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000127', 'Historia y memoria' UNION ALL
    SELECT '9789990000134', 'Tecnología y programación' UNION ALL
    SELECT '9789990000141', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000158', 'Ciencia y divulgación' UNION ALL
    SELECT '9789990000165', 'Filosofía y ensayo' UNION ALL
    SELECT '9789990000172', 'Arte y diseño editorial' UNION ALL
    SELECT '9789990000189', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000196', 'Tecnología y programación' UNION ALL
    SELECT '9789990000202', 'Historia y memoria' UNION ALL
    SELECT '9789990000219', 'Ciencia y divulgación' UNION ALL
    SELECT '9789990000226', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000233', 'Filosofía y ensayo' UNION ALL
    SELECT '9789990000240', 'Arte y diseño editorial' UNION ALL
    SELECT '9789990000257', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000264', 'Tecnología y programación' UNION ALL
    SELECT '9789990000271', 'Filosofía y ensayo' UNION ALL
    SELECT '9789990000288', 'Historia y memoria' UNION ALL
    SELECT '9789990000295', 'Arte y diseño editorial' UNION ALL
    SELECT '9789990000301', 'Ciencia y divulgación' UNION ALL
    SELECT '9789990000301', 'Literatura latinoamericana' UNION ALL
    SELECT '9789990000127', 'Arte y diseño editorial'
) m
JOIN libro l ON l.isbn = m.isbn
JOIN categoria c ON c.nombre = m.cat;

-- 7. Ejemplares físicos (60 ejemplares: 28 Disponible, 16 Prestado, 6 Reservado, 10 No disponible)
INSERT INTO ejemplar (id_libro, codigo_inventario, ubicacion, estado, fecha_adquisicion)
SELECT l.id_libro, CONCAT('DEMO-', LPAD(seq.n, 3, '0'), '-A'), CONCAT('Sala A · Estante ', ((seq.n - 1) % 6) + 1),
       CASE
           WHEN seq.n <= 16 THEN 'Prestado'
           WHEN seq.n <= 22 THEN 'Reservado'
           ELSE 'Disponible'
       END,
       DATE_SUB(CURDATE(), INTERVAL (seq.n * 10) DAY)
FROM (
    SELECT '9789990000011' AS isbn, 1 AS n UNION ALL SELECT '9789990000028', 2 UNION ALL SELECT '9789990000035', 3 UNION ALL
    SELECT '9789990000042', 4 UNION ALL SELECT '9789990000059', 5 UNION ALL SELECT '9789990000066', 6 UNION ALL
    SELECT '9789990000073', 7 UNION ALL SELECT '9789990000080', 8 UNION ALL SELECT '9789990000097', 9 UNION ALL
    SELECT '9789990000103', 10 UNION ALL SELECT '9789990000110', 11 UNION ALL SELECT '9789990000127', 12 UNION ALL
    SELECT '9789990000134', 13 UNION ALL SELECT '9789990000141', 14 UNION ALL SELECT '9789990000158', 15 UNION ALL
    SELECT '9789990000165', 16 UNION ALL SELECT '9789990000172', 17 UNION ALL SELECT '9789990000189', 18 UNION ALL
    SELECT '9789990000196', 19 UNION ALL SELECT '9789990000202', 20 UNION ALL SELECT '9789990000219', 21 UNION ALL
    SELECT '9789990000226', 22 UNION ALL SELECT '9789990000233', 23 UNION ALL SELECT '9789990000240', 24 UNION ALL
    SELECT '9789990000257', 25 UNION ALL SELECT '9789990000264', 26 UNION ALL SELECT '9789990000271', 27 UNION ALL
    SELECT '9789990000288', 28 UNION ALL SELECT '9789990000295', 29 UNION ALL SELECT '9789990000301', 30
) seq
JOIN libro l ON l.isbn = seq.isbn;

INSERT INTO ejemplar (id_libro, codigo_inventario, ubicacion, estado, fecha_adquisicion)
SELECT l.id_libro, CONCAT('DEMO-', LPAD(seq.n, 3, '0'), '-B'), CONCAT('Sala B · Estante ', ((seq.n - 1) % 5) + 1),
       CASE
           WHEN seq.n > 20 THEN 'No disponible'
           ELSE 'Disponible'
       END,
       DATE_SUB(CURDATE(), INTERVAL (seq.n * 8) DAY)
FROM (
    SELECT '9789990000011' AS isbn, 1 AS n UNION ALL SELECT '9789990000028', 2 UNION ALL SELECT '9789990000035', 3 UNION ALL
    SELECT '9789990000042', 4 UNION ALL SELECT '9789990000059', 5 UNION ALL SELECT '9789990000066', 6 UNION ALL
    SELECT '9789990000073', 7 UNION ALL SELECT '9789990000080', 8 UNION ALL SELECT '9789990000097', 9 UNION ALL
    SELECT '9789990000103', 10 UNION ALL SELECT '9789990000110', 11 UNION ALL SELECT '9789990000127', 12 UNION ALL
    SELECT '9789990000134', 13 UNION ALL SELECT '9789990000141', 14 UNION ALL SELECT '9789990000158', 15 UNION ALL
    SELECT '9789990000165', 16 UNION ALL SELECT '9789990000172', 17 UNION ALL SELECT '9789990000189', 18 UNION ALL
    SELECT '9789990000196', 19 UNION ALL SELECT '9789990000202', 20 UNION ALL SELECT '9789990000219', 21 UNION ALL
    SELECT '9789990000226', 22 UNION ALL SELECT '9789990000233', 23 UNION ALL SELECT '9789990000240', 24 UNION ALL
    SELECT '9789990000257', 25 UNION ALL SELECT '9789990000264', 26 UNION ALL SELECT '9789990000271', 27 UNION ALL
    SELECT '9789990000288', 28 UNION ALL SELECT '9789990000295', 29 UNION ALL SELECT '9789990000301', 30
) seq
JOIN libro l ON l.isbn = seq.isbn;

-- 8. Lectores (20 lectores registrados a lo largo de los últimos 12 meses; contraseña demo = Admin12345)
INSERT INTO usuario (nombres, apellidos, dni, email, telefono, direccion, password, id_rol, fecha_registro, activo)
SELECT d.nom, d.ape, d.dni, d.mail, d.tel, 'Av. Demo 100, Arequipa',
       '$2a$10$LykiLB0Ihfyxm094btUBQubxaXSpayTHlvbg/6S2HCxCbTNezip7C',
       (SELECT id_rol FROM rol WHERE UPPER(nombre) = 'LECTOR' LIMIT 1),
       DATE_SUB(NOW(), INTERVAL d.dias_atras DAY),
       b'1'
FROM (
    SELECT 'Sofía' AS nom, 'Ramírez Quispe' AS ape, '91000001' AS dni, 'lector01@demo.bibliot.test' AS mail, '987100001' AS tel, 330 AS dias_atras UNION ALL
    SELECT 'Gabriel', 'Torres Condori', '91000002', 'lector02@demo.bibliot.test', '987100002', 305 UNION ALL
    SELECT 'Paula', 'Huerta Cáceres', '91000003', 'lector03@demo.bibliot.test', '987100003', 280 UNION ALL
    SELECT 'Rodrigo', 'Pacheco Díaz', '91000004', 'lector04@demo.bibliot.test', '987100004', 250 UNION ALL
    SELECT 'Daniela', 'Gómez Mamani', '91000005', 'lector05@demo.bibliot.test', '987100005', 220 UNION ALL
    SELECT 'Martín', 'Flores Zeballos', '91000006', 'lector06@demo.bibliot.test', '987100006', 190 UNION ALL
    SELECT 'Adriana', 'Benavides Paz', '91000007', 'lector07@demo.bibliot.test', '987100007', 165 UNION ALL
    SELECT 'Esteban', 'Lozano Vera', '91000008', 'lector08@demo.bibliot.test', '987100008', 145 UNION ALL
    SELECT 'Claudia', 'Núñez Herrera', '91000009', 'lector09@demo.bibliot.test', '987100009', 120 UNION ALL
    SELECT 'Nicolás', 'Sánchez Pinto', '91000010', 'lector10@demo.bibliot.test', '987100010', 100 UNION ALL
    SELECT 'Renata', 'Castillo Lazo', '91000011', 'lector11@demo.bibliot.test', '987100011', 85 UNION ALL
    SELECT 'Tomás', 'Ortega Valdivia', '91000012', 'lector12@demo.bibliot.test', '987100012', 70 UNION ALL
    SELECT 'Isidora', 'Velarde Arias', '91000013', 'lector13@demo.bibliot.test', '987100013', 55 UNION ALL
    SELECT 'Bruno', 'Medina Ticona', '91000014', 'lector14@demo.bibliot.test', '987100014', 40 UNION ALL
    SELECT 'Juliana', 'Cornejo Salas', '91000015', 'lector15@demo.bibliot.test', '987100015', 32 UNION ALL
    SELECT 'Felipe', 'Escobar Tapia', '91000016', 'lector16@demo.bibliot.test', '987100016', 22 UNION ALL
    SELECT 'Antonella', 'León Gutiérrez', '91000017', 'lector17@demo.bibliot.test', '987100017', 14 UNION ALL
    SELECT 'Lucas', 'Aguilar Chávez', '91000018', 'lector18@demo.bibliot.test', '987100018', 9 UNION ALL
    SELECT 'Ximena', 'Barriga Mora', '91000019', 'lector19@demo.bibliot.test', '987100019', 4 UNION ALL
    SELECT 'Mauricio', 'Paredes Soto', '91000020', 'lector20@demo.bibliot.test', '987100020', 1
) d;

-- 9. Reservas (25 reservas: 6 Pendiente, 6 Confirmada, 5 Atendida, 4 Expirada [2 por fecha + 2 por estado], 4 Cancelada)
INSERT INTO reserva (id_usuario, id_libro, fecha_reserva, fecha_expiracion, estado)
SELECT
    (SELECT id_usuario FROM usuario WHERE email = r.mail LIMIT 1),
    (SELECT id_libro FROM libro WHERE isbn = r.isbn LIMIT 1),
    DATE_SUB(NOW(), INTERVAL r.f_res DAY),
    DATE_ADD(NOW(), INTERVAL r.f_exp DAY),
    r.est
FROM (
    -- 6 Pendiente (vigentes)
    SELECT 'lector01@demo.bibliot.test' AS mail, '9789990000233' AS isbn, 1 AS f_res, 2 AS f_exp, 'Pendiente' AS est UNION ALL
    SELECT 'lector02@demo.bibliot.test', '9789990000240', 1, 3, 'Pendiente' UNION ALL
    SELECT 'lector03@demo.bibliot.test', '9789990000257', 2, 2, 'Pendiente' UNION ALL
    SELECT 'lector04@demo.bibliot.test', '9789990000264', 0, 3, 'Pendiente' UNION ALL
    SELECT 'lector05@demo.bibliot.test', '9789990000271', 1, 2, 'Pendiente' UNION ALL
    SELECT 'lector06@demo.bibliot.test', '9789990000288', 2, 1, 'Pendiente' UNION ALL
    -- 6 Confirmada (vigentes, vinculadas a 6 préstamos 'Por entregar' y ejemplares 17..22 'Reservado')
    SELECT 'lector07@demo.bibliot.test', '9789990000172', 1, 2, 'Confirmada' UNION ALL
    SELECT 'lector08@demo.bibliot.test', '9789990000189', 1, 2, 'Confirmada' UNION ALL
    SELECT 'lector09@demo.bibliot.test', '9789990000196', 2, 1, 'Confirmada' UNION ALL
    SELECT 'lector10@demo.bibliot.test', '9789990000202', 0, 3, 'Confirmada' UNION ALL
    SELECT 'lector11@demo.bibliot.test', '9789990000219', 1, 2, 'Confirmada' UNION ALL
    SELECT 'lector12@demo.bibliot.test', '9789990000226', 1, 3, 'Confirmada' UNION ALL
    -- 5 Atendida
    SELECT 'lector13@demo.bibliot.test', '9789990000011', 25, -22, 'Atendida' UNION ALL
    SELECT 'lector14@demo.bibliot.test', '9789990000028', 20, -17, 'Atendida' UNION ALL
    SELECT 'lector15@demo.bibliot.test', '9789990000035', 15, -12, 'Atendida' UNION ALL
    SELECT 'lector16@demo.bibliot.test', '9789990000042', 10, -7, 'Atendida' UNION ALL
    SELECT 'lector17@demo.bibliot.test', '9789990000059', 8, -5, 'Atendida' UNION ALL
    -- 4 Expirada (2 ya marcadas 'Expirada' y 2 'Pendiente' con fecha_expiracion pasada)
    SELECT 'lector18@demo.bibliot.test', '9789990000066', 12, -9, 'Expirada' UNION ALL
    SELECT 'lector19@demo.bibliot.test', '9789990000073', 9, -6, 'Expirada' UNION ALL
    SELECT 'lector20@demo.bibliot.test', '9789990000080', 7, -2, 'Pendiente' UNION ALL
    SELECT 'lector01@demo.bibliot.test', '9789990000097', 6, -1, 'Pendiente' UNION ALL
    -- 4 Cancelada
    SELECT 'lector02@demo.bibliot.test', '9789990000103', 30, -27, 'Cancelada' UNION ALL
    SELECT 'lector03@demo.bibliot.test', '9789990000110', 22, -19, 'Cancelada' UNION ALL
    SELECT 'lector04@demo.bibliot.test', '9789990000127', 14, -11, 'Cancelada' UNION ALL
    SELECT 'lector05@demo.bibliot.test', '9789990000134', 5, -2, 'Cancelada'
) r;

-- 10. Préstamos (80 préstamos: 56 Devuelto, 10 Activo, 6 Vencido, 6 Por entregar, 2 Cancelado)
-- 10.a) 56 préstamos Devuelto repartidos en los últimos 12 meses (usando ejemplares 001-B..020-B)
INSERT INTO prestamo (id_usuario, id_ejemplar, fecha_prestamo, fecha_vencimiento, estado)
SELECT
    (SELECT id_usuario FROM usuario WHERE email = CONCAT('lector', LPAD(((seq.n - 1) % 20) + 1, 2, '0'), '@demo.bibliot.test') LIMIT 1),
    (SELECT id_ejemplar FROM ejemplar WHERE codigo_inventario = CONCAT('DEMO-', LPAD(((seq.n - 1) % 20) + 1, 3, '0'), '-B') LIMIT 1),
    DATE_SUB(NOW(), INTERVAL seq.dias_atras DAY),
    DATE_ADD(DATE_SUB(NOW(), INTERVAL seq.dias_atras DAY), INTERVAL 14 DAY),
    'Devuelto'
FROM (
    SELECT 1 AS n, 340 AS dias_atras UNION ALL SELECT 2, 330 UNION ALL SELECT 3, 320 UNION ALL SELECT 4, 310 UNION ALL
    SELECT 5, 295 UNION ALL SELECT 6, 285 UNION ALL SELECT 7, 275 UNION ALL SELECT 8, 265 UNION ALL
    SELECT 9, 250 UNION ALL SELECT 10, 240 UNION ALL SELECT 11, 230 UNION ALL SELECT 12, 220 UNION ALL
    SELECT 13, 210 UNION ALL SELECT 14, 200 UNION ALL SELECT 15, 190 UNION ALL SELECT 16, 180 UNION ALL
    SELECT 17, 170 UNION ALL SELECT 18, 165 UNION ALL SELECT 19, 158 UNION ALL SELECT 20, 150 UNION ALL
    SELECT 21, 145 UNION ALL SELECT 22, 138 UNION ALL SELECT 23, 132 UNION ALL SELECT 24, 125 UNION ALL
    SELECT 25, 118 UNION ALL SELECT 26, 112 UNION ALL SELECT 27, 105 UNION ALL SELECT 28, 98 UNION ALL
    SELECT 29, 92 UNION ALL SELECT 30, 86 UNION ALL SELECT 31, 80 UNION ALL SELECT 32, 74 UNION ALL
    SELECT 33, 68 UNION ALL SELECT 34, 62 UNION ALL SELECT 35, 56 UNION ALL SELECT 36, 50 UNION ALL
    SELECT 37, 45 UNION ALL SELECT 38, 41 UNION ALL SELECT 39, 37 UNION ALL SELECT 40, 33 UNION ALL
    SELECT 41, 28 UNION ALL SELECT 42, 25 UNION ALL SELECT 43, 22 UNION ALL SELECT 44, 20 UNION ALL
    SELECT 45, 18 UNION ALL SELECT 46, 16 UNION ALL SELECT 47, 14 UNION ALL SELECT 48, 12 UNION ALL
    SELECT 49, 10 UNION ALL SELECT 50, 8 UNION ALL SELECT 51, 7 UNION ALL SELECT 52, 6 UNION ALL
    SELECT 53, 5 UNION ALL SELECT 54, 4 UNION ALL SELECT 55, 3 UNION ALL SELECT 56, 2
) seq;

-- 10.b) Registrar devoluciones para los 56 préstamos devueltos de demo
INSERT INTO devolucion (id_prestamo, fecha_devolucion, observacion)
SELECT p.id_prestamo,
       LEAST(NOW(), DATE_ADD(p.fecha_prestamo, INTERVAL 9 DAY)),
       'Devolución registrada en datos de prueba [DEMO]'
FROM prestamo p
JOIN ejemplar e ON e.id_ejemplar = p.id_ejemplar
WHERE e.codigo_inventario LIKE 'DEMO-%-B'
  AND p.estado = 'Devuelto'
  AND NOT EXISTS (SELECT 1 FROM devolucion d WHERE d.id_prestamo = p.id_prestamo);

-- 10.c) 10 préstamos Activo (ejemplares DEMO-001-A .. DEMO-010-A en estado Prestado)
INSERT INTO prestamo (id_usuario, id_ejemplar, fecha_prestamo, fecha_vencimiento, estado)
SELECT
    (SELECT id_usuario FROM usuario WHERE email = CONCAT('lector', LPAD(seq.n, 2, '0'), '@demo.bibliot.test') LIMIT 1),
    (SELECT id_ejemplar FROM ejemplar WHERE codigo_inventario = CONCAT('DEMO-', LPAD(seq.n, 3, '0'), '-A') LIMIT 1),
    DATE_SUB(NOW(), INTERVAL seq.dias_atras DAY),
    DATE_ADD(NOW(), INTERVAL (14 - seq.dias_atras) DAY),
    'Activo'
FROM (
    SELECT 1 AS n, 1 AS dias_atras UNION ALL SELECT 2, 2 UNION ALL SELECT 3, 3 UNION ALL SELECT 4, 4 UNION ALL SELECT 5, 5 UNION ALL
    SELECT 6, 6 UNION ALL SELECT 7, 7 UNION ALL SELECT 8, 8 UNION ALL SELECT 9, 9 UNION ALL SELECT 10, 10
) seq;

-- 10.d) 6 préstamos Vencido (3 con estado='Activo' vencido por fecha y 3 con estado='Vencido', ejemplares 011-A..016-A)
INSERT INTO prestamo (id_usuario, id_ejemplar, fecha_prestamo, fecha_vencimiento, estado)
SELECT
    (SELECT id_usuario FROM usuario WHERE email = CONCAT('lector', LPAD(seq.n, 2, '0'), '@demo.bibliot.test') LIMIT 1),
    (SELECT id_ejemplar FROM ejemplar WHERE codigo_inventario = CONCAT('DEMO-', LPAD(seq.n, 3, '0'), '-A') LIMIT 1),
    DATE_SUB(NOW(), INTERVAL seq.dias_atras DAY),
    DATE_SUB(NOW(), INTERVAL (seq.dias_atras - 14) DAY),
    seq.est
FROM (
    SELECT 11 AS n, 18 AS dias_atras, 'Activo' AS est UNION ALL
    SELECT 12, 21, 'Activo' UNION ALL
    SELECT 13, 25, 'Activo' UNION ALL
    SELECT 14, 29, 'Vencido' UNION ALL
    SELECT 15, 34, 'Vencido' UNION ALL
    SELECT 16, 40, 'Vencido'
) seq;

-- 10.e) 6 préstamos 'Por entregar' (vinculados a las 6 reservas Confirmada y ejemplares 017-A..022-A Reservado)
INSERT INTO prestamo (id_usuario, id_ejemplar, id_reserva, fecha_prestamo, fecha_vencimiento, estado)
SELECT
    r.id_usuario,
    (SELECT id_ejemplar FROM ejemplar WHERE codigo_inventario = CONCAT('DEMO-', LPAD(seq.n, 3, '0'), '-A') LIMIT 1),
    r.id_reserva,
    NULL,
    NULL,
    'Por entregar'
FROM (
    SELECT 17 AS n, '9789990000172' AS isbn UNION ALL
    SELECT 18, '9789990000189' UNION ALL
    SELECT 19, '9789990000196' UNION ALL
    SELECT 20, '9789990000202' UNION ALL
    SELECT 21, '9789990000219' UNION ALL
    SELECT 22, '9789990000226'
) seq
JOIN libro l ON l.isbn = seq.isbn
JOIN reserva r ON r.id_libro = l.id_libro AND r.estado = 'Confirmada';

-- 10.f) 2 préstamos Cancelado (fechas nulas al cancelarse antes de entrega)
INSERT INTO prestamo (id_usuario, id_ejemplar, fecha_prestamo, fecha_vencimiento, estado)
SELECT
    (SELECT id_usuario FROM usuario WHERE email = 'lector19@demo.bibliot.test' LIMIT 1),
    (SELECT id_ejemplar FROM ejemplar WHERE codigo_inventario = 'DEMO-023-A' LIMIT 1),
    NULL, NULL, 'Cancelado'
UNION ALL
SELECT
    (SELECT id_usuario FROM usuario WHERE email = 'lector20@demo.bibliot.test' LIMIT 1),
    (SELECT id_ejemplar FROM ejemplar WHERE codigo_inventario = 'DEMO-024-A' LIMIT 1),
    NULL, NULL, 'Cancelado';


-- ============================================================================
-- BLOQUE DE LIMPIEZA MANUAL (ejecutar para borrar SOLO los datos de prueba)
-- ============================================================================
/*
DELETE d FROM devolucion d
JOIN prestamo p ON p.id_prestamo = d.id_prestamo
JOIN ejemplar e ON e.id_ejemplar = p.id_ejemplar
WHERE e.codigo_inventario LIKE 'DEMO-%';

DELETE p FROM prestamo p
JOIN ejemplar e ON e.id_ejemplar = p.id_ejemplar
WHERE e.codigo_inventario LIKE 'DEMO-%';

DELETE r FROM reserva r
JOIN usuario u ON u.id_usuario = r.id_usuario
WHERE u.email LIKE '%@demo.bibliot.test';

DELETE FROM ejemplar WHERE codigo_inventario LIKE 'DEMO-%';
DELETE lc FROM libro_categoria lc JOIN libro l ON l.id_libro = lc.id_libro WHERE l.isbn LIKE '9789990000%';
DELETE la FROM libro_autor la JOIN libro l ON l.id_libro = la.id_libro WHERE l.isbn LIKE '9789990000%';
DELETE FROM libro WHERE isbn LIKE '9789990000%';
DELETE FROM usuario WHERE email LIKE '%@demo.bibliot.test';
DELETE FROM autor WHERE biografia LIKE '[DEMO]%';
DELETE FROM editorial WHERE sitio_web LIKE 'https://demo.bibliot.test/%';
DELETE FROM categoria WHERE descripcion LIKE '[DEMO]%';
*/
