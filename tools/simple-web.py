#!/usr/bin/env python3
"""
Simple web interface for OWASP tools
"""

import subprocess
import os
from http.server import HTTPServer, BaseHTTPRequestHandler
import urllib.parse
import json

class ToolsHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/' or self.path == '/index.html':
            self.send_response(200)
            self.send_header('Content-type', 'text/html')
            self.end_headers()
            
            html = """
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>OWASP Security Tools Interface - ES Consulting</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #18203B 0%, #124D85 50%, #38BBDD 100%);
            min-height: 100vh;
            color: #333;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .header {
            text-align: center;
            color: white;
            margin-bottom: 30px;
            background: rgba(255, 255, 255, 0.1);
            padding: 25px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
        }
        
        .logo-section {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 20px;
            margin-bottom: 15px;
        }
        
        .logo-section img {
            height: 50px;
            width: auto;
        }
        
        .header h1 {
            font-size: 2.2rem;
            margin: 0;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        
        .brand-tag {
            background: rgba(255,255,255,0.15);
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 1rem;
            font-weight: 600;
            margin-bottom: 15px;
            display: inline-block;
        }
        
        .nav-link {
            display: inline-block;
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            padding: 8px 16px;
            border: 2px solid rgba(255,255,255,0.3);
            border-radius: 20px;
            transition: all 0.3s ease;
            margin-top: 15px;
        }
        
        .nav-link:hover {
            background: rgba(255,255,255,0.2);
            border-color: rgba(255,255,255,0.6);
        }
        
        .warning {
            background: rgba(255, 193, 7, 0.15);
            border: 2px solid #ffc107;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
            color: white;
            text-align: center;
            font-weight: 600;
        }
        
        .tools-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 25px;
            margin-bottom: 30px;
        }
        
        .tool-card {
            background: white;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 10px 25px rgba(24, 32, 59, 0.2);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border-left: 4px solid #124D85;
        }
        
        .tool-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(24, 32, 59, 0.25);
            border-left-color: #38BBDD;
        }
        
        .tool-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #124D85, #38BBDD);
        }
        
        .tool-title {
            color: #18203B;
            font-size: 1.4rem;
            font-weight: 600;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .tool-icon {
            width: 24px;
            height: 24px;
            background: linear-gradient(45deg, #124D85, #38BBDD);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            font-size: 12px;
        }
        
        .form-group {
            margin: 15px 0;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #18203B;
        }
        
        .form-group input,
        .form-group textarea,
        .form-group select {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #ecf0f1;
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group textarea:focus,
        .form-group select:focus {
            outline: none;
            border-color: #38BBDD;
            box-shadow: 0 0 0 3px rgba(56, 187, 221, 0.1);
        }
        
        .btn-primary {
            background: linear-gradient(45deg, #124D85, #38BBDD);
            color: white;
            padding: 12px 25px;
            border: none;
            border-radius: 25px;
            font-weight: 600;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
            width: 100%;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(24, 32, 59, 0.4);
            background: linear-gradient(45deg, #18203B, #124D85);
        }
        
        .tools-info {
            background: white;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 10px 25px rgba(24, 32, 59, 0.2);
            margin-top: 30px;
        }
        
        .tools-info h3 {
            color: #18203B;
            margin-bottom: 20px;
            font-size: 1.3rem;
        }
        
        .tools-list {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 15px;
        }
        
        .tool-item {
            padding: 15px;
            background: rgba(56, 187, 221, 0.1);
            border-radius: 8px;
            border-left: 3px solid #38BBDD;
        }
        
        .tool-item strong {
            color: #18203B;
        }
        
        .tool-item p {
            margin: 5px 0 0 0;
            color: #7f8c8d;
            font-size: 0.9rem;
            line-height: 1.4;
        }
        
        @media (max-width: 768px) {
            .tools-grid {
                grid-template-columns: 1fr;
            }
            
            .container {
                padding: 15px;
            }
            
            .header h1 {
                font-size: 1.8rem;
            }
            
            .logo-section {
                flex-direction: column;
                gap: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="brand-tag">ES Consulting | Security Training Lab</div>
            <div class="logo-section">
                <img src="/assets/Logotipo_ES-03.png" alt="ES Consulting" onerror="this.style.display='none'">
                <h1>OWASP Security Tools Interface</h1>
            </div>
            <p style="margin: 10px 0; opacity: 0.9;">SQLMap • nmap • curl • wget • openssl • Python 3</p>
            <a href="http://localhost:8080" class="nav-link">Volver al Dashboard</a>
        </div>
        
        <div class="warning">
            ADVERTENCIA: Estas herramientas son exclusivamente para fines educativos.<br>
            Úsalas únicamente en sistemas propios o con autorización explícita para testing.
        </div>

        <div class="tools-grid">
            <div class="tool-card">
                <div class="tool-title">
                    <div class="tool-icon">N</div>
                    Nmap - Network Scanner
                </div>
                <form action="/run-tool" method="post">
                    <input type="hidden" name="tool" value="nmap">
                    <div class="form-group">
                        <label>Target (IP o hostname):</label>
                        <input type="text" name="target" placeholder="scanme.nmap.org" value="juice-shop">
                    </div>
                    <div class="form-group">
                        <label>Opciones:</label>
                        <input type="text" name="options" placeholder="-sV -sC" value="-sV">
                    </div>
                    <button type="submit" class="btn-primary">Ejecutar Escaneo Nmap</button>
                </form>
            </div>

            <div class="tool-card">
                <div class="tool-title">
                    <div class="tool-icon">S</div>
                    SQLMap - SQL Injection Testing
                </div>
                <form action="/run-tool" method="post">
                    <input type="hidden" name="tool" value="sqlmap">
                    <div class="form-group">
                        <label>URL Objetivo:</label>
                        <input type="text" name="url" placeholder="http://target.com/page.php?id=1" value="http://dvwa/vulnerabilities/sqli/?id=1&Submit=Submit">
                    </div>
                    <div class="form-group">
                        <label>Cookies (opcional):</label>
                        <input type="text" name="cookies" placeholder="PHPSESSID=abc123; security=low">
                    </div>
                    <div class="form-group">
                        <label>Opciones:</label>
                        <input type="text" name="options" placeholder="--batch --dbs" value="--batch --current-db">
                    </div>
                    <button type="submit" class="btn-primary">Ejecutar SQLMap</button>
                </form>
            </div>

            <div class="tool-card">
                <div class="tool-title">
                    <div class="tool-icon">C</div>
                    cURL - HTTP Client
                </div>
                <form action="/run-tool" method="post">
                    <input type="hidden" name="tool" value="curl">
                    <div class="form-group">
                        <label>URL:</label>
                        <input type="text" name="url" placeholder="http://example.com" value="http://vulnerable-api:3000/">
                    </div>
                    <div class="form-group">
                        <label>Método:</label>
                        <select name="method">
                            <option value="GET">GET</option>
                            <option value="POST">POST</option>
                            <option value="PUT">PUT</option>
                            <option value="DELETE">DELETE</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Headers (una por línea):</label>
                        <textarea name="headers" rows="3" placeholder="Content-Type: application/json"></textarea>
                    </div>
                    <div class="form-group">
                        <label>Body (para POST/PUT):</label>
                        <textarea name="body" rows="3" placeholder='{"key": "value"}'></textarea>
                    </div>
                    <button type="submit" class="btn-primary">Enviar Request</button>
                </form>
            </div>
        </div>

        <div class="tools-info">
            <h3>Herramientas Disponibles</h3>
            <div class="tools-list">
                <div class="tool-item">
                    <strong>nmap</strong>
                    <p>Descubrimiento de red y auditoría de seguridad</p>
                </div>
                <div class="tool-item">
                    <strong>sqlmap</strong>
                    <p>Testing automático de inyección SQL</p>
                </div>
                <div class="tool-item">
                    <strong>curl</strong>
                    <p>Cliente HTTP para testing de APIs</p>
                </div>
                <div class="tool-item">
                    <strong>wget</strong>
                    <p>Descarga de contenido web</p>
                </div>
                <div class="tool-item">
                    <strong>Python 3</strong>
                    <p>Para scripts personalizados de testing</p>
                </div>
                <div class="tool-item">
                    <strong>Herramientas SSL</strong>
                    <p>openssl para testing de certificados</p>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
            """
            self.wfile.write(html.encode())
            
        elif self.path == '/status':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            status = {
                "status": "active",
                "tools": ["nmap", "sqlmap", "curl", "wget", "python3"],
                "message": "OWASP Tools Interface is running"
            }
            self.wfile.write(json.dumps(status).encode())
            
        elif self.path == '/assets/Logotipo_ES-03.png' or self.path == '/Logotipo_ES-03.png':
            try:
                # Try to serve the logo file
                logo_path = '/home/security/Logotipo_ES-03.png'
                with open(logo_path, 'rb') as f:
                    logo_data = f.read()
                self.send_response(200)
                self.send_header('Content-type', 'image/png')
                self.end_headers()
                self.wfile.write(logo_data)
            except FileNotFoundError:
                self.send_response(404)
                self.end_headers()
                self.wfile.write(b'Logo not found')
            
        else:
            self.send_response(404)
            self.end_headers()
            self.wfile.write(b'Not Found')

    def do_POST(self):
        if self.path == '/run-tool':
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            form_data = urllib.parse.parse_qs(post_data.decode())
            
            self.send_response(200)
            self.send_header('Content-type', 'text/html')
            self.end_headers()
            
            # Extract form data
            tool = form_data.get('tool', [''])[0]
            
            try:
                if tool == 'nmap':
                    target = form_data.get('target', [''])[0]
                    options = form_data.get('options', [''])[0]
                    if target:
                        cmd = f"nmap {options} {target}"
                        result = subprocess.run(cmd.split(), capture_output=True, text=True, timeout=30)
                        output = result.stdout + result.stderr
                    else:
                        output = "Error: Target is required"
                        
                elif tool == 'sqlmap':
                    url = form_data.get('url', [''])[0]
                    cookies = form_data.get('cookies', [''])[0]
                    options = form_data.get('options', [''])[0]
                    if url:
                        cmd = f"sqlmap -u '{url}'"
                        if cookies:
                            cmd += f" --cookie '{cookies}'"
                        cmd += f" {options}"
                        result = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=60)
                        output = result.stdout + result.stderr
                    else:
                        output = "Error: URL is required"
                        
                elif tool == 'curl':
                    url = form_data.get('url', [''])[0]
                    method = form_data.get('method', ['GET'])[0]
                    headers = form_data.get('headers', [''])[0]
                    body = form_data.get('body', [''])[0]
                    
                    if url:
                        cmd = f"curl -X {method} -i"
                        if headers:
                            for header in headers.split('\n'):
                                if header.strip():
                                    cmd += f" -H '{header.strip()}'"
                        if body and method in ['POST', 'PUT']:
                            cmd += f" -d '{body}'"
                        cmd += f" '{url}'"
                        result = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=30)
                        output = result.stdout + result.stderr
                    else:
                        output = "Error: URL is required"
                else:
                    output = "Error: Unknown tool"
                    
            except subprocess.TimeoutExpired:
                output = "Error: Command timed out"
            except Exception as e:
                output = f"Error: {str(e)}"
            
            html = f"""
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tool Output: {tool} - ES Consulting</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        
        body {{
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #18203B 0%, #124D85 50%, #38BBDD 100%);
            min-height: 100vh;
            color: #333;
        }}
        
        .container {{
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }}
        
        .header {{
            text-align: center;
            color: white;
            margin-bottom: 30px;
            background: rgba(255, 255, 255, 0.1);
            padding: 25px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
        }}
        
        .brand-tag {{
            background: rgba(255,255,255,0.15);
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 1rem;
            font-weight: 600;
            margin-bottom: 15px;
            display: inline-block;
        }}
        
        .header h1 {{
            font-size: 2rem;
            margin: 0;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }}
        
        .output-card {{
            background: white;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 10px 25px rgba(24, 32, 59, 0.2);
            border-left: 4px solid #124D85;
            margin-bottom: 20px;
        }}
        
        .output-card::before {{
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #124D85, #38BBDD);
        }}
        
        .output {{
            background: #1a1a1a;
            color: #f8f8f2;
            padding: 20px;
            border-radius: 8px;
            white-space: pre-wrap;
            font-family: 'Consolas', 'Monaco', 'Courier New', monospace;
            font-size: 13px;
            line-height: 1.4;
            max-height: 600px;
            overflow-y: auto;
            border: 1px solid #333;
        }}
        
        .nav-link {{
            display: inline-block;
            background: linear-gradient(45deg, #124D85, #38BBDD);
            color: white;
            padding: 12px 25px;
            text-decoration: none;
            border-radius: 25px;
            font-weight: 600;
            margin: 15px 10px 0 0;
            transition: all 0.3s ease;
        }}
        
        .nav-link:hover {{
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(24, 32, 59, 0.4);
            background: linear-gradient(45deg, #18203B, #124D85);
        }}
        
        .nav-link.secondary {{
            background: linear-gradient(45deg, #A2A3A4, #18203B);
        }}
        
        .tool-info {{
            background: rgba(56, 187, 221, 0.1);
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 3px solid #38BBDD;
        }}
        
        .tool-info h3 {{
            color: #18203B;
            margin-bottom: 10px;
            font-size: 1.2rem;
        }}
        
        .tool-info p {{
            color: #7f8c8d;
            margin: 0;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="brand-tag">ES Consulting | Security Training Lab</div>
            <h1>Resultado: {tool}</h1>
            <p style="margin: 10px 0; opacity: 0.9;">Resultado de Herramienta de Seguridad</p>
        </div>
        
        <div class="output-card">
            <div class="tool-info">
                <h3>Herramienta Ejecutada: {tool}</h3>
                <p>El siguiente output fue generado por la herramienta seleccionada</p>
            </div>
            <div class="output">{output}</div>
            <div style="margin-top: 20px;">
                <a href="/" class="nav-link">Volver a Herramientas</a>
                <a href="http://localhost:8080" class="nav-link secondary">Dashboard Principal</a>
            </div>
        </div>
    </div>
</body>
</html>
            """
            self.wfile.write(html.encode())

if __name__ == '__main__':
    server = HTTPServer(('0.0.0.0', 8080), ToolsHandler)
    print(">> OWASP Tools Web Interface running on port 8080")
    print(">> Access at: http://localhost:8084")
    server.serve_forever()