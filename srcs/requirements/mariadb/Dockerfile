FROM    debian:bookworm


# Installing mariadb
RUN     apt update && apt install -y \
        mariadb-server
RUN     rm -rf /var/lib/mysql/*

# Copying the configuration file, and creating the database and user
COPY    conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY    conf/script.sh /tmp/.
# COPY    tools/init.sql /etc/mysql/init.sql

# Giving rights to mariadb
RUN     chown -R mysql:mysql /etc/mysql
RUN	chmod +x /tmp/script.sh

# Connecting the socket
RUN     mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld

# Replacing the default command, and launching mariadb
CMD     ["/tmp/script.sh"]
