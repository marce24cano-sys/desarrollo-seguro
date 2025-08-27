#!/bin/bash

# Script de inicio simplificado para el contenedor de herramientas
echo "🔧 Iniciando contenedor de herramientas OWASP..."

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

# Ejecutar comando pasado como argumento o mantener contenedor activo
exec "$@"