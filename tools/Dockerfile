# Dockerfile para herramientas de seguridad OWASP
FROM ubuntu:22.04

# Evitar prompts interactivos durante la instalación
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Metadatos
LABEL maintainer="OWASP Lab"
LABEL description="Contenedor con herramientas de testing de seguridad"
LABEL version="1.0"

# Actualizar sistema e instalar dependencias básicas
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    python3 \
    python3-pip \
    default-jdk \
    nodejs \
    npm \
    unzip \
    net-tools \
    nmap \
    nikto \
    dirb \
    gobuster \
    wfuzz \
    hydra \
    john \
    hashcat \
    sqlite3 \
    postgresql-client \
    mysql-client \
    jq \
    libxml2-utils \
    openssl \
    ca-certificates \
    gnupg \
    software-properties-common \
    xvfb \
    x11vnc \
    fluxbox \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# Instalar OWASP ZAP
RUN wget -q https://github.com/zaproxy/zaproxy/releases/download/v2.14.0/ZAP_2_14_0_unix.sh \
    && chmod +x ZAP_2_14_0_unix.sh \
    && ./ZAP_2_14_0_unix.sh -q \
    && rm ZAP_2_14_0_unix.sh

# Instalar sqlmap
RUN git clone --depth 1 https://github.com/sqlmapproject/sqlmap.git /opt/sqlmap \
    && ln -s /opt/sqlmap/sqlmap.py /usr/local/bin/sqlmap

# Note: Burp Suite Community debe instalarse manualmente en el host
# por licencia y complejidad de instalación automatizada

# Instalar herramientas Python para testing
RUN pip3 install --no-cache-dir \
    requests \
    beautifulsoup4 \
    selenium \
    paramiko \
    pycryptodome \
    jwt \
    urllib3 \
    lxml \
    python-nmap \
    shodan \
    censys \
    dirsearch \
    sublist3r \
    dnsrecon \
    theHarvester

# Instalar NodeJS tools
RUN npm install -g \
    jwt-cli \
    retire \
    eslint-plugin-security

# Crear usuario para las herramientas
RUN useradd -m -s /bin/bash security \
    && echo 'security:security' | chpasswd \
    && usermod -aG sudo security

# Configurar directorio de trabajo
WORKDIR /home/security

# Copiar scripts útiles
COPY scripts/ /home/security/scripts/
RUN chmod +x /home/security/scripts/*.sh

# Crear directorios para resultados
RUN mkdir -p /home/security/{results,wordlists,payloads} \
    && chown -R security:security /home/security

# Descargar wordlists comunes
RUN wget -q https://github.com/danielmiessler/SecLists/archive/master.zip \
    && unzip -q master.zip \
    && mv SecLists-master /home/security/wordlists/SecLists \
    && rm master.zip

# Configurar X11 y VNC para herramientas gráficas
RUN mkdir -p /home/security/.vnc \
    && echo "security" | vncpasswd -f > /home/security/.vnc/passwd \
    && chmod 600 /home/security/.vnc/passwd \
    && chown -R security:security /home/security/.vnc

# Configurar supervisor para servicios
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Script de inicio
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Exponer puertos
EXPOSE 8080

# Variables de entorno
ENV DISPLAY=:1
ENV USER=security
ENV HOME=/home/security

# Cambiar a usuario security
USER security

# Punto de entrada
ENTRYPOINT ["/entrypoint.sh"]
CMD ["supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]