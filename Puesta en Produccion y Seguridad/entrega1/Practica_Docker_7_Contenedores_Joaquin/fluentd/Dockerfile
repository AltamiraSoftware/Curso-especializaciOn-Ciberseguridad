# Imagen oficial Fluentd en variante Debian.
FROM fluent/fluentd:v1.20-debian-1
USER root

# Mismas versiones del cliente y plugin que la guía oficial de Fluentd para Elastic 8.
RUN gem install elasticsearch --version 8.19.0 --no-document \
    && gem install fluent-plugin-elasticsearch --version 5.4.3 --no-document

COPY --chown=fluent:fluent fluent.conf /fluentd/etc/fluent.conf
USER fluent
EXPOSE 24224
