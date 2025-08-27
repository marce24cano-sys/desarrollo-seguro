-- OWASP Lab MySQL Initialization Script
-- Este script crea bases de datos y datos vulnerables para práctica de seguridad

-- Configuración inicial
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ===================================
-- Base de datos para vulnerabilidades
-- ===================================

-- Crear base de datos principal
CREATE DATABASE IF NOT EXISTS `owasp_lab` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `owasp_lab`;

-- ===================================
-- Tabla de usuarios (vulnerable)
-- ===================================

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `username` varchar(50) NOT NULL,
    `email` varchar(100) NOT NULL,
    `password` varchar(255) NOT NULL,
    `role` enum('user','admin','moderator') DEFAULT 'user',
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    `last_login` timestamp NULL DEFAULT NULL,
    `is_active` tinyint(1) DEFAULT 1,
    `reset_token` varchar(255) DEFAULT NULL,
    `secret_question` varchar(255) DEFAULT NULL,
    `secret_answer` varchar(255) DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `username` (`username`),
    UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insertar usuarios vulnerables (passwords en MD5 - ¡vulnerable!)
INSERT INTO `users` (`username`, `email`, `password`, `role`, `secret_question`, `secret_answer`) VALUES
('admin', 'admin@owasp-lab.com', '5d41402abc4b2a76b9719d911017c592', 'admin', 'What is your favorite pet?', 'dog'),
('john', 'john@example.com', '098f6bcd4621d373cade4e832627b4f6', 'user', 'What city were you born in?', 'madrid'),
('alice', 'alice@example.com', '5d41402abc4b2a76b9719d911017c592', 'moderator', 'What is your mothers maiden name?', 'smith'),
('bob', 'bob@example.com', '482c811da5d5b4bc6d497ffa98491e38', 'user', 'What was your first car?', 'toyota'),
('charlie', 'charlie@example.com', 'e99a18c428cb38d5f260853678922e03', 'user', 'What is your favorite food?', 'pizza'),
('dave', 'dave@example.com', '098f6bcd4621d373cade4e832627b4f6', 'user', 'What school did you attend?', 'university'),
('eve', 'eve@example.com', '5f4dcc3b5aa765d61d8327deb882cf99', 'user', 'What is your pets name?', 'fluffy'),
('frank', 'frank@example.com', '25f9e794323b453885f5181f1b624d0b', 'user', 'What year were you born?', '1990'),
('grace', 'grace@example.com', '25d55ad283aa400af464c76d713c07ad', 'user', 'What is your favorite color?', 'blue'),
('henry', 'henry@example.com', '098f6bcd4621d373cade4e832627b4f6', 'user', 'What is your birthplace?', 'barcelona');

-- ===================================
-- Tabla de productos (para e-commerce)
-- ===================================

DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(255) NOT NULL,
    `description` text,
    `price` decimal(10,2) NOT NULL,
    `category` varchar(100) DEFAULT NULL,
    `stock` int(11) DEFAULT 0,
    `image_url` varchar(500) DEFAULT NULL,
    `created_by` int(11) DEFAULT NULL,
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `fk_created_by` (`created_by`),
    FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `products` (`name`, `description`, `price`, `category`, `stock`, `image_url`, `created_by`) VALUES
('Laptop Security Course', 'Complete cybersecurity training course', 299.99, 'Education', 50, '/images/laptop-course.jpg', 1),
('Penetration Testing Guide', 'Professional pentesting methodology', 149.99, 'Books', 25, '/images/pentest-guide.jpg', 1),
('Security Tools Bundle', 'Collection of security testing tools', 499.99, 'Software', 10, '/images/tools-bundle.jpg', 1),
('OWASP Handbook', 'Official OWASP security handbook', 79.99, 'Books', 100, '/images/owasp-handbook.jpg', 1),
('Vulnerability Scanner', 'Automated vulnerability assessment tool', 999.99, 'Software', 5, '/images/vuln-scanner.jpg', 1),
('Ethical Hacking Bootcamp', '6-month intensive ethical hacking program', 1999.99, 'Education', 20, '/images/bootcamp.jpg', 1);

-- ===================================
-- Tabla de comentarios (vulnerable a XSS)
-- ===================================

DROP TABLE IF EXISTS `comments`;
CREATE TABLE `comments` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `product_id` int(11) NOT NULL,
    `user_id` int(11) NOT NULL,
    `comment` text NOT NULL,
    `rating` int(1) DEFAULT 5,
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `fk_product` (`product_id`),
    KEY `fk_user` (`user_id`),
    FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `comments` (`product_id`, `user_id`, `comment`, `rating`) VALUES
