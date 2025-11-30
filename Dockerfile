# Dockerfile for Laravel app (PHP-FPM)
FROM php:8.3-fpm

# System deps
RUN apt-get update && apt-get install -y \
    git unzip libzip-dev libonig-dev libpng-dev libjpeg-dev libfreetype6-dev \
    zip curl libxml2-dev openssl

# PHP extensions
RUN docker-php-ext-install pdo_mysql mbstring zip exif pcntl bcmath gd xml

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Set working dir
WORKDIR /var/www

# Copy existing application
COPY . /var/www

# Set permissions for composer cache
RUN chown -R www-data:www-data /var/www \
    && chmod -R 755 /var/www

# Install composer dependencies
RUN composer install --prefer-dist --no-progress --no-interaction --optimize-autoloader

# Clear caches and optimize
RUN php artisan config:cache || true
RUN php artisan route:cache || true || true

# Expose socket (we'll use TCP for simplicity)
EXPOSE 9000

CMD ["php-fpm"]
