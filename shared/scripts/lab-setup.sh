#!/bin/bash

# OWASP Lab Setup Script
# Script para configurar y verificar el laboratorio OWASP Top 10

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funciones de utilidad
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar prerequisitos
check_prerequisites() {
    log_info "Verificando prerequisitos..."
    
    # Verificar Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker no está instalado. Por favor instala Docker primero."
        exit 1
    fi
    
    # Verificar Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose no está instalado. Por favor instala Docker Compose primero."
        exit 1
    fi
    
    # Verificar que Docker esté corriendo
    if ! docker info &> /dev/null; then
        log_error "Docker no está corriendo. Por favor inicia Docker primero."
        exit 1
    fi
    
    log_success "Todos los prerequisitos están instalados"
}

# Verificar puertos disponibles
check_ports() {
    log_info "Verificando puertos disponibles..."
    
    local ports=(8080 3000 8081 8082 8083 8084 8085 3306 5432)
    local busy_ports=()
    
    for port in "${ports[@]}"; do
        if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
            busy_ports+=($port)
        fi
    done
    
    if [ ${#busy_ports[@]} -ne 0 ]; then
        log_warning "Los siguientes puertos están ocupados: ${busy_ports[*]}"
        log_warning "Detén los servicios que usan estos puertos o modifica docker-compose.yml"
        
        read -p "¿Deseas continuar de todos modos? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        log_success "Todos los puertos están disponibles"
    fi
}

# Construir e iniciar contenedores
start_lab() {
    log_info "Iniciando laboratorio OWASP..."
    
    # Construir imágenes
    log_info "Construyendo imágenes Docker..."
    docker-compose build --no-cache
    
    # Iniciar contenedores
    log_info "Iniciando contenedores..."
    docker-compose up -d
    
    log_success "Laboratorio iniciado en segundo plano"
}

# Verificar estado de los servicios
check_services() {
    log_info "Verificando estado de los servicios..."
    
    # Lista de servicios y sus puertos
    declare -A services=(
        ["dashboard"]="8080"
        ["juice-shop"]="3000"
        ["dvwa"]="8081"
        ["webgoat"]="8082"
        ["docs"]="8083"
        ["tools"]="8084"
        ["vulnerable-api"]="8085"
    )
    
    local all_healthy=true
    
    for service in "${!services[@]}"; do
        local port=${services[$service]}
        
        log_info "Verificando $service en puerto $port..."
        
        # Esperar hasta 60 segundos para que el servicio esté disponible
        local timeout=60
        local count=0
        
        while [ $count -lt $timeout ]; do
            if curl -s -o /dev/null -w "%{http_code}" http://localhost:$port | grep -q "200\|302\|401"; then
                log_success "$service está funcionando ✓"
                break
            fi
            
            sleep 2
            count=$((count + 2))
            
            if [ $count -ge $timeout ]; then
                log_error "$service no responde en puerto $port ✗"
                all_healthy=false
                break
            fi
        done
    done
    
    if [ "$all_healthy" = true ]; then
        log_success "Todos los servicios están funcionando correctamente"
    else
        log_warning "Algunos servicios pueden no estar funcionando correctamente"
        log_info "Usa 'docker-compose logs <servicio>' para ver los logs"
    fi
}

# Mostrar información del laboratorio
show_lab_info() {
    echo ""
    echo "========================================"
    echo "   🛡️  LABORATORIO OWASP TOP 10 2021   "
    echo "========================================"
    echo ""
    echo "📊 Dashboard Principal:"
    echo "   http://localhost:8080"
    echo ""
    echo "🎯 Aplicaciones Vulnerables:"
    echo "   • Juice Shop:     http://localhost:3000"
    echo "   • DVWA:           http://localhost:8081"
    echo "   • WebGoat:        http://localhost:8082/WebGoat"
    echo "   • API Vulnerable: http://localhost:8085"
    echo ""
    echo "🔧 Herramientas:"
    echo "   • ZAP Web UI:     http://localhost:8084"
    echo "   • Documentación:  http://localhost:8083"
    echo ""
    echo "🗄️  Bases de Datos:"
    echo "   • MySQL:          localhost:3306 (user: testuser, pass: testpass)"
    echo "   • PostgreSQL:     localhost:5432 (user: testuser, pass: testpass)"
    echo ""
    echo "📚 Comandos útiles:"
    echo "   • Ver logs:           docker-compose logs [servicio]"
    echo "   • Reiniciar servicio: docker-compose restart [servicio]"
    echo "   • Detener todo:       docker-compose down"
    echo "   • Estado servicios:   docker-compose ps"
    echo ""
    echo "🔒 Credenciales por defecto:"
    echo "   • DVWA: admin/password"
    echo "   • Base datos: testuser/testpass"
    echo ""
    echo "⚠️  ADVERTENCIA: Este laboratorio contiene aplicaciones"
    echo "   intencionalmente vulnerables. Usar solo para aprendizaje."
    echo ""
}

# Verificar configuración de la red
check_network() {
    log_info "Verificando configuración de red..."
    
    if docker network ls | grep -q "owasp-lab"; then
        log_success "Red Docker 'owasp-lab' configurada correctamente"
    else
        log_warning "Red Docker 'owasp-lab' no encontrada"
    fi
}

# Función de limpieza
cleanup_lab() {
    log_info "Limpiando laboratorio..."
    
    # Detener y eliminar contenedores
    docker-compose down -v --remove-orphans
    
    # Eliminar imágenes no utilizadas
    docker image prune -f
    
    # Eliminar volúmenes no utilizados
    docker volume prune -f
    
    log_success "Laboratorio limpiado"
}

# Función de backup
backup_lab() {
    local backup_dir="backup_$(date +%Y%m%d_%H%M%S)"
    
    log_info "Creando backup en directorio: $backup_dir"
    
    mkdir -p "$backup_dir"
    
    # Backup de volúmenes de base de datos
    docker run --rm \
        -v owasp-lab_mysql_data:/source:ro \
        -v "$(pwd)/$backup_dir":/backup \
        alpine tar czf /backup/mysql_data.tar.gz -C /source .
    
    docker run --rm \
        -v owasp-lab_postgres_data:/source:ro \
        -v "$(pwd)/$backup_dir":/backup \
        alpine tar czf /backup/postgres_data.tar.gz -C /source .
    
    # Backup de configuración
    cp -r . "$backup_dir/config"
    
    log_success "Backup completado en: $backup_dir"
}

# Función de actualización
update_lab() {
    log_info "Actualizando laboratorio..."
    
    # Pull latest images
    docker-compose pull
    
    # Rebuild custom images
    docker-compose build --no-cache
    
    # Restart services
    docker-compose up -d
    
    log_success "Laboratorio actualizado"
}

# Función principal
main() {
    local action=${1:-"start"}
    
    case $action in
        "start")
            check_prerequisites
            check_ports
            start_lab
            sleep 10  # Dar tiempo para que los servicios inicien
            check_services
            show_lab_info
            ;;
        "stop")
            log_info "Deteniendo laboratorio..."
            docker-compose down
            log_success "Laboratorio detenido"
            ;;
        "restart")
            log_info "Reiniciando laboratorio..."
            docker-compose restart
            sleep 5
            check_services
            ;;
        "status")
            docker-compose ps
            check_services
            ;;
        "logs")
            local service=${2:-""}
            if [ -n "$service" ]; then
                docker-compose logs -f "$service"
            else
                docker-compose logs
            fi
            ;;
        "cleanup")
            cleanup_lab
            ;;
        "backup")
            backup_lab
            ;;
        "update")
            update_lab
            ;;
        "info")
            show_lab_info
            ;;
        "help"|*)
            echo "Uso: $0 [comando]"
            echo ""
            echo "Comandos disponibles:"
            echo "  start    - Iniciar el laboratorio (por defecto)"
            echo "  stop     - Detener el laboratorio"
            echo "  restart  - Reiniciar el laboratorio"
            echo "  status   - Ver estado de los servicios"
            echo "  logs     - Ver logs (logs [servicio] para servicio específico)"
            echo "  cleanup  - Limpiar contenedores y volúmenes"
            echo "  backup   - Crear backup de datos"
            echo "  update   - Actualizar imágenes y reiniciar"
            echo "  info     - Mostrar información del laboratorio"
            echo "  help     - Mostrar esta ayuda"
            echo ""
            echo "Ejemplos:"
            echo "  $0 start"
            echo "  $0 logs juice-shop"
            echo "  $0 status"
            ;;
    esac
}

# Verificar si se está ejecutando desde el directorio correcto
if [ ! -f "docker-compose.yml" ]; then
    log_error "docker-compose.yml no encontrado. Ejecuta este script desde el directorio del laboratorio."
    exit 1
fi

# Ejecutar función principal
main "$@"