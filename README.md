# 🛡️ Laboratorio OWASP Top 10 2021 - ES Consulting

[![Docker](https://img.shields.io/badge/Docker-Compose-blue.svg)](https://docs.docker.com/compose/)
[![OWASP](https://img.shields.io/badge/OWASP-Top%2010%202021-red.svg)](https://owasp.org/Top10/)
[![ES Consulting](https://img.shields.io/badge/ES%20Consulting-Security%20Lab-38BBDD.svg)](#)

## 📋 Descripción

Laboratorio completo de seguridad en aplicaciones web basado en el **OWASP Top 10 2021**. Diseñado por **ES Consulting** para capacitación práctica de programadores durante 10 horas distribuidas en 5 sesiones intensivas.

### 🎯 Objetivos del Laboratorio

- ✅ Identificar y explotar las 10 vulnerabilidades más críticas del OWASP 2021
- ✅ Aprender técnicas de pentesting ético y responsable
- ✅ Implementar controles de seguridad efectivos
- ✅ Desarrollar código más seguro y resiliente
- ✅ Dominar herramientas profesionales de seguridad

## 📖 OWASP Top 10 2021 Cubierto

| # | Vulnerabilidad | Sesión | Aplicaciones | Herramientas |
|---|---|---|---|---|
| **A01** | Broken Access Control | 2 | Juice Shop, DVWA | Burp Suite |
| **A02** | Cryptographic Failures | 3 | DVWA, Juice Shop | Burp Suite, hashcat |
| **A03** | Injection | 2 | DVWA, Juice Shop | SQLMap, Burp Suite |
| **A04** | Insecure Design | 5 | Todas | Threat Modeling |
| **A05** | Security Misconfiguration | 1 | Juice Shop, DVWA | nmap, herramientas |
| **A06** | Vulnerable Components | 4 | Juice Shop | npm audit, análisis |
| **A07** | Authentication Failures | 3 | DVWA, Juice Shop | Burp Suite |
| **A08** | Software Integrity Failures | 4 | API Vulnerable | curl, testing |
| **A09** | Logging Failures | 5 | Todas | Análisis logs |
| **A10** | Server-Side Request Forgery | 5 | API Vulnerable | curl, Burp Suite |

## 🏗️ Arquitectura del Laboratorio

```
┌─────────────────────────────────────────────────────────────┐
│               ES Consulting OWASP Lab Architecture          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Dashboard  │  │   Docs HTML  │  │ Security     │     │
│  │   (Nginx)    │  │   (Nginx)    │  │ Tools Web    │     │
│  │   :8080      │  │   :8083      │  │   :8084      │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Juice Shop   │  │     DVWA     │  │ Vulnerable   │     │
│  │   :3000      │  │    :8081     │  │     API      │     │
│  │              │  │              │  │    :8085     │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│                                                             │
│         Network: owasp-lab (172.20.0.0/16)                 │
│         Todas las aplicaciones interconectadas             │
└─────────────────────────────────────────────────────────────┘
```

## 🚀 Inicio Rápido

### Prerequisitos

- **Docker** 20.10+ y **Docker Compose** 2.0+
- **4GB RAM** mínimo, **8GB** recomendado
- **5GB** de espacio libre en disco
- **Burp Suite Community** instalado localmente (esencial para el curso)

### Instalación y Configuración

1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/estrategiayseguridad/lab-curso-desarrollo-seguro.git
   cd lab-curso-desarrollo-seguro
   ```

2. **Iniciar el laboratorio:**
   ```bash
   # Método principal: Docker Compose
   docker-compose up -d
   ```

3. **Verificar servicios:**
   ```bash
   docker-compose ps
   ```

4. **Acceder al dashboard:**
   - Abrir navegador en: http://localhost:8080

### ⚡ Comandos Útiles

```bash
# Gestión del laboratorio
docker-compose up -d                    # Iniciar laboratorio
docker-compose down                     # Detener laboratorio
docker-compose restart                  # Reiniciar servicios
docker-compose ps                       # Estado de servicios

# Monitoreo
docker-compose logs                     # Ver todos los logs
docker-compose logs juice-shop          # Logs específicos
docker-compose logs -f tools            # Seguir logs en tiempo real

# Acceso a herramientas
docker exec -it owasp-tools bash        # Acceder al contenedor de tools
```

## 🌐 Servicios y Puertos

| Servicio | URL | Puerto | Descripción |
|----------|-----|--------|-------------|
| **Dashboard** | http://localhost:8080 | 8080 | Portal principal del laboratorio ES Consulting |
| **Juice Shop** | http://localhost:3000 | 3000 | Aplicación e-commerce moderna vulnerable |
| **DVWA** | http://localhost:8081 | 8081 | Damn Vulnerable Web Application clásica |
| **Documentación** | http://localhost:8083 | 8083 | Guías HTML de las 5 sesiones |
| **Security Tools** | http://localhost:8084 | 8084 | Interfaz web para SQLMap, nmap, curl |
| **Vulnerable API** | http://localhost:8085 | 8085 | API REST vulnerable para testing |

## 📚 Programa de Capacitación

### 📅 Cronograma (10 horas total)

#### **Sesión 1: Fundamentos de Seguridad Web** (2 horas)
- **Conceptos:** CIA, HTTP, OWASP Top 10 overview
- **Configuración:** Burp Suite, herramientas, laboratorio
- **Práctica:** Análisis de headers, exploración de aplicaciones
- **Herramientas:** Burp Suite, navegador dev tools, nmap
- **Aplicaciones:** Juice Shop, DVWA

#### **Sesión 2: Control de Acceso e Inyección** (2 horas)  
- **OWASP:** A01 - Broken Access Control, A03 - Injection
- **Práctica:** IDOR, privilege escalation, SQL injection manual
- **Herramientas:** Burp Suite, SQLMap, testing manual
- **Aplicaciones:** DVWA, Juice Shop

#### **Sesión 3: Autenticación y Criptografía** (2 horas)
- **OWASP:** A02 - Cryptographic Failures, A07 - Authentication Failures
- **Práctica:** Weak crypto, session attacks, password security
- **Herramientas:** Burp Suite, análisis de tokens
- **Aplicaciones:** DVWA, Juice Shop

#### **Sesión 4: Componentes y Configuraciones** (2 horas)
- **OWASP:** A06 - Vulnerable Components, A08 - Integrity Failures
- **Práctica:** Dependency analysis, configuraciones inseguras
- **Herramientas:** npm audit, análisis de dependencias
- **Aplicaciones:** Juice Shop, Vulnerable API

#### **Sesión 5: Diseño, Logging y SSRF** (2 horas)
- **OWASP:** A04 - Insecure Design, A09 - Logging Failures, A10 - SSRF
- **Práctica:** SSRF exploitation, security logging, threat modeling
- **Herramientas:** Burp Suite, curl, análisis de logs
- **Aplicaciones:** Vulnerable API, Juice Shop

## 🔧 Herramientas Incluidas

### 🛠️ Security Testing Tools

| Herramienta | Propósito | Acceso |
|-------------|-----------|--------|
| **Burp Suite** | Web Security Testing Platform | Instalación local (ESENCIAL) |
| **SQLMap** | SQL Injection Testing | http://localhost:8084 + contenedor |
| **nmap** | Network Discovery | http://localhost:8084 + contenedor |  
| **curl** | HTTP Client Testing | http://localhost:8084 + contenedor |
| **wget** | Web Content Download | Contenedor tools |
| **openssl** | SSL/TLS Certificate Testing | Contenedor tools |
| **Python 3** | Custom Security Scripts | Contenedor tools + pip packages |

### 📊 Vulnerable Applications

| Aplicación | Tecnología | Vulnerabilidades Principales |
|------------|------------|------------------------------|
| **OWASP Juice Shop** | Node.js, Angular | Todas las categorías OWASP Top 10 2021 |
| **DVWA** | PHP, MySQL | SQL injection, XSS, CSRF, File Upload |
| **Vulnerable API** | Node.js, Express | API vulnerabilities, SSRF, injection |

### 🔑 Credenciales por Defecto

```
DVWA:
  Usuario: admin
  Contraseña: password
  
Juice Shop:
  Usuarios dinámicos creados durante el testing
  
Configuración recomendada:
  DVWA Security Level: Low (para iniciar)
```

## 📁 Estructura del Proyecto

```
owasp-lab/
├── docker-compose.yml          # Configuración principal de contenedores
├── README.md                   # Esta documentación
├── QUICK-START.md             # Guía de inicio rápido
├── nginx/                      # Dashboard principal
│   ├── dashboard.html         # Portal del laboratorio ES Consulting
│   ├── nginx.minimal.conf     # Configuración nginx
│   └── assets/                # Logotipo ES Consulting
├── docs/                       # Documentación HTML del curso
│   ├── index.html             # Página principal
│   ├── nginx.conf             # Configuración servidor docs
│   ├── assets/                # Recursos (logos, CSS)
│   └── sesiones/              # Guías detalladas por sesión
│       ├── sesion1-fundamentos.html
│       ├── sesion2-access-injection.html
│       ├── sesion3-*.html     # (próximas sesiones)
│       ├── sesion4-*.html
│       └── sesion5-*.html
├── tools/                      # Contenedor herramientas seguridad
│   ├── Dockerfile.ultra-simple # Imagen ligera con SQLMap, nmap
│   ├── simple-web.py          # Interfaz web para herramientas
│   ├── entrypoint.simple.sh   # Script de inicialización
│   └── scripts/               # Scripts auxiliares
├── vulnerable-api/             # API REST vulnerable personalizada
│   ├── Dockerfile
│   ├── package.json
│   └── server.js              # Servidor Node.js con vulnerabilidades
├── mysql/                      # Base datos para DVWA
│   └── init.sql
├── postgres/                   # Base datos adicional
│   └── init.sql
└── shared/                     # Recursos compartidos
    ├── payloads/              # Payloads de ejemplo
    ├── scripts/               # Scripts de gestión
    ├── wordlists/             # Para testing
    └── results/               # Resultados de tests
```

## 🔍 Ejercicios Prácticos

### 🧪 Ejemplos de Laboratorio

#### SQL Injection en DVWA con SQLMap
```bash
# 1. Usar interfaz web de herramientas
# Abrir: http://localhost:8084

# 2. En la sección SQLMap:
URL: http://dvwa/vulnerabilities/sqli/?id=1&Submit=Submit
Cookies: PHPSESSID=tu_session; security=low
Options: --batch --current-db

# 3. O usar contenedor directamente:
docker exec -it owasp-tools bash
sqlmap -u "http://dvwa/vulnerabilities/sqli/?id=1&Submit=Submit" \
    --cookie="PHPSESSID=YOUR_SESSION; security=low" \
    --batch --dbs
```

#### Reconocimiento con nmap
```bash
# 1. Desde interfaz web: http://localhost:8084
Target: juice-shop
Options: -sV

# 2. O desde contenedor:
docker exec owasp-tools nmap -sV juice-shop
```

#### Testing de API Vulnerable
```bash
# Test de SSRF en API
curl -X POST http://localhost:8085/api/fetch \
  -H "Content-Type: application/json" \
  -d '{"url": "http://internal-service/"}'
```

## 🛡️ Configuración de Burp Suite (ESENCIAL)

### Configuración del Proxy

1. **Configurar proxy en Burp Suite Community:**
   - Proxy → Options → Proxy Listeners
   - Verificar: 127.0.0.1:8080 (puerto por defecto)

2. **Configurar navegador (Firefox recomendado):**
   - Settings → Network Settings → Manual proxy configuration
   - HTTP Proxy: 127.0.0.1, Port: 8080
   - Marcar "Use this proxy server for all protocols"

3. **Instalar certificado CA:**
   - Con proxy configurado, ir a: http://burpsuite
   - Download "CA Certificate"
   - Firefox: Settings → Privacy & Security → Certificates → Import

### Configuración para el Curso

**Scope recomendado:**
- localhost:8080 (Dashboard)
- localhost:3000 (Juice Shop)  
- localhost:8081 (DVWA)
- localhost:8084 (Tools)
- localhost:8085 (Vulnerable API)

## 📈 Monitoreo y Diagnóstico

### Ver Logs de Servicios

```bash
# Logs de todos los servicios
docker-compose logs

# Logs de servicio específico
docker-compose logs juice-shop
docker-compose logs dvwa
docker-compose logs tools

# Seguir logs en tiempo real
docker-compose logs -f tools
```

### Estado del Sistema

```bash
# Estado de contenedores
docker-compose ps

# Uso de recursos
docker stats

# Verificar conectividad
docker exec tools ping juice-shop
```

## 🔧 Solución de Problemas

### Problemas Comunes

#### Puerto Ocupado
```bash
# Identificar proceso usando puerto
lsof -i :8080

# Cambiar puerto en docker-compose.yml o terminar proceso
sudo kill -9 <PID>
```

#### Servicio No Responde
```bash
# Verificar logs del servicio
docker-compose logs <servicio>

# Reiniciar servicio específico
docker-compose restart <servicio>

# Recrear contenedor
docker-compose up -d --force-recreate <servicio>
```

#### Problemas de Memoria
```bash
# Verificar uso de memoria
docker stats

# Limpiar imágenes no utilizadas
docker system prune -a
```

### Comandos de Diagnóstico

```bash
# Verificar conectividad interna
docker exec tools ping juice-shop
docker exec tools nmap -p 3000 juice-shop

# Información del sistema
docker system info
```

## 🔄 Actualización y Mantenimiento

### Actualizar Laboratorio

```bash
# Actualizar imágenes
docker-compose pull
docker-compose build --no-cache
docker-compose up -d
```

### Limpieza Completa

```bash
# Detener y eliminar contenedores
docker-compose down

# Limpiar sistema Docker (cuidado: elimina todo)
docker system prune -a --volumes
```

## 📖 Recursos Adicionales

### Documentación Oficial OWASP

- 📘 [OWASP Top 10 2021](https://owasp.org/Top10/)
- 📘 [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)
- 📘 [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)

### Herramientas de Referencia

- 🔧 [Burp Suite Documentation](https://portswigger.net/burp/documentation)
- 🔧 [SQLMap User Manual](https://github.com/sqlmapproject/sqlmap/wiki)
- 🔧 [Juice Shop Challenge Guide](https://bkimminich.gitbooks.io/pwning-owasp-juice-shop/)

### Plataformas de Práctica Adicionales

- 🎯 [TryHackMe](https://tryhackme.com/)
- 🎯 [HackTheBox](https://www.hackthebox.eu/)
- 🎯 [PortSwigger Web Security Academy](https://portswigger.net/web-security)

## ⚖️ Consideraciones Éticas y Legal

### ⚠️ Uso Responsable

- **Solo para educación:** Este laboratorio está diseñado exclusivamente para propósitos educativos
- **Entorno controlado:** Usar solo en redes aisladas o locales  
- **No atacar sistemas de terceros:** Nunca usar estas técnicas contra sistemas no autorizados
- **Cumplir leyes locales:** Asegurarse de cumplir con todas las leyes y regulaciones aplicables

### 🛡️ Principios del Ethical Hacking

1. **Obtener autorización explícita** antes de cualquier test de penetración
2. **Documentar todos los hallazgos** de manera responsable
3. **Reportar vulnerabilidades** a través de canales apropiados
4. **No causar daño** a sistemas o datos
5. **Mantener confidencialidad** de información sensible

## 📄 Licencia y Disclaimer

### ⚠️ Disclaimer Importante

Este laboratorio contiene aplicaciones **intencionalmente vulnerables** y herramientas de testing de seguridad. Está diseñado exclusivamente para educación en ciberseguridad. 

**ES Consulting** no se responsabiliza por el uso indebido de este material.

**USO BAJO TU PROPIA RESPONSABILIDAD**

---

<div align="center">

### 🎓 Laboratorio OWASP Top 10 2021

**Desarrollado por ES Consulting para capacitación profesional en seguridad**

**🛡️ ¡Aprende, Practica, Protege!**

</div>