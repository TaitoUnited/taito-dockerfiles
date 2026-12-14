
# CUSTOMIZATION INSTRUCTIONS:
# - Override `/config/nginx/nginx-custom.conf` with your own. Defined environment variables are substituted.
# - Add custom Coraza and fail2ban configs, if you like.
# - Override /start.sh, if you want to run fail2ban in the same container.
# - Download official GeoIP2 from MaxMind using your license key. Example:
#
#   RUN --mount=type=secret,id=maxmind_account_id \
#       --mount=type=secret,id=maxmind_license_key \
#     curl -fSL -u $(cat /run/secrets/maxmind_account_id):$(cat /run/secrets/maxmind_license_key) \
#       -o /tmp/GeoIP2-Country.tar.gz \
#       'https://download.maxmind.com/geoip/databases/GeoIP2-Country/download?suffix=tar.gz' && \
#     mkdir -p /usr/share/GeoIP /tmp/maxmind && \
#     tar -xzf /tmp/GeoIP2-Country.tar.gz -C /tmp/maxmind && \
#     find /tmp/maxmind -type f -name 'GeoIP2-Country.mmdb' \
#       -exec cp {} /usr/share/GeoIP/geoip.mmdb \; && \
#     test -f /usr/share/GeoIP/geoip.mmdb && \
#     rm -rf /tmp/maxmind /tmp/GeoIP2-Country.tar.gz


# Set NGINX_VERSION to be approximately the same as is used on the coraza-crs image
ARG NGINX_VERSION=1.30.6
ARG GEOIP2_VERSION=3.4

# ---------------------------------------------
# Stage 1: Build GeoIP2 Nginx module
# ---------------------------------------------
FROM nginx:${NGINX_VERSION} AS geoip2-builder

ARG NGINX_VERSION

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libc-dev \
    make \
    curl \
    ca-certificates \
    libmaxminddb-dev \
    libpcre2-dev \
    zlib1g-dev \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

ARG GEOIP2_VERSION

RUN curl -fsSL \
      "https://github.com/leev/ngx_http_geoip2_module/archive/refs/tags/${GEOIP2_VERSION}.tar.gz" \
      -o /tmp/geoip2.tar.gz && \
    mkdir /tmp/geoip2 && \
    tar xzf /tmp/geoip2.tar.gz --strip-components=1 -C /tmp/geoip2 && \
    curl -fsSL \
      "https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz" \
      -o /tmp/nginx.tar.gz && \
    tar xzf /tmp/nginx.tar.gz -C /tmp && \
    cd "/tmp/nginx-${NGINX_VERSION}" && \
    ./configure \
      --with-compat \
      --add-dynamic-module=/tmp/geoip2 && \
    make modules && \
    mkdir -p /output && \
    cp objs/ngx_http_geoip2_module.so /output/

# ---------------------------------------------
# Stage 2: Extend Coraza CRS Nginx image
# ---------------------------------------------

# https://github.com/coreruleset/coraza-crs-docker/tree/main/nginx
FROM ghcr.io/coreruleset/coraza-crs:4.25.2-nginx-202612120512

USER root

# Runtime dependencies for GeoIP2 and fail2ban
RUN apt-get update && apt-get install -y --no-install-recommends \
    libmaxminddb0 \
    && rm -rf /var/lib/apt/lists/*

# TODO: fail2ban
# fail2ban \
# iptables \
# procps \

# Install compiled GeoIP2 module
# TODO: check also https://github.com/corazawaf/coraza-geoip
COPY --from=geoip2-builder \
    /output/ngx_http_geoip2_module.so \
    /usr/lib/nginx/modules/ngx_http_geoip2_module.so

# TODO: fail2ban
# RUN mkdir -p /run/fail2ban /etc/fail2ban-custom

# Start
COPY start.sh /start.sh

# Configuration.
COPY nginx-example.conf /config/nginx/nginx-custom.conf
# COPY coraza/config.d/* /opt/coraza/config.d
# COPY coraza/rules.d/* /opt/coraza/rules.d

# TODO: fail2ban
# COPY fail2ban/* /etc/fail2ban-custom

RUN touch /config/nginx/nginx.conf && \
    chown 101:root /config/nginx/nginx.conf

# Download free GeoLite2 from unofficial source
RUN unset SSL_CERT_FILE && \
    curl -fsSL \
      "https://raw.githubusercontent.com/wp-statistics/GeoLite2-Country/refs/heads/master/GeoLite2-Country.mmdb.gz" \
      -o /tmp/GeoLite2-Country.mmdb.gz && \
    gunzip /tmp/GeoLite2-Country.mmdb.gz && \
    mkdir -p /usr/share/GeoIP && \
    cp /tmp/GeoLite2-Country.mmdb /usr/share/GeoIP/geoip.mmdb && \
    test -f /usr/share/GeoIP/geoip.mmdb

# Run as nginx user
USER 101
ENTRYPOINT ["/start.sh"]
CMD ["nginx", "-g", "daemon off;"]