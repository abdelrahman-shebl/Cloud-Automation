#!/bin/bash
set -e

# Add PHP repository for PHP 8.2
apt-get update
apt-get install -y software-properties-common
add-apt-repository -y ppa:ondrej/php
apt-get update

# Install required packages with PHP 8.2
apt-get install -y --no-install-recommends git php8.2 php8.2-cli php8.2-mysql php8.2-mbstring \
  php8.2-xml php8.2-curl php8.2-zip php8.2-intl unzip composer

mkdir -p /var/www/laravel-app

# Create .env file with database settings
cat > /var/www/laravel-app/.env <<EOF
APP_ENV=production
APP_KEY=
APP_DEBUG=false

DB_CONNECTION=mysql
DB_HOST=${db_host}
DB_PORT=3306
DB_DATABASE=${db_name}
DB_USERNAME=${db_user}
DB_PASSWORD=${db_password}
EOF

# Create systemd service for Laravel
cat > /etc/systemd/system/laravel.service << 'SERVICE_EOF'
[Unit]
Description=Laravel Application
After=network.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/laravel-app
ExecStart=/usr/bin/php -S 0.0.0.0:8000 -t /var/www/laravel-app/public
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
SERVICE_EOF

# Your deployment script
cat > /var/www/laravel-app/deploy.sh << 'EOF2'
#!/bin/bash
set -e

cd /var/www/laravel-app

# Check if this is a git repo, if not clone it
if [ ! -d ".git" ]; then
  echo "Initializing Laravel repository..."
  # Backup .env file
  cp /var/www/laravel-app/.env /tmp/.env.backup
  # Remove any existing files first
  rm -rf /var/www/laravel-app/*
  rm -rf /var/www/laravel-app/.[!.]*
  # Clone repo
  git clone https://github.com/abdelrahman-shebl/laravel.git /var/www/laravel-app
  # Restore .env
  mv /tmp/.env.backup /var/www/laravel-app/.env
  # Set proper ownership
  chown -R www-data:www-data /var/www/laravel-app
  # Run composer as www-data user
  sudo -u www-data composer install --no-interaction --prefer-dist --optimize-autoloader
  sudo -u www-data php artisan key:generate --force
  php artisan migrate --force
  
  # Enable and start Laravel service
  systemctl enable laravel.service
  systemctl start laravel.service
else
  echo "Pulling new changes..."
  git pull origin main
  
  echo "Installing composer dependencies..."
  sudo -u www-data composer install --no-interaction --prefer-dist --optimize-autoloader
  
  echo "Running migrations..."
  php artisan migrate --force
  
  echo "Clearing caches..."
  php artisan optimize
  
  # Restart Laravel service
  systemctl restart laravel.service
fi
EOF2

chmod +x /var/www/laravel-app/deploy.sh

# Note: Laravel service will be started after deployment runs
# The deploy.sh script should restart the service after setup
