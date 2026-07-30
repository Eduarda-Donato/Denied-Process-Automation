FROM azracrcorbackstagep.azurecr.io/imagemruntimeb3/python313:stable

ENV APP_USER=b3gpt

RUN useradd -m -d /home/$APP_USER -s /usr/sbin/nologin $APP_USER \
    && mkdir -p /app /app/.cache \
    && mkdir -p /home/$APP_USER/.cache \
    && chown -R $APP_USER:$APP_USER /app /home/$APP_USER

ENV HOME=/home/$APP_USER \
    XDG_CACHE_HOME=/app/.cache \
    PIP_CACHE_DIR=/app/.cache/pip

ENV SSL_CERT="/etc/ssl/certs/ca-certificates.crt" \
    SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt" \
    REQUESTS_CA_BUNDLE="/etc/ssl/certs/ca-certificates.crt" \
    http_proxy="http://proxyzs.intraservice.corp:8080" \
    https_proxy="http://proxyzs.intraservice.corp:8080" \
    HTTP_PROXY="http://proxyzs.intraservice.corp:8080" \
    HTTPS_PROXY="http://proxyzs.intraservice.corp:8080" \
    no_proxy="localhost,127.0.0.1,.intraservice.corp,nexus.intraservice.corp" \
    NO_PROXY="localhost,127.0.0.1,.intraservice.corp,nexus.intraservice.corp" \
    PIP_INDEX_URL="https://nexus.intraservice.corp/repository/PyPI-B3-Group/simple/" \
    PIP_TRUSTED_HOST="nexus.intraservice.corp"

WORKDIR /app

RUN set -eux; \
    if command -v apt-get >/dev/null 2>&1; then \
        apt-get update; \
        apt-get install -y --no-install-recommends ca-certificates; \
        apt-get clean; \
        rm -rf /var/lib/apt/lists/*; \
    elif command -v apk >/dev/null 2>&1; then \
        apk add --no-cache ca-certificates; \
    elif command -v microdnf >/dev/null 2>&1; then \
        microdnf install -y ca-certificates; \
        microdnf clean all; \
    elif command -v dnf >/dev/null 2>&1; then \
        dnf install -y ca-certificates; \
        dnf clean all; \
    fi; \
    update-ca-certificates 2>/dev/null || true

COPY --chown=$APP_USER:$APP_USER requirements.txt ./requirements.txt

ENV PYTHONPATH=/app

RUN pip install --no-cache-dir -r requirements.txt

ENV HTTP_PROXY="" \
    HTTPS_PROXY="" \
    http_proxy="" \
    https_proxy="" \
    NO_PROXY=""

COPY --chown=$APP_USER:$APP_USER . .

USER $APP_USER


CMD ["python", "main.py"]
