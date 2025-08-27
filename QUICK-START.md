# 🚀 Inicio Rápido - Laboratorio OWASP Top 10 2021

## ✅ Estado del Laboratorio

### 🎉 ¡Laboratorio Listo!

El laboratorio OWASP Top 10 2021 se ha creado exitosamente y está funcionando correctamente.

## 🌐 Servicios Disponibles

| Servicio | URL | Estado | Descripción |
|----------|-----|--------|-------------|
| **Dashboard** | http://localhost:8080 | ✅ Activo | Portal principal del laboratorio |
| **Juice Shop** | http://localhost:3000 | ✅ Activo | Aplicación e-commerce vulnerable |
| **DVWA** | http://localhost:8081 | ✅ Activo | Damn Vulnerable Web Application |
| **Documentación** | http://localhost:8083 | ✅ Activo | Guías de las 5 sesiones |

## 🔧 Herramientas Incluidas

El contenedor `owasp-tools` incluye:
- **sqlmap** - Testing de SQL injection
- **nmap** - Network scanning
- **curl/wget** - HTTP clients
- **Python 3** con requests y urllib3
- **Wordlists básicas** para testing

## 📚 Programa de Capacitación

### 📅 5 Sesiones - 12 Horas Total

1. **Sesión 1 (2.5h):** Control de Acceso y Configuración
   - A01:2021 – Broken Access Control
   - A05:2021 – Security Misconfiguration

2. **Sesión 2 (2.5h):** Injection Attacks
   - A03:2021 – Injection (SQL, NoSQL, Command)

3. **Sesión 3 (2.5h):** Autenticación y Criptografía
   - A02:2021 – Cryptographic Failures
   - A07:2021 – Authentication Failures

4. **Sesión 4 (2.5h):** Componentes y Configuración
   - A06:2021 – Vulnerable Components
   - A08:2021 – Software Integrity Failures

5. **Sesión 5 (2h):** Logging, SSRF y Diseño
   - A04:2021 – Insecure Design
   - A09:2021 – Logging Failures
   - A10:2021 – Server-Side Request Forgery

## 🎯 Primeros Pasos

### 1. Acceder al Dashboard
```bash
# Abrir en navegador
open http://localhost:8080
```

### 2. Probar Juice Shop
```bash
# Acceder a la aplicación vulnerable más popular
open http://localhost:3000
```

### 3. Configurar Burp Suite (Recomendado)
- Instalar Burp Suite Community localmente
- Configurar proxy en 127.0.0.1:8080
- Configurar navegador para usar el proxy

### 4. Acceder a Documentación
```bash
# Ver guías completas de cada sesión
open http://localhost:8083
```

## 🔨 Comandos Útiles

```bash
# Ver estado de contenedores
docker-compose -f docker-compose.minimal.yml ps

# Ver logs de un servicio
docker-compose -f docker-compose.minimal.yml logs juice-shop

# Acceder al contenedor de herramientas
docker exec -it owasp-tools bash

# Detener laboratorio
docker-compose -f docker-compose.minimal.yml down

# Reiniciar laboratorio
docker-compose -f docker-compose.minimal.yml restart
```

## 🧪 Ejemplos de Testing

### SQL Injection con sqlmap
```bash
# Conectar al contenedor tools
docker exec -it owasp-tools bash

# Test básico en DVWA
sqlmap -u "http://dvwa/vulnerabilities/sqli/?id=1&Submit=Submit" \
    --cookie="PHPSESSID=YOUR_SESSION; security=low" \
    --batch --dbs
```

### Nmap Scanning
```bash
# Escanear servicios internos
docker exec owasp-tools nmap -sV juice-shop
docker exec owasp-tools nmap -sV dvwa
```

### Testing con curl
```bash
# Test básico de acceso
docker exec owasp-tools curl -I http://juice-shop:3000
docker exec owasp-tools curl -I http://dvwa
```

## 🔐 Credenciales por Defecto

```
DVWA:
  Usuario: admin
  Contraseña: password
  
Configuración recomendada: Low Security (para comenzar)
```

## 📖 Recursos de Aprendizaje

### Documentación Incluida
- **Guías por sesión:** http://localhost:8083/sesiones/
- **Payloads de ejemplo:** `/shared/payloads/`
- **Scripts de testing:** `/shared/scripts/`

### Referencias Externas
- [OWASP Top 10 2021](https://owasp.org/Top10/)
- [Juice Shop Challenges](https://bkimminich.gitbooks.io/pwning-owasp-juice-shop/)
- [DVWA Documentation](http://www.dvwa.co.uk/)

## ⚠️ Consideraciones Importantes

### Seguridad
- **Solo para educación:** Este laboratorio contiene vulnerabilidades intencionales
- **Red aislada:** Usar solo en redes locales o aisladas
- **No usar en producción:** Nunca desplegar en entornos productivos

### Rendimiento
- **RAM requerida:** Mínimo 4GB, recomendado 8GB
- **Espacio en disco:** ~2GB para imágenes Docker
- **CPU:** Moderado uso durante scanning

## 🆘 Solución de Problemas

### Servicios No Responden
```bash
# Verificar estado
docker-compose -f docker-compose.minimal.yml ps

# Reiniciar servicios
docker-compose -f docker-compose.minimal.yml restart

# Ver logs específicos
docker-compose -f docker-compose.minimal.yml logs [servicio]
```

### Puertos Ocupados
```bash
# Verificar qué usa el puerto
lsof -i :8080

# Cambiar puertos en docker-compose.minimal.yml si necesario
```

### Problemas de Memoria
```bash
# Limpiar contenedores no utilizados
docker system prune

# Verificar uso de memoria
docker stats
```

## 🎓 ¡Comienza tu Capacitación!

1. **Abre el dashboard:** http://localhost:8080
2. **Revisa la documentación:** http://localhost:8083
3. **Inicia con Sesión 1:** Control de Acceso
4. **Practica responsablemente**

---

**🛡️ ¡Bienvenido al mundo de la seguridad en aplicaciones web!**

*¿Preguntas? Consulta la documentación completa en `/README.md`*