(1, 2, 'Excellent course! Really helped me understand security concepts.', 5),
(1, 3, 'Great content but could use more hands-on exercises.', 4),
(2, 4, 'This guide is comprehensive and well-written.', 5),
(3, 5, '<script>alert("XSS vulnerability!")</script>Amazing tools collection!', 5),
(4, 6, 'Perfect for beginners in security.', 4),
(5, 7, 'The scanner found vulnerabilities I missed manually.', 5),
(6, 8, 'Intensive but worth every penny!', 5),
(1, 9, 'The instructor was very knowledgeable.', 4),
(2, 10, '<img src=x onerror=alert("Another XSS")>Good reference material.', 3);

-- ===================================
-- Tabla de sesiones (vulnerable)
-- ===================================

DROP TABLE IF EXISTS `user_sessions`;
CREATE TABLE `user_sessions` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `user_id` int(11) NOT NULL,
    `session_token` varchar(255) NOT NULL,
    `ip_address` varchar(45) DEFAULT NULL,
    `user_agent` text,
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    `expires_at` timestamp NOT NULL,
    `is_active` tinyint(1) DEFAULT 1,
    PRIMARY KEY (`id`),
    KEY `fk_session_user` (`user_id`),
    KEY `idx_session_token` (`session_token`),
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insertar sesiones de ejemplo (algunas con tokens predecibles)
INSERT INTO `user_sessions` (`user_id`, `session_token`, `ip_address`, `user_agent`, `expires_at`) VALUES
(1, 'admin_session_12345', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', DATE_ADD(NOW(), INTERVAL 1 HOUR)),
(2, 'user_session_67890', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)', DATE_ADD(NOW(), INTERVAL 1 HOUR)),
(3, 'mod_session_11111', '192.168.1.102', 'Mozilla/5.0 (Linux; Android 10)', DATE_ADD(NOW(), INTERVAL 1 HOUR));

-- ===================================
-- Tabla de configuración (información sensible)
-- ===================================

DROP TABLE IF EXISTS `config`;
CREATE TABLE `config` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `key_name` varchar(255) NOT NULL,
    `key_value` text NOT NULL,
    `description` text,
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `key_name` (`key_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `config` (`key_name`, `key_value`, `description`) VALUES
('db_password', 'super_secret_password_123', 'Database connection password'),
('api_key', 'sk-1234567890abcdef', 'External API key for payments'),
('encryption_key', 'my_encryption_key_12345', 'Key used for data encryption'),
('admin_email', 'admin@owasp-lab.com', 'Administrator email address'),
('debug_mode', 'true', 'Enable/disable debug mode'),
('allow_registration', 'true', 'Allow new user registration'),
('max_login_attempts', '3', 'Maximum failed login attempts'),
('session_timeout', '3600', 'Session timeout in seconds');

-- ===================================
-- Tabla de logs (para análisis de seguridad)
-- ===================================

DROP TABLE IF EXISTS `security_logs`;
CREATE TABLE `security_logs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `user_id` int(11) DEFAULT NULL,
    `event_type` varchar(100) NOT NULL,
    `ip_address` varchar(45) DEFAULT NULL,
    `user_agent` text,
    `details` json DEFAULT NULL,
    `severity` enum('LOW','MEDIUM','HIGH','CRITICAL') DEFAULT 'LOW',
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_event_type` (`event_type`),
    KEY `idx_severity` (`severity`),
    KEY `fk_log_user` (`user_id`),
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `security_logs` (`user_id`, `event_type`, `ip_address`, `user_agent`, `details`, `severity`) VALUES
(1, 'LOGIN_SUCCESS', '192.168.1.100', 'Mozilla/5.0', '{"login_method": "password"}', 'LOW'),
(2, 'LOGIN_FAILED', '192.168.1.101', 'Mozilla/5.0', '{"reason": "invalid_password", "attempts": 1}', 'MEDIUM'),
(NULL, 'SQL_INJECTION_ATTEMPT', '10.0.0.1', 'sqlmap/1.6.0', '{"payload": "1 UNION SELECT * FROM users", "blocked": true}', 'HIGH'),
(NULL, 'XSS_ATTEMPT', '10.0.0.2', 'Mozilla/5.0', '{"payload": "<script>alert(1)</script>", "blocked": false}', 'HIGH'),
(3, 'PRIVILEGE_ESCALATION', '192.168.1.102', 'Mozilla/5.0', '{"from_role": "user", "to_role": "admin"}', 'CRITICAL'),
(NULL, 'BRUTE_FORCE_DETECTED', '10.0.0.3', 'hydra', '{"target_user": "admin", "attempts": 50}', 'CRITICAL');

-- ===================================
-- Tabla de archivos (para path traversal)
-- ===================================

DROP TABLE IF EXISTS `files`;
CREATE TABLE `files` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `filename` varchar(255) NOT NULL,
    `original_name` varchar(255) NOT NULL,
    `file_path` varchar(500) NOT NULL,
    `file_size` bigint(20) DEFAULT NULL,
    `mime_type` varchar(100) DEFAULT NULL,
    `uploaded_by` int(11) DEFAULT NULL,
    `is_public` tinyint(1) DEFAULT 0,
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `fk_file_user` (`uploaded_by`),
    FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `files` (`filename`, `original_name`, `file_path`, `file_size`, `mime_type`, `uploaded_by`, `is_public`) VALUES
('secret_document.pdf', 'confidential_data.pdf', '/uploads/secret_document.pdf', 1024000, 'application/pdf', 1, 0),
('public_info.txt', 'readme.txt', '/uploads/public_info.txt', 2048, 'text/plain', 1, 1),
('user_data.csv', 'export.csv', '/uploads/user_data.csv', 512000, 'text/csv', 1, 0),
('config_backup.sql', 'backup.sql', '/uploads/config_backup.sql', 2048000, 'application/sql', 1, 0);

-- ===================================
-- Vista vulnerable (para information disclosure)
-- ===================================

CREATE OR REPLACE VIEW `user_info` AS
SELECT 
    u.id,
    u.username,
    u.email,
    u.role,
    u.created_at,
    u.last_login,
    u.password as password_hash,  -- ¡Exponiendo hashes de password!
    u.secret_question,
    u.secret_answer,
    u.reset_token
FROM `users` u
WHERE u.is_active = 1;

-- ===================================
-- Stored procedures vulnerables
-- ===================================

DELIMITER //

-- Procedimiento vulnerable a SQL injection
CREATE PROCEDURE GetUserByName(IN user_name VARCHAR(50))
BEGIN
    SET @sql = CONCAT('SELECT * FROM users WHERE username = "', user_name, '"');
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedimiento para login (vulnerable)
CREATE PROCEDURE AuthenticateUser(IN user_email VARCHAR(100), IN user_pass VARCHAR(255))
BEGIN
    SET @sql = CONCAT('SELECT id, username, role FROM users WHERE email = "', user_email, '" AND password = "', user_pass, '"');
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

DELIMITER ;

-- ===================================
-- Trigger para logging (puede revelar información)
-- ===================================

DELIMITER //

CREATE TRIGGER user_login_log 
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    IF NEW.last_login != OLD.last_login THEN
        INSERT INTO security_logs (user_id, event_type, details, severity)
        VALUES (NEW.id, 'LOGIN_UPDATE', 
                JSON_OBJECT('old_login', OLD.last_login, 'new_login', NEW.last_login, 'password_hash', NEW.password),
                'LOW');
    END IF;
END //

DELIMITER ;

-- ===================================
-- Datos adicionales para testing
-- ===================================

-- Crear usuario con privilegios excesivos
CREATE USER IF NOT EXISTS 'webapp'@'%' IDENTIFIED BY 'weak_password_123';
GRANT ALL PRIVILEGES ON owasp_lab.* TO 'webapp'@'%';
GRANT FILE ON *.* TO 'webapp'@'%';  -- ¡Peligroso!

-- ===================================
-- Comentarios informativos
-- ===================================

/*
NOTAS IMPORTANTES PARA EL LABORATORIO:

1. PASSWORDS EN LA TABLA USERS:
   - admin: hello (MD5: 5d41402abc4b2a76b9719d911017c592)
   - john: test (MD5: 098f6bcd4621d373cade4e832627b4f6)
   - alice: hello (MD5: 5d41402abc4b2a76b9719d911017c592)
   - bob: password123 (MD5: 482c811da5d5b4bc6d497ffa98491e38)
   - charlie: abc123 (MD5: e99a18c428cb38d5f260853678922e03)
   - dave: test (MD5: 098f6bcd4621d373cade4e832627b4f6)
   - eve: password (MD5: 5f4dcc3b5aa765d61d8327deb882cf99)
   - frank: 123hello (MD5: 25f9e794323b453885f5181f1b624d0b)
   - grace: hello123 (MD5: 25d55ad283aa400af464c76d713c07ad)
   - henry: test (MD5: 098f6bcd4621d373cade4e832627b4f6)

2. VULNERABILIDADES IMPLEMENTADAS:
   - Stored XSS en la tabla comments
   - SQL injection en stored procedures
   - Información sensible en tabla config
   - Tokens de sesión predecibles
   - Passwords hasheados con MD5 (weak)
   - Usuario de base de datos con privilegios excesivos
   - Information disclosure en vistas

3. PARA TESTING:
   - Usar las stored procedures GetUserByName y AuthenticateUser para SQL injection
   - Insertar payloads XSS en la tabla comments
   - Intentar acceso a la tabla config para information disclosure
   - Probar escalación de privilegios con diferentes roles

⚠️  ADVERTENCIA: Este script es SOLO para entrenamiento en seguridad.
    NUNCA usar en producción - contiene vulnerabilidades intencionales.
*/

SET FOREIGN_KEY_CHECKS = 1;