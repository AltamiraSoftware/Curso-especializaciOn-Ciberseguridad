-- La imagen de PostgreSQL crea automáticamente la base de datos joaquin.
-- Este script se ejecuta una sola vez al inicializar el volumen vacío.
CREATE TABLE IF NOT EXISTS productos (
    id          SERIAL PRIMARY KEY,
    nombre      VARCHAR(120) NOT NULL,
    descripcion TEXT NOT NULL,
    precio      NUMERIC(10, 2) NOT NULL CHECK (precio >= 0),
    stock       INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0)
);

INSERT INTO productos (id, nombre, descripcion, precio, stock) VALUES
(1, 'Teclado mecánico', 'Teclado compacto con conexión USB', 59.90, 8),
(2, 'Ratón óptico', 'Ratón ergonómico para oficina', 24.50, 15),
(3, 'Monitor 24 pulgadas', 'Monitor de escritorio Full HD', 149.99, 6),
(4, 'Memoria USB 64 GB', 'Almacenamiento portátil', 12.95, 21),
(5, 'Auriculares', 'Auriculares con micrófono', 39.00, 12)
ON CONFLICT (id) DO NOTHING;

SELECT setval(pg_get_serial_sequence('productos', 'id'), COALESCE((SELECT MAX(id) FROM productos), 1));
