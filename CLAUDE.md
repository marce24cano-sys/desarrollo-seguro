# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an **OWASP Top 10 2021 Security Laboratory** developed by ES Consulting for practical cybersecurity training. The lab provides a comprehensive Docker-based environment with vulnerable applications and security testing tools for educational purposes.

## Architecture

The lab consists of 6 main Docker containers orchestrated via `docker-compose.yml`:

- **Dashboard** (nginx:8080) - Main portal with ES Consulting branding
- **OWASP Juice Shop** (juice-shop:3000) - Modern vulnerable web application
- **DVWA** (dvwa:8081) - Classic vulnerable PHP application  
- **Documentation** (nginx:8083) - HTML guides for 5 training sessions
- **Security Tools** (owasp-tools:8084) - Web interface for SQLMap, nmap, curl
- **Vulnerable API** (vulnerable-api:8085) - Custom Node.js API with intentional vulnerabilities

All containers are connected via the `owasp-lab` Docker network (172.20.0.0/16).

## Key Commands

### Laboratory Management
```bash
# Start the lab
docker-compose up -d

# Stop the lab  
docker-compose down

# View service status
docker-compose ps

# View logs
docker-compose logs [service-name]

# Access tools container
docker exec -it owasp-tools bash
```

### Development
```bash
# Rebuild specific service after changes
docker-compose build [service-name]

# Force recreate container
docker-compose up -d --force-recreate [service-name]

# Update all images
docker-compose pull
```

## Important File Locations

### Configuration Files
- `docker-compose.yml` - Main orchestration configuration
- `nginx/dashboard.html` - Main dashboard portal
- `nginx/nginx.minimal.conf` - Nginx configuration for dashboard
- `docs/nginx.conf` - Nginx configuration for documentation server

### Security Tools Interface
- `tools/simple-web.py` - Python Flask-like web interface for security tools
- `tools/Dockerfile.ultra-simple` - Lightweight container with SQLMap, nmap, curl, wget, openssl
- `tools/entrypoint.simple.sh` - Container initialization script

#### Available Tools in Container:
- **SQLMap** - SQL injection testing (via web interface and CLI)
- **nmap** - Network discovery and port scanning
- **curl/wget** - HTTP clients for API testing  
- **openssl** - SSL/TLS certificate analysis
- **Python 3** - With requests, urllib3 packages for custom scripts
- **Database clients** - postgresql-client, mysql-client for DB access

### Documentation
- `docs/index.html` - Main documentation portal
- `docs/sesiones/sesion1-fundamentos.html` - Session 1 guide (complete with interactive hints)
- `docs/sesiones/sesion2-access-injection.html` - Session 2 guide (complete with interactive hints)
- Sessions 3, 4, 5 guides - To be created following same detailed format

### Vulnerable Applications
- `vulnerable-api/server.js` - Custom Node.js API with SSRF, injection vulnerabilities
- `vulnerable-api/package.json` - API dependencies and configuration

## ES Consulting Branding

The lab uses consistent ES Consulting branding across all interfaces:
- **Colors**: #18203B (dark blue), #124D85 (medium blue), #38BBDD (light blue), #A2A3A4 (gray)
- **Logo**: `Logotipo_ES-03.png` present in multiple directories
- **Styling**: Consistent gradient backgrounds and ES Consulting color scheme

## Session Structure

The training program consists of 5 sessions (10 hours total):

1. **Session 1 (2h)**: Web Security Fundamentals + Burp Suite setup
2. **Session 2 (2h)**: Access Control (A01) + Injection (A03) 
3. **Session 3 (2h)**: Crypto Failures (A02) + Auth Failures (A07)
4. **Session 4 (2h)**: Vulnerable Components (A06) + Integrity Failures (A08)
5. **Session 5 (2h)**: Insecure Design (A04) + Logging (A09) + SSRF (A10)

## Development Guidelines

### When Creating New Session Content
- Follow the detailed format established in Session 1 and Session 2
- Include step-by-step exercises with numbered procedures
- Add interactive HINT sections with JavaScript toggles
- Maintain ES Consulting branding and color scheme
- Include practical examples with expected outputs
- Integrate Burp Suite Community Edition workflows

### When Modifying Security Tools Interface
- The tools interface uses simple text icons (N, S, C) instead of emoji to avoid encoding issues
- Maintain ES Consulting branding throughout
- All tools should be accessible via both web interface and direct container access

### When Working with Docker Configuration
- The lab uses a single `docker-compose.yml` file (not multiple variants)
- Network is configured as `owasp-lab` with subnet 172.20.0.0/16
- All services should restart automatically unless stopped
- Tools container should remain accessible via SSH/bash for command-line access

## Testing and Quality Assurance

### Before Committing Changes
- Test all URLs are accessible: localhost:8080, :3000, :8081, :8083, :8084, :8085
- Verify ES Consulting branding is consistent across all interfaces
- Ensure interactive elements (JavaScript toggles, forms) work correctly
- Test Docker containers start and communicate properly
- Validate that security tools interface works both via web and CLI

### Common Issues to Watch For
- Emoji encoding problems (use text symbols instead)
- Missing ES Consulting logos or branding
- Broken internal Docker network communication
- Missing interactive functionality in session guides
- Port conflicts with existing services

## Security Considerations

This is an **intentionally vulnerable** laboratory environment:
- **NEVER deploy to production environments**
- Applications contain deliberate security flaws for educational purposes
- All testing should be contained within the Docker network
- Tools and techniques are for authorized educational use only

## Educational Purpose

The lab is designed for cybersecurity training with a focus on:
- Practical hands-on learning with real vulnerable applications
- Professional security testing methodology using Burp Suite
- Step-by-step guidance with detailed explanations and hints
- Integration of manual testing with automated tools
- Responsible disclosure and ethical hacking principles