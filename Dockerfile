FROM php:8.2-apache

# System libraries required to build the PHP extensions Moodle needs.
RUN apt-get update && apt-get install -y --no-install-recommends \
        libfreetype6-dev \
        libjpeg62-turbo-dev \
        libpng-dev \
        libzip-dev \
        libicu-dev \
        libxml2-dev \
        libonig-dev \
        libxslt1-dev \
        libcurl4-openssl-dev \
        libpq-dev \
        unzip \
        git \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        gd \
        intl \
        pgsql \
        pdo_pgsql \
        zip \
        soap \
        mbstring \
        xml \
        xsl \
        curl \
        exif \
        opcache \
    && pecl install redis \
    && docker-php-ext-enable redis

RUN a2enmod rewrite headers expires

# Moodle 5.x serves only the public/ subdirectory; config.php and lib/ stay
# outside the web root for security, so the vhost DocumentRoot must point there.
COPY docker/apache-moodle.conf /etc/apache2/sites-available/000-default.conf
COPY docker/php-moodle.ini /usr/local/etc/php/conf.d/moodle.ini

WORKDIR /var/www/html

COPY . /var/www/html
COPY docker/config.docker.php /var/www/html/config.php
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

RUN mkdir -p /var/www/moodledata \
    && chown -R www-data:www-data /var/www/html /var/www/moodledata

ENTRYPOINT ["entrypoint.sh"]
CMD ["apache2-foreground"]
