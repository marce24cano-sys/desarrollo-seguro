#!/bin/bash

# Script para escaneo automatizado de objetivos
# Uso: ./scan-target.sh <target_url>

if [ $# -eq 0 ]; then
    echo "Uso: $0 <target_url>"
    echo "Ejemplo: $0 http://localhost:3000"
    exit 1
fi

TARGET=$1
RESULTS_DIR="/home/security/results/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$RESULTS_DIR"

echo "🎯 Iniciando escaneo de: $TARGET"
echo "📁 Resultados en: $RESULTS_DIR"

# Nmap - Escaneo de puertos
echo "🔍 Ejecutando escaneo de puertos con Nmap..."
nmap -sV -sC -oN "$RESULTS_DIR/nmap_scan.txt" "$TARGET" 2>/dev/null

# Nikto - Escaneo de vulnerabilidades web
echo "🕷️  Ejecutando escaneo web con Nikto..."
nikto -h "$TARGET" -output "$RESULTS_DIR/nikto_scan.txt" 2>/dev/null

# Gobuster - Enumeración de directorios
echo "📂 Ejecutando enumeración de directorios con Gobuster..."
if [ -f "/home/security/wordlists/SecLists/Discovery/Web-Content/common.txt" ]; then
    gobuster dir -u "$TARGET" -w "/home/security/wordlists/SecLists/Discovery/Web-Content/common.txt" -o "$RESULTS_DIR/gobuster_scan.txt" 2>/dev/null
else
    echo "⚠️  Wordlist no encontrada, saltando Gobuster"
fi

# ZAP - Escaneo automatizado
echo "⚡ Ejecutando escaneo con OWASP ZAP..."
zap-cli quick-scan --self-contained --spider "$TARGET" 2>/dev/null > "$RESULTS_DIR/zap_scan.txt" || echo "⚠️  ZAP CLI no disponible"

echo "✅ Escaneo completado"
echo "📋 Revisa los resultados en: $RESULTS_DIR"
ls -la "$RESULTS_DIR"