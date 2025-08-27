-- OWASP Lab PostgreSQL Initialization Script
-- Este script crea bases de datos y datos vulnerables para práctica de seguridad

-- Configuración inicial
SET client_encoding = 'UTF8';

-- ===================================
-- Extensiones necesarias
-- ===================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ===================================
-- Base de datos y esquemas
-- ===================================

-- Crear esquema para vulnerabilidades
CREATE SCHEMA IF NOT EXISTS vuln_lab;
SET search_path TO vuln_lab, public;

-- ===================================
-- Tabla de usuarios (vulnerable)
-- ===================================

DROP TABLE IF EXISTS users CASCADE;
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'user' CHECK (role IN ('user', 'admin', 'moderator')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE,
    reset_token VARCHAR(255) NULL,
    secret_question VARCHAR(255) NULL,
    secret_answer VARCHAR(255) NULL,
    profile_data JSONB NULL,
    api_key VARCHAR(64) NULL
);

-- Insertar usuarios vulnerables (passwords en MD5 - ¡vulnerable!)
INSERT INTO users (username, email, password, role, secret_question, secret_answer, profile_data, api_key) VALUES
('admin', 'admin@owasp-lab.com', '5d41402abc4b2a76b9719d911017c592', 'admin', 'What is your favorite pet?', 'dog', 
 '{"preferences": {"theme": "dark", "notifications": true}, "sensitive_data": "admin_secret_key_12345"}', 'admin_api_key_123456'),
('postgres_user', 'postgres@example.com', '098f6bcd4621d373cade4e832627b4f6', 'user', 'What city were you born in?', 'madrid',
 '{"preferences": {"theme": "light"}, "credit_card": "4111-1111-1111-1111"}', 'user_api_key_789012'),
('alice_pg', 'alice.pg@example.com', '5d41402abc4b2a76b9719d911017c592', 'moderator', 'What is your mothers maiden name?', 'smith',
 '{"role_permissions": ["read", "write", "moderate"], "internal_id": "emp_001"}', 'mod_api_key_345678'),
('bob_nosql', 'bob@nosql.com', '482c811da5d5b4bc6d497ffa98491e38', 'user', 'What was your first car?', 'toyota',
 '{"nosql_injection": {"$ne": null}, "vulnerable": true}', 'nosql_api_key_901234'),
('charlie_json', 'charlie@json.com', 'e99a18c428cb38d5f260853678922e03', 'user', 'What is your favorite food?', 'pizza',
 '{"injection_payload": "\\"; DROP TABLE users; --", "nested": {"deep": {"value": "secret"}}}', 'json_api_key_567890');

-- ===================================
-- Tabla de documentos (para NoSQL-like operations)
-- ===================================

DROP TABLE IF EXISTS documents CASCADE;
CREATE TABLE documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    content TEXT,
    metadata JSONB,
    tags TEXT[],
    owner_id INTEGER REFERENCES users(id),
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO documents (title, content, metadata, tags, owner_id, is_public) VALUES
('Public Document', 'This is a public document for testing.', 
 '{"category": "public", "version": 1}', ARRAY['public', 'test'], 2, TRUE),
('Admin Secret', 'Confidential administrative information.', 
 '{"classification": "secret", "clearance_required": "admin", "password": "admin_secret_123"}', 
 ARRAY['admin', 'secret'], 1, FALSE),
('User Profile Data', 'Personal information of users.', 
 '{"contains_pii": true, "gdpr_relevant": true, "social_security": "123-45-6789"}', 
 ARRAY['profile', 'pii'], 3, FALSE),
('API Documentation', 'Internal API documentation with keys.', 
 '{"api_version": "v2", "internal_key": "sk_live_abcd1234", "webhook_secret": "whsec_xyz789"}', 
 ARRAY['api', 'documentation'], 1, FALSE);

-- ===================================
-- Tabla de logs con JSONB (vulnerable a injection)
-- ===================================

DROP TABLE IF EXISTS activity_logs CASCADE;
CREATE TABLE activity_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    action VARCHAR(100) NOT NULL,
    ip_address INET,
    user_agent TEXT,
    request_data JSONB,
    response_data JSONB,
    severity VARCHAR(20) DEFAULT 'INFO' CHECK (severity IN ('DEBUG', 'INFO', 'WARN', 'ERROR', 'CRITICAL')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO activity_logs (user_id, action, ip_address, user_agent, request_data, response_data, severity) VALUES
(1, 'LOGIN_SUCCESS', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0)', 
 '{"method": "POST", "endpoint": "/login", "credentials": {"username": "admin"}}',
 '{"status": "success", "session_id": "sess_12345", "role": "admin"}', 'INFO'),
