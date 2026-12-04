# Práctica Kubernetes 6 - Joaquín García Altamirano

Esta carpeta contiene la versión Kubernetes de la práctica anterior de Docker 5.

Se arrancan los contenedores equivalentes:

1. PostgreSQL
2. Adminer
3. Apache
4. PHP-FPM
5. Fluentd
6. Elasticsearch
7. Kibana

En Kubernetes Apache y Fluentd van en el mismo Pod para que Fluentd pueda leer los logs de Apache desde un volumen compartido. Por eso verás 6 Deployments, pero están los 7 contenedores pedidos.

## Archivos

- `kubernetes-practica6.yml`: manifiesto Kubernetes completo.
- `apache/`: Dockerfile e HTML/CSS de Apache de la práctica anterior.
- `php/`: Dockerfile y aplicación PHP de la práctica anterior.
- `fluentd/`: Dockerfile de Fluentd de la práctica anterior.
- `postgres/Productos.sql`: datos iniciales de PostgreSQL.

## Imágenes necesarias

Antes de aplicar el YAML, crea las imágenes locales:

```bash
cd ~/peps/entrega1/practica6-kubernetes
docker build -t practica6-apache:latest ./apache
docker build -t practica6-php:latest ./php
docker build -t practica6-fluentd:latest ./fluentd
```

Si usas kind, después carga las imágenes al cluster:

```bash
kind load docker-image practica6-apache:latest
kind load docker-image practica6-php:latest
kind load docker-image practica6-fluentd:latest
```

En el cluster kubeadm/Vagrant de clase, si los nodos no ven las imágenes locales del host, hay que subirlas a un registro o cargarlas en cada nodo.

## Despliegue

```bash
kubectl apply -f kubernetes-practica6.yml
kubectl -n practica6 get pods,svc,pvc
```

## Servicios publicados

- Apache/PHP: NodePort `30092`
- Adminer: NodePort `30091`
- Elasticsearch: NodePort `30200`
- Kibana: NodePort `30601`

Ejemplos si el nodo es localhost/kind:

```bash
curl http://localhost:30092/index.php
curl http://localhost:30200/_cat/indices?v
```

Ejemplos si el nodo es una VM de Kubernetes:

```bash
curl http://IP_DEL_NODO:30092/index.php
curl http://IP_DEL_NODO:30200/_cat/indices?v
```

## Datos sensibles y volúmenes

- La contraseña de PostgreSQL (`clave1`) está en un Secret: `postgres-secret`.
- PostgreSQL usa PVC: `postgres-pvc`.
- Elasticsearch usa PVC: `elasticsearch-pvc`.
- Los logs compartidos Apache-Fluentd usan PVC: `apache-logs-pvc`.

## Limpieza

```bash
kubectl delete -f kubernetes-practica6.yml
```

Los PersistentVolumes tienen política `Retain`, así que los datos no se borran automáticamente.
