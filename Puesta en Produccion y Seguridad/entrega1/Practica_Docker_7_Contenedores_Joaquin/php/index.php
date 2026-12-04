<?php
$host = getenv('DB_HOST') ?: 'postgresql';
$puerto = getenv('DB_PORT') ?: '5432';
$basedatos = getenv('DB_NAME') ?: 'joaquin';
$usuario = getenv('DB_USER') ?: 'root';
$contrasena = getenv('DB_PASSWORD') ?: '';

$productos = [];
$error = null;
try {
    $conexion = new PDO(
        "pgsql:host={$host};port={$puerto};dbname={$basedatos}",
        $usuario,
        $contrasena,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
    );
    $productos = $conexion->query(
        'SELECT id, nombre, descripcion, precio, stock FROM productos ORDER BY id'
    )->fetchAll();
} catch (Throwable $e) {
    error_log('Error de conexión/consulta PostgreSQL: ' . $e->getMessage());
    $error = 'No se pudieron cargar los productos. Revisa la base de datos y los logs de PHP.';
}
function escapar($valor): string {
    return htmlspecialchars((string) $valor, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Productos · Joaquín García Altamirano</title>
  <link rel="stylesheet" href="/estilos.css">
</head>
<body>
  <main class="contenedor">
    <div class="etiqueta">Apache → PHP-FPM → PostgreSQL</div>
    <h1>Tabla de productos</h1>
    <p>Alumno: <strong>Joaquín García Altamirano</strong></p>
    <p>Base de datos PostgreSQL: <strong><?= escapar($basedatos) ?></strong></p>
    <?php if ($error !== null): ?>
      <p role="alert"><?= escapar($error) ?></p>
    <?php else: ?>
      <table>
        <thead><tr><th>ID</th><th>Producto</th><th>Descripción</th><th class="numero">Precio (€)</th><th class="numero">Stock</th></tr></thead>
        <tbody>
          <?php foreach ($productos as $producto): ?>
            <tr>
              <td><?= escapar($producto['id']) ?></td>
              <td><?= escapar($producto['nombre']) ?></td>
              <td><?= escapar($producto['descripcion']) ?></td>
              <td class="numero"><?= escapar(number_format((float)$producto['precio'], 2, ',', '.')) ?></td>
              <td class="numero"><?= escapar($producto['stock']) ?></td>
            </tr>
          <?php endforeach; ?>
        </tbody>
      </table>
    <?php endif; ?>
    <p><a href="/index.html">Volver a la página estática de Apache</a></p>
  </main>
</body>
</html>
