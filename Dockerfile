# Application image of the QR Restaurant system (SQA plan section 10, Phase 2).
# Two stages:
#   1. check   - lints every PHP file of the app; a syntax error stops the build
#   2. runtime - Apache + PHP with only the folders the app needs, running as a non-root user

# ---------- Stage 1: check ----------
FROM php:8.2-cli AS check
WORKDIR /src
COPY public   ./public
COPY src      ./src
COPY includes ./includes
COPY config   ./config
RUN find . -name "*.php" -print0 | xargs -0 -n1 php -l > /dev/null

# ---------- Stage 2: runtime ----------
FROM php:8.2-apache AS runtime

# Install the latest Debian security fixes, then the PDO MySQL driver used by config/database.php.
# Error-Mode=any makes the build fail if the package lists cannot be downloaded,
# so the security upgrade is never skipped without anyone noticing.
RUN apt-get update -o APT::Update::Error-Mode=any \
    && apt-get upgrade -y \
    && docker-php-ext-install pdo_mysql \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Our own Apache site on port 8080 replaces the default site on port 80
COPY docker/apache-vhost.conf /etc/apache2/sites-available/000-default.conf
RUN sed -ri 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
    && echo "ServerTokens Prod" >> /etc/apache2/conf-available/security.conf

# Only the checked application folders go into the image (no tests, docs, scripts or .env)
WORKDIR /var/www/html
COPY --from=check --chown=www-data:www-data /src/ ./

# Run as the unprivileged Apache user
USER www-data
EXPOSE 8080

# Docker marks the container unhealthy when the app or its database stops answering
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD curl -fsS http://localhost:8080/health.php || exit 1
