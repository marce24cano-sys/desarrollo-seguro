#!/bin/bash

# Script de inicio simplificado para el contenedor de herramientas
echo "🔧 Iniciando contenedor de herramientas OWASP..."

# Iniciar servicio SSH
echo "🔑 Iniciando servicio SSH..."
sudo service ssh start

# Crear enlace simbólico para sqlmap si no existe
if [ ! -L /usr/local/bin/sqlmap ]; then
    ln -s /opt/sqlmap/sqlmap.py /usr/local/bin/sqlmap 2>/dev/null || true
fi

# Mostrar información de herramientas disponibles
echo "📋 Herramientas disponibles:"
echo "  • sqlmap: sqlmap"
echo "  • Nmap: nmap"
echo "  • Nikto: nikto"
echo "  • curl: curl"
echo "  • wget: wget"
echo ""
echo "📁 Directorios:"
echo "  • Scripts: ~/scripts/"
echo "  • Wordlists: ~/wordlists/"
echo "  • Resultados: ~/results/"
echo ""
echo "✅ Contenedor listo para usar"

# Iniciar interfaz web en segundo plano
python3 /home/security/simple-web.py &

echo "🌐 Interfaz web iniciada en puerto 8080"
echo "   Acceso externo: http://localhost:8084"
echo "🔑 SSH habilitado en puerto 22"
echo "   Conexión: ssh security@localhost -p 2222"
echo "   Usuario: security | Password: security"

# Ejecutar comando pasado como argumento o mantener contenedor activo
exec "$@"