FROM    debian:bookworm


# Installing nginx
RUN     apt update && apt install -y \
        nginx vim curl openssl

# Initializating TSL
RUN     mkdir -p /etc/nginx/ssl
RUN     openssl req -x509 -nodes -out /etc/nginx/ssl/inception.crt -keyout /etc/nginx/ssl/inception.key -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=42/CN=jchen.42.fr/UID=jchen"

# Copying the configuration file
RUN     mkdir -p /var/run/nginx
COPY    conf/nginx.conf /etc/nginx/nginx.conf

# Giving user the administrative rights
RUN     chmod 755 /var/www/html
RUN     chown -R www-data:www-data /var/www/html

# Launching nginx in the foreground
CMD [ "nginx", "-g", "daemon off;"]
