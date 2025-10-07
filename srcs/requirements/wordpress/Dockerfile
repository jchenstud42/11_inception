FROM    debian:bookworm


# Installing the php service
RUN     apt update && apt install -y \
        wget php php-fpm php-mysql mariadb-client

# Downloading wordpress
RUN		wget https://fr.wordpress.org/wordpress-6.8.2-fr_FR.tar.gz -P /var/www
RUN		cd /var/www && tar -xzf wordpress-6.8.2-fr_FR.tar.gz && rm wordpress-6.8.2-fr_FR.tar.gz

# Preparing the sockets and giving accesses
RUN		mkdir -p /run/php
RUN		chown -R www-data:www-data /var/www/wordpress

# Configuring WP-CLI
RUN		wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
RUN		chmod +x wp-cli.phar
RUN		mv wp-cli.phar /usr/local/bin/wp

# Copying the configuration file
COPY    conf/www.conf /etc/php/8.2/fpm/pool.d/.

# Installing the website while keeping the volumes
COPY    conf/install_wp.sh /tmp/.
RUN     chmod +x /tmp/install_wp.sh

# Replacing the default command, and launching wordpress
CMD     ["/tmp/install_wp.sh"]
