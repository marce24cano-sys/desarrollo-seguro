const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { execSync } = require('child_process');
const fs = require('fs');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Vulnerable data store
let users = [
    { id: 1, username: 'admin', password: 'admin123', role: 'admin', email: 'admin@vulnerable-api.com' },
    { id: 2, username: 'user1', password: 'password', role: 'user', email: 'user1@vulnerable-api.com' },
    { id: 3, username: 'user2', password: '123456', role: 'user', email: 'user2@vulnerable-api.com' }
];

let sessions = {};

// ===================================
// VULNERABLE ENDPOINTS
// ===================================

// Root endpoint
app.get('/', (req, res) => {
    res.json({
        message: 'Vulnerable API for OWASP Training',
        version: '1.0.0',
        endpoints: [
            'GET /api/users - List users (IDOR vulnerable)',
            'POST /api/login - Login (Weak auth)',
            'POST /api/search - Search (SQL injection simulation)',
            'POST /api/upload - File upload (Path traversal)',
            'GET /api/file - File read (Path traversal)',
            'POST /api/ping - Network ping (Command injection)',
            'POST /api/fetch - URL fetch (SSRF)',
            'GET /api/debug - Debug info (Information disclosure)'
        ]
    });
});

// 1. IDOR - Insecure Direct Object Reference
app.get('/api/users', (req, res) => {
    const userId = req.query.id;
    
    if (userId) {
        // Vulnerable: No access control
        const user = users.find(u => u.id == userId);
        if (user) {
            res.json(user);
        } else {
            res.status(404).json({ error: 'User not found' });
        }
    } else {
        // List all users (also vulnerable)
        res.json(users);
    }
});

// 2. Weak Authentication
app.post('/api/login', (req, res) => {
    const { username, password } = req.body;
    
    // Vulnerable: Simple string comparison, no rate limiting
    const user = users.find(u => u.username === username && u.password === password);
    
    if (user) {
        // Vulnerable: Predictable session token
        const sessionToken = `session_${user.id}_${Date.now()}`;
        sessions[sessionToken] = user;
        
        res.json({
            success: true,
            token: sessionToken,
            user: {
                id: user.id,
                username: user.username,
                role: user.role
            }
        });
    } else {
        res.status(401).json({ error: 'Invalid credentials' });
    }
});

// 3. SQL Injection Simulation
app.post('/api/search', (req, res) => {
    const { query } = req.body;
    
    // Vulnerable: SQL injection simulation
    if (query && query.includes("'")) {
        res.json({
            error: 'SQL Error: You have an error in your SQL syntax',
            query: `SELECT * FROM users WHERE name LIKE '%${query}%'`,
            vulnerable: true,
            message: 'This endpoint is vulnerable to SQL injection'
        });
    } else {
        const results = users.filter(u => 
            u.username.toLowerCase().includes((query || '').toLowerCase())
        );
        res.json({ results });
    }
});

// 4. Path Traversal - File Upload
app.post('/api/upload', (req, res) => {
    const { filename, content } = req.body;
    
    if (!filename || !content) {
        return res.status(400).json({ error: 'filename and content required' });
    }
    
    try {
        // Vulnerable: No path sanitization
        const filePath = `/tmp/${filename}`;
        fs.writeFileSync(filePath, content);
        
        res.json({
            success: true,
            message: 'File uploaded successfully',
            path: filePath,
            warning: 'This endpoint is vulnerable to path traversal'
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// 5. Path Traversal - File Read
app.get('/api/file', (req, res) => {
    const { path } = req.query;
    
    if (!path) {
        return res.status(400).json({ error: 'path parameter required' });
    }
    
    try {
        // Vulnerable: No path sanitization
        const content = fs.readFileSync(path, 'utf8');
        res.json({
            success: true,
            content: content,
            path: path,
            warning: 'This endpoint is vulnerable to path traversal'
        });
    } catch (error) {
        res.status(404).json({ 
            error: 'File not found or access denied',
            path: path,
            message: error.message
        });
    }
});

// 6. Command Injection
app.post('/api/ping', (req, res) => {
    const { host } = req.body;
    
    if (!host) {
        return res.status(400).json({ error: 'host parameter required' });
    }
    
    try {
        // Vulnerable: Command injection
        const command = `ping -c 1 ${host}`;
        const output = execSync(command, { encoding: 'utf8', timeout: 5000 });
        
        res.json({
            success: true,
            command: command,
            output: output,
            warning: 'This endpoint is vulnerable to command injection'
        });
    } catch (error) {
        res.status(500).json({ 
            error: 'Command execution failed',
            command: `ping -c 1 ${host}`,
            message: error.message
        });
    }
});

// 7. SSRF - Server-Side Request Forgery
app.post('/api/fetch', (req, res) => {
    const { url } = req.body;
    
    if (!url) {
        return res.status(400).json({ error: 'url parameter required' });
    }
    
    // Vulnerable: No URL validation
    const http = require('http');
    const https = require('https');
    
    const client = url.startsWith('https:') ? https : http;
    
    try {
        const request = client.get(url, (response) => {
            let data = '';
            
            response.on('data', (chunk) => {
                data += chunk;
            });
            
            response.on('end', () => {
                res.json({
                    success: true,
                    url: url,
                    status: response.statusCode,
                    headers: response.headers,
                    data: data.substring(0, 1000), // Limit response size
                    warning: 'This endpoint is vulnerable to SSRF'
                });
            });
        });
        
        request.on('error', (error) => {
            res.status(500).json({
                error: 'Request failed',
                url: url,
                message: error.message
            });
        });
        
        request.setTimeout(5000, () => {
            request.destroy();
            res.status(408).json({ error: 'Request timeout' });
        });
        
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// 8. Information Disclosure
app.get('/api/debug', (req, res) => {
    res.json({
        environment: process.env,
        version: process.version,
        platform: process.platform,
        memory: process.memoryUsage(),
        uptime: process.uptime(),
        pid: process.pid,
        cwd: process.cwd(),
        users: users, // Sensitive data exposure
        sessions: Object.keys(sessions),
        warning: 'This endpoint exposes sensitive information'
    });
});

// 9. Broken Access Control
app.get('/api/admin', (req, res) => {
    const token = req.headers.authorization;
    
    // Vulnerable: Weak authorization check
    if (token && token.includes('admin')) {
        res.json({
            message: 'Admin panel access granted',
            sensitive_data: {
                database_password: 'super_secret_123',
                api_keys: ['sk_live_123abc', 'sk_test_456def'],
                internal_urls: ['http://internal-service:8080', 'http://database:5432']
            },
            warning: 'Weak access control implementation'
        });
    } else {
        res.status(403).json({ error: 'Access denied' });
    }
});

// Error handler
app.use((error, req, res, next) => {
    res.status(500).json({
        error: 'Internal server error',
        message: error.message,
        stack: error.stack // Information disclosure
    });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚨 Vulnerable API server running on port ${PORT}`);
    console.log(`⚠️  This API contains intentional vulnerabilities for training purposes`);
    console.log(`📍 Access at: http://localhost:${PORT}`);
});