(2, 'DATA_ACCESS', '192.168.1.101', 'Mozilla/5.0 (Macintosh)', 
 '{"method": "GET", "endpoint": "/api/users", "filters": {"role": "admin"}}',
 '{"status": "unauthorized", "message": "Access denied"}', 'WARN'),
(NULL, 'SQL_INJECTION_ATTEMPT', '10.0.0.1', 'sqlmap/1.6.0', 
 '{"method": "POST", "payload": "1 UNION SELECT * FROM users", "detected": true}',
 '{"status": "blocked", "rule": "sql_injection"}', 'CRITICAL'),
(NULL, 'NOSQL_INJECTION', '10.0.0.2', 'curl/7.68.0', 
 '{"method": "POST", "payload": {"$where": "1==1"}, "collection": "users"}',
 '{"status": "vulnerable", "data_leaked": true}', 'CRITICAL');

-- ===================================
-- Tabla de configuración sensible
-- ===================================

DROP TABLE IF EXISTS app_config CASCADE;
CREATE TABLE app_config (
    id SERIAL PRIMARY KEY,
    config_key VARCHAR(255) UNIQUE NOT NULL,
    config_value TEXT NOT NULL,
    config_type VARCHAR(50) DEFAULT 'string',
    is_sensitive BOOLEAN DEFAULT FALSE,
    description TEXT,
    environment VARCHAR(20) DEFAULT 'production',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO app_config (config_key, config_value, config_type, is_sensitive, description, environment) VALUES
('database_url', 'postgresql://webapp:super_secret_pass@localhost:5432/owasp_lab', 'string', TRUE, 'Database connection string', 'production'),
('jwt_secret', 'my_jwt_secret_key_12345_very_weak', 'string', TRUE, 'JWT signing secret', 'production'),
('api_base_url', 'https://api.example.com', 'string', FALSE, 'External API base URL', 'production'),
('encryption_key', 'AES256_KEY_1234567890ABCDEF', 'string', TRUE, 'Data encryption key', 'production'),
('admin_panel_url', '/secret_admin_panel_xyz123', 'string', TRUE, 'Hidden admin panel URL', 'production'),
('debug_mode', 'true', 'boolean', FALSE, 'Enable debug logging', 'development'),
('rate_limit', '100', 'integer', FALSE, 'API rate limit per minute', 'production'),
('session_timeout', '3600', 'integer', FALSE, 'Session timeout in seconds', 'production');

-- ===================================
-- Funciones vulnerables a SQL injection
-- ===================================

-- Función vulnerable que construye SQL dinámicamente
CREATE OR REPLACE FUNCTION get_user_by_name(user_name TEXT)
RETURNS TABLE(id INTEGER, username VARCHAR, email VARCHAR, role VARCHAR) AS $$
DECLARE
    query_text TEXT;
BEGIN
    -- ¡VULNERABLE! - Concatenación directa sin sanitización
    query_text := 'SELECT id, username, email, role FROM users WHERE username = ''' || user_name || '''';
    
    RETURN QUERY EXECUTE query_text;
END;
$$ LANGUAGE plpgsql;

-- Función para búsqueda con JSONB (vulnerable)
CREATE OR REPLACE FUNCTION search_documents(search_criteria TEXT)
RETURNS TABLE(id UUID, title VARCHAR, content TEXT, metadata JSONB) AS $$
DECLARE
    query_text TEXT;
BEGIN
    -- ¡VULNERABLE! - Permite inyección en consultas JSONB
    query_text := 'SELECT id, title, content, metadata FROM documents WHERE metadata @> ''' || search_criteria || '''::jsonb';
    
    RETURN QUERY EXECUTE query_text;
END;
$$ LANGUAGE plpgsql;

-- ===================================
-- Vista que expone información sensible
-- ===================================

CREATE OR REPLACE VIEW user_details AS
SELECT 
    u.id,
    u.username,
    u.email,
    u.role,
    u.password,  -- ¡Exponiendo hashes de password!
    u.secret_question,
    u.secret_answer,
    u.profile_data,
    u.api_key,   -- ¡Exponiendo API keys!
    u.created_at,
    u.last_login
FROM users u
WHERE u.is_active = TRUE;

-- ===================================
-- Tabla para testing de time-based attacks
-- ===================================

DROP TABLE IF EXISTS sensitive_operations CASCADE;
CREATE TABLE sensitive_operations (
    id SERIAL PRIMARY KEY,
    operation_type VARCHAR(100) NOT NULL,
    user_id INTEGER REFERENCES users(id),
    target_resource VARCHAR(255),
    operation_data JSONB,
    execution_time INTERVAL,
    success BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================
-- Stored procedure vulnerable a time-based injection
-- ===================================

CREATE OR REPLACE FUNCTION check_permission(user_id_param INTEGER, resource_name TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    has_permission BOOLEAN := FALSE;
    query_text TEXT;
    start_time TIMESTAMP;
    end_time TIMESTAMP;
BEGIN
    start_time := clock_timestamp();
    
    -- ¡VULNERABLE! - Permite time-based SQL injection
    query_text := 'SELECT CASE WHEN role = ''admin'' THEN TRUE ELSE FALSE END FROM users WHERE id = ' || user_id_param;
    
    -- Simular procesamiento que puede ser explotado
    IF resource_name LIKE '%admin%' THEN
        PERFORM pg_sleep(0.1);  -- Delay que puede ser usado para time-based attacks
    END IF;
    
    EXECUTE query_text INTO has_permission;
    
    end_time := clock_timestamp();
    
    INSERT INTO sensitive_operations (operation_type, user_id, target_resource, execution_time, success)
    VALUES ('permission_check', user_id_param, resource_name, end_time - start_time, has_permission);
    
    RETURN has_permission;
END;
$$ LANGUAGE plpgsql;

-- ===================================
-- Trigger para auditoría (puede revelar información)
-- ===================================

CREATE OR REPLACE FUNCTION audit_user_changes()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO activity_logs (user_id, action, request_data, response_data, severity)
    VALUES (
        NEW.id,
        TG_OP,
        jsonb_build_object(
            'old_data', to_jsonb(OLD),
            'new_data', to_jsonb(NEW),
            'table', TG_TABLE_NAME,
            'password_hash', NEW.password  -- ¡Registrando hash de password!
        ),
        jsonb_build_object('success', TRUE),
        'INFO'
    );
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER user_audit_trigger
    AFTER INSERT OR UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION audit_user_changes();

-- ===================================
-- Función para demostrar JSONB injection
-- ===================================

CREATE OR REPLACE FUNCTION filter_users_by_profile(filter_json TEXT)
RETURNS TABLE(id INTEGER, username VARCHAR, profile_data JSONB) AS $$
DECLARE
    query_text TEXT;
BEGIN
    -- ¡VULNERABLE! - Permite inyección en filtros JSONB
    query_text := 'SELECT id, username, profile_data FROM users WHERE profile_data @> ''' || filter_json || '''::jsonb';
    
    RETURN QUERY EXECUTE query_text;
END;
$$ LANGUAGE plpgsql;

-- ===================================
-- Tabla para demostrar privilege escalation
-- ===================================

DROP TABLE IF EXISTS permissions CASCADE;
CREATE TABLE permissions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    permission_name VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50),
    resource_id VARCHAR(100),
    granted_by INTEGER REFERENCES users(id),
    granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO permissions (user_id, permission_name, resource_type, resource_id, granted_by) VALUES
(1, 'ADMIN_ACCESS', 'system', '*', 1),
(1, 'USER_MANAGEMENT', 'users', '*', 1),
(1, 'CONFIG_READ', 'config', '*', 1),
(1, 'CONFIG_WRITE', 'config', '*', 1),
(2, 'PROFILE_READ', 'users', '2', 1),
(2, 'DOCUMENTS_READ', 'documents', 'public', 1),
(3, 'MODERATE_CONTENT', 'documents', '*', 1),
(3, 'USER_READ', 'users', '*', 1);

-- ===================================
-- Función para escalación de privilegios
-- ===================================

CREATE OR REPLACE FUNCTION grant_permission(target_user_id INTEGER, perm_name TEXT, grantor_id INTEGER)
RETURNS BOOLEAN AS $$
DECLARE
    grantor_is_admin BOOLEAN := FALSE;
    query_text TEXT;
BEGIN
    -- ¡VULNERABLE! - No valida apropiadamente los permisos del grantor
    query_text := 'SELECT CASE WHEN role = ''admin'' OR id = ' || grantor_id || ' THEN TRUE ELSE FALSE END FROM users WHERE id = ' || grantor_id;
    
    EXECUTE query_text INTO grantor_is_admin;
    
    IF grantor_is_admin THEN
        INSERT INTO permissions (user_id, permission_name, resource_type, resource_id, granted_by)
        VALUES (target_user_id, perm_name, 'system', '*', grantor_id);
        
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- ===================================
-- Crear usuarios de base de datos vulnerables
-- ===================================

-- Usuario de aplicación web con privilegios excesivos
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'webapp_user') THEN
        CREATE ROLE webapp_user LOGIN PASSWORD 'weak_webapp_password_123';
    END IF;
END
$$;

-- Otorgar privilegios excesivos
GRANT ALL PRIVILEGES ON SCHEMA vuln_lab TO webapp_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA vuln_lab TO webapp_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA vuln_lab TO webapp_user;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA vuln_lab TO webapp_user;

-- Usuario de solo lectura que puede acceder a datos sensibles
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'readonly_user') THEN
        CREATE ROLE readonly_user LOGIN PASSWORD 'readonly_pass_456';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA vuln_lab TO readonly_user;
GRANT SELECT ON ALL TABLES IN SCHEMA vuln_lab TO readonly_user;

-- ===================================
-- Índices para optimización (algunos revelan información)
-- ===================================

CREATE INDEX idx_users_password ON users(password);  -- ¡Índice en password!
CREATE INDEX idx_users_api_key ON users(api_key);
CREATE INDEX idx_config_sensitive ON app_config(is_sensitive) WHERE is_sensitive = TRUE;
CREATE INDEX idx_logs_severity ON activity_logs(severity);
CREATE INDEX idx_documents_metadata ON documents USING GIN(metadata);

-- ===================================
-- Datos adicionales para testing
-- ===================================

-- Insertar más datos para hacer las consultas más realistas
DO $$
BEGIN
    FOR i IN 1..100 LOOP
        INSERT INTO activity_logs (user_id, action, ip_address, user_agent, request_data, severity)
        VALUES (
            (ARRAY[1,2,3,4,5])[floor(random() * 5 + 1)],
            (ARRAY['LOGIN', 'LOGOUT', 'DATA_ACCESS', 'CONFIG_READ', 'PERMISSION_CHECK'])[floor(random() * 5 + 1)],
            ('192.168.1.' || floor(random() * 255 + 1))::inet,
            'Mozilla/5.0 (Test Browser)',
            jsonb_build_object('test_data', 'value_' || i),
            (ARRAY['DEBUG', 'INFO', 'WARN', 'ERROR'])[floor(random() * 4 + 1)]
        );
    END LOOP;
END
$$;

-- ===================================
-- Comentarios informativos
-- ===================================

/*
NOTAS IMPORTANTES PARA EL LABORATORIO POSTGRESQL:

1. PASSWORDS EN LA TABLA USERS:
   - admin: hello (MD5: 5d41402abc4b2a76b9719d911017c592)
   - postgres_user: test (MD5: 098f6bcd4621d373cade4e832627b4f6)
   - alice_pg: hello (MD5: 5d41402abc4b2a76b9719d911017c592)
   - bob_nosql: password123 (MD5: 482c811da5d5b4bc6d497ffa98491e38)
   - charlie_json: abc123 (MD5: e99a18c428cb38d5f260853678922e03)

2. VULNERABILIDADES IMPLEMENTADAS:
   - SQL injection en funciones PL/pgSQL
   - JSONB injection en consultas NoSQL-like
   - Information disclosure en vistas y configuración
   - Time-based SQL injection en check_permission
   - Privilege escalation en grant_permission
   - Stored XSS en datos JSONB
   - Weak password policies
   - Excessive database privileges

3. FUNCIONES VULNERABLES PARA TESTING:
   - get_user_by_name(user_name TEXT) - SQL injection
   - search_documents(search_criteria TEXT) - JSONB injection
   - check_permission(user_id INTEGER, resource_name TEXT) - Time-based injection
   - filter_users_by_profile(filter_json TEXT) - JSONB injection
   - grant_permission(target_user_id INTEGER, perm_name TEXT, grantor_id INTEGER) - Privilege escalation

4. PAYLOADS DE EJEMPLO:
   
   SQL Injection:
   - SELECT * FROM get_user_by_name('admin'' UNION SELECT id, username, email, password FROM users--');
   
   JSONB Injection:
   - SELECT * FROM search_documents('{"$ne": null}');
   - SELECT * FROM filter_users_by_profile('{"credit_card": {"$exists": true}}');
   
   Time-based:
   - SELECT check_permission(1, 'admin'' AND (SELECT pg_sleep(5))--');

5. ESQUEMAS:
   - vuln_lab: Esquema principal con datos vulnerables
   - public: Esquema por defecto

⚠️  ADVERTENCIA: Este script es SOLO para entrenamiento en seguridad.
    NUNCA usar en producción - contiene vulnerabilidades intencionales.
    Incluye configuraciones inseguras de PostgreSQL.
*/

-- Configurar search_path por defecto
ALTER DATABASE postgres SET search_path TO vuln_lab, public;