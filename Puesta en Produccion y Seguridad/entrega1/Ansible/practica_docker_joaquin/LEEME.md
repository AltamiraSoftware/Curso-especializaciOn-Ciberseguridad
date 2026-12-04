# Práctica Docker - Joaquín García Altamirano

## Objetivo
Tres contenedores Docker Compose: un balanceador Nginx, el backend Apache (`joaquin1`) y el backend Nginx (`joaquin2`). Ningún servicio utiliza volúmenes. Los HTML se incluyen durante la construcción de cada imagen con `COPY`.

## Arranque desde esta carpeta

```bash
docker --version
docker compose version
docker compose config
docker compose up -d --build
docker compose ps
```

Abrir `http://localhost:8088` desde el equipo donde se ejecuta Docker. El balanceador usa round robin por defecto. Recargar la página varias veces para ver alternar `servidor apache` y `servidor nginx`.

Verificar con terminal:

```bash
for i in $(seq 1 8); do curl -s http://localhost:8088/ | grep 'servidor '; done
docker compose ps
docker inspect -f '{{json .Mounts}}' joaquin1
docker inspect -f '{{json .Mounts}}' joaquin2
```

La salida de `docker inspect` será `[]` si no existen montajes (volúmenes o bind mounts).

Detener solo esta práctica:

```bash
docker compose down
```

## Archivos que entregar
- `docker-compose.yml`
- `balanceador/Dockerfile`
- `balanceador/default.conf`
- `apache/Dockerfile` y `apache/index.html`
- `nginx/Dockerfile` y `nginx/index.html`
- Captura de `docker compose ps`, del navegador alternando entre páginas y de `docker inspect` si el profesor pide evidencias.

Nota: no se han ejecutado contenedores desde este paquete: se debe levantar y verificar en el ordenador del alumno.
