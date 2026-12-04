# Práctica Docker: 7 contenedores — Joaquín García Altamirano

## Objetivo

Crear exactamente 7 contenedores: PostgreSQL, Adminer, Apache, PHP-FPM, Fluentd, Elasticsearch y Kibana. Apache ejecuta los archivos PHP a través de PHP-FPM y envía sus logs a Fluentd, que los almacena en Elasticsearch. Kibana permite explorarlos.

## Arquitectura

- Navegador → `http://localhost:9092` → Apache → `/index.php` → PHP-FPM → PostgreSQL (`joaquin`)
- Navegador → `http://localhost:9091` → Adminer → PostgreSQL
- Apache stdout/stderr → controlador Docker `fluentd` → Fluentd → Elasticsearch → Kibana (`http://localhost:5601`)
- Elasticsearch está accesible localmente en `http://localhost:9200` para comprobar índices.
- **Exactamente siete servicios.** No hay servidor Nginx en este apartado. No se usan volúmenes para archivos estáticos; se copian a la imagen Apache. PostgreSQL sí usa los dos volúmenes especificados.

## Preparación en tu Linux

Entra en la carpeta que contiene `docker-compose.yml`:

```bash
cd ~/peps/entrega1/Practica_Docker_7_Contenedores_Joaquin
mkdir -p "$HOME/datos-postgressql"
```

Si Elasticsearch muestra errores por `vm.max_map_count`, establece este parámetro **en el equipo Linux que ejecuta Docker**:

```bash
sudo sysctl -w vm.max_map_count=262144
```

Este valor no es permanente. El stack Elasticsearch/Kibana consume bastante memoria; comprueba el espacio libre y memoria del equipo antes del despliegue.

## Despliegue

```bash
docker compose config --quiet
docker compose up -d --build
docker compose ps
```

Si necesitas consultar fallos de arranque:

```bash
docker compose logs --tail=60 postgresql php elasticsearch fluentd kibana
```

**Importante:** Apache usa el controlador de logs `fluentd`, así que `docker compose logs apache` puede no mostrar sus mensajes. Consulta `docker compose logs fluentd` y los índices de Elasticsearch.

## Comprobaciones

1. Apache: `http://localhost:9092/index.html` (página HTML creada y copiada sin volúmenes).
2. PHP con tabla de productos: `http://localhost:9092/index.php`.
3. Adminer: `http://localhost:9091` con sistema **PostgreSQL**, servidor `postgresql`, usuario `root`, contraseña `clave1`, base de datos `joaquin`.
4. Kibana: `http://localhost:5601`.

Para comprobar la tabla dentro del contenedor:

```bash
docker compose exec postgresql psql -U root -d joaquin -c 'SELECT * FROM productos;'
```

Para generar logs en Apache y comprobar que se han indexado:

```bash
for i in {1..8}; do curl -s -o /dev/null -w "%{http_code}\n" http://localhost:9092/index.php; done
curl 'http://localhost:9200/_cat/indices?v'
curl 'http://localhost:9200/apache-logs-*/_count?pretty'
docker compose logs --tail=25 fluentd
```

En Kibana: **Stack Management → Data Views → Create data view**. Patrón `apache-logs-*`; selecciona `@timestamp` como campo temporal si aparece. Después abre **Discover**.

Nota: el enunciado contiene un ejemplo con el puerto **9094**, pero su requisito obligatorio es el **9092**. Esta práctica usa `9092`.

## Evidencias recomendadas

- `docker compose ps`: siete contenedores `Up`.
- Navegador en `localhost:9092/index.html` y `localhost:9092/index.php` mostrando el nombre, la tabla de productos y sus datos.
- Adminer conectado a `joaquin`.
- `curl localhost:9200/_cat/indices?v` mostrando `apache-logs-*`.
- Kibana Discover mostrando logs de Apache (el enunciado dice que estas capturas extra **no son necesarias**; sirven como comprobación).

## Si se reutiliza la carpeta de datos de PostgreSQL

Los scripts de `/docker-entrypoint-initdb.d/` **solo se ejecutan con el directorio de datos vacío**. Cambiar `Productos.sql` después del primer arranque no modifica una base de datos ya inicializada. No borres `$HOME/datos-postgressql` si contiene información que quieras conservar.

## Seguridad y limpieza

Es un laboratorio local, con credenciales didácticas (`clave1`) y Elasticsearch sin autenticación. Los puertos publicados se limitan al `127.0.0.1` del equipo anfitrión. No expondrías estos servicios tal cual en una red pública.

Para detener y eliminar solo los contenedores/red de ESTE proyecto, sin afectar a la práctica anterior:

```bash
docker compose down
```

`docker compose down` no elimina el directorio `$HOME/datos-postgressql`.
