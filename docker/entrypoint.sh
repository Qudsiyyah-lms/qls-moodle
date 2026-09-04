#!/bin/bash
set -e

DATA_DIR="${MOODLE_DATA_DIR:-/var/www/moodledata}"
INSTALLED_MARKER="${DATA_DIR}/.moodle_installed"

echo "Waiting for database at ${MOODLE_DB_HOST}:${MOODLE_DB_PORT}..."
until php -r '
    try {
        new PDO(
            "pgsql:host=" . getenv("MOODLE_DB_HOST") . ";port=" . (getenv("MOODLE_DB_PORT") ?: 5432) . ";dbname=" . getenv("MOODLE_DB_NAME"),
            getenv("MOODLE_DB_USER"),
            getenv("MOODLE_DB_PASS")
        );
        exit(0);
    } catch (\Throwable $e) {
        exit(1);
    }
'; do
    echo "Database not ready yet, retrying in 3s..."
    sleep 3
done
echo "Database is up."

mkdir -p "${DATA_DIR}"
chown -R www-data:www-data "${DATA_DIR}"

if [ ! -f "${INSTALLED_MARKER}" ]; then
    echo "Running Moodle CLI installer..."
    su -s /bin/bash www-data -c "php /var/www/html/admin/cli/install_database.php \
        --agree-license \
        --fullname=\"${MOODLE_SITE_FULLNAME:-QLS Moodle}\" \
        --shortname=\"${MOODLE_SITE_SHORTNAME:-QLS}\" \
        --adminuser=\"${MOODLE_ADMIN_USER:-admin}\" \
        --adminpass=\"${MOODLE_ADMIN_PASS}\" \
        --adminemail=\"${MOODLE_ADMIN_EMAIL:-admin@example.com}\""
    touch "${INSTALLED_MARKER}"
    echo "Moodle installed."
else
    echo "Moodle already installed, skipping installer."
fi

exec "$@"
