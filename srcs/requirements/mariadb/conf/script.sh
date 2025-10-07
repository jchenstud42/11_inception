#!/bin/sh

set -e

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql

echo "Creating $MYSQL_DATABASE database and user $MYSQL_USER..."

echo "----- MYSQL_ROOT_PASSWORD=${MYSQL_ROOT_PASSWORD}"

# Checking if MySQL is already initialized, if not then creates it
if [ ! -d "/var/lib/mysql/mysql" ]; then
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql
  mysqld --skip-networking --socket=/var/run/mysqld/mysqld.sock &
  pid="$!"

  until mysqladmin ping --socket=/var/run/mysqld/mysqld.sock --silent; do
    sleep 1
  done

  mysql --socket=/var/run/mysqld/mysqld.sock -e "CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;"
  mysql --socket=/var/run/mysqld/mysqld.sock -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';"
  mysql --socket=/var/run/mysqld/mysqld.sock -e "GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';"
  mysql --socket=/var/run/mysqld/mysqld.sock -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';"
  mysql --socket=/var/run/mysqld/mysqld.sock -e "FLUSH PRIVILEGES;"

  # # Importing the .env vars
  # sed -i "s|MYSQL_DATABASE|$MYSQL_DATABASE|g" /tmp/init.sql
  # sed -i "s|MYSQL_USER|$MYSQL_USER|g" /tmp/init.sql
  # sed -i "s|MYSQL_PASSWORD|$MYSQL_PASSWORD|g" /tmp/init.sql
  # sed -i "s|MYSQL_ROOT_PASSWORD|$MYSQL_ROOT_PASSWORD|g" /tmp/init.sql

#   mysql < /tmp/init.sql

#   mysql <<EOF
# ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
# FLUSH PRIVILEGES;
# EOF

  mysqladmin shutdown --socket=/var/run/mysqld/mysqld.sock
  wait $pid

  echo "Database successfully initialized!"
else
  echo "Database already exists, skipping initialization"
fi

# Launching mariadb on the foreground
exec mariadbd --user=mysql --console