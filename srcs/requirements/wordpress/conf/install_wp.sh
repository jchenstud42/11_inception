#!/bin/sh

# Waiting for mariadb to be ready
echo "Waiting for mariadb to be ready..."
until mysqladmin ping -h mariadb --silent; do
  echo "Keep waiting for mariadb..."
  sleep 3
done

# Checking if wordpress is already installed, else...
echo "Checking if wordpress is already installed..."
if [ -f "$WP_PATH/wp-config.php" ]; then
  echo "Wordpress is already installed! Skipping installation..."
else
  echo "Wordpress not found. Installation in progress..."

  if [ ! -x /usr/local/bin/wp ]; then
   wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
   chmod +x wp-cli.phar
   mv wp-cli.phar /usr/local/bin/
  fi

  wp core download --path=$WP_PATH --allow-root
  wp config create --dbname=$MYSQL_DATABASE --dbuser=$MYSQL_USER --dbpass=$MYSQL_PASSWORD --dbhost=mariadb --path=$WP_PATH --skip-check --allow-root
  wp core install --path=$WP_PATH --url="https://$DOMAIN_NAME" --title="$WP_TITLE" --admin_user="$WP_USER" --admin_password="$WP_PASSWORD" --admin_email="$WP_EMAIL" --skip-email --allow-root
fi

if wp user get admin --path=$WP_PATH --allow-root > /dev/null 2>&1; then
  echo "Deleting default user 'admin'..."
  wp user delete admin --path=$WP_PATH --allow-root --yes
fi

if ! wp user get $WP_USER --path=$WP_PATH --allow-root > /dev/null 2>&1; then
  echo "Creating a new admin user..."
  wp user create $WP_USER $WP_EMAIL --role=administrator --user_pass=$WP_PASSWORD --path=$WP_PATH --allow-root
else
  echo "Custom admin user already exists."
fi

if ! wp user get $NORMAL_WP_USER --path=$WP_PATH --allow-root > /dev/null 2>&1; then
  echo "Creating a normal user..."
  wp user create $NORMAL_WP_USER $NORMAL_WP_EMAIL --role=author --user_pass=$NORMAL_WP_PASSWORD --path=$WP_PATH --allow-root
else
  echo "Normal admin user already exists."
fi

if ! wp theme is-installed twentytwentytwo --path=$WP_PATH --allow-root; then
  echo "Installing twentytwentytwo theme..."
  wp theme install twentytwentytwo --activate --path=$WP_PATH --allow-root
  wp option update template twentytwentytwo --path=$WP_PATH --allow-root
  wp option update stylesheet twentytwentytwo --path=$WP_PATH --allow-root
fi

echo "Launching PHP-FPM..."
exec /usr/sbin/php-fpm8.2 -F
