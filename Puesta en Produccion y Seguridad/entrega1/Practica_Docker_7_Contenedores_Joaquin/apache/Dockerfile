FROM httpd:2.4-alpine

# Ficheros estáticos incorporados en la imagen: no se utilizan volúmenes.
COPY index.html /usr/local/apache2/htdocs/index.html
COPY estilos.css /usr/local/apache2/htdocs/estilos.css
COPY php-proxy.conf /usr/local/apache2/conf/extra/php-proxy.conf

# Activar los módulos para enviar las peticiones PHP a PHP-FPM.
RUN sed -i \
      -e 's/^#LoadModule proxy_module/LoadModule proxy_module/' \
      -e 's/^#LoadModule proxy_fcgi_module/LoadModule proxy_fcgi_module/' \
      /usr/local/apache2/conf/httpd.conf \
    && printf '\nInclude conf/extra/php-proxy.conf\n' >> /usr/local/apache2/conf/httpd.conf \
    && chmod 644 /usr/local/apache2/htdocs/index.html \
                 /usr/local/apache2/htdocs/estilos.css \
                 /usr/local/apache2/conf/extra/php-proxy.conf

EXPOSE 80
