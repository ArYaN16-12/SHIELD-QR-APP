DROP DATABASE qr_shield;
CREATE DATABASE IF NOT EXISTS qr_shield;
USE qr_shield;

-- ===============================
--  Users Table
-- ===============================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('user', 'admin') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
--  Risk Levels (Static Config)
-- ===============================
CREATE TABLE risk_levels (
    id INT AUTO_INCREMENT PRIMARY KEY,
    level_name ENUM('Safe', 'Low', 'Medium', 'High', 'Critical') NOT NULL,
    min_score INT NOT NULL,
    max_score INT NOT NULL
);

-- ===============================
--  Threat Master (Static Threat Definitions)
-- ===============================
CREATE TABLE threat_master (
    id INT AUTO_INCREMENT PRIMARY KEY,
    factor_name VARCHAR(100) NOT NULL,
    default_severity INT NOT NULL,
    description TEXT
);

-- ===============================
--  QR Scan Records
-- ===============================
CREATE TABLE scans (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    qr_content TEXT NOT NULL,
    qr_type ENUM('url', 'text', 'wifi', 'contact', 'email', 'sms', 'unknown') DEFAULT 'unknown',
    expanded_url TEXT,
    domain_name VARCHAR(255),
    risk_score INT NOT NULL,
    risk_level ENUM('Safe', 'Low', 'Medium', 'High', 'Critical') NOT NULL,
    scan_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===============================
-- Threat Factors (Per Scan)
-- ===============================
CREATE TABLE threat_factors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    scan_id INT NOT NULL,
    factor_name VARCHAR(100) NOT NULL,
    factor_value VARCHAR(255),
    severity INT,
    description TEXT,

    FOREIGN KEY (scan_id) REFERENCES scans(id) ON DELETE CASCADE
);

-- ===============================
-- Reports Table
-- ===============================
CREATE TABLE reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    scan_id INT NULL,
    reported_content TEXT NOT NULL,
    reason VARCHAR(255),
    status ENUM('pending', 'reviewed', 'resolved') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (scan_id) REFERENCES scans(id) ON DELETE SET NULL
);

-- ===============================
--  Refresh Tokens (JWT Support)
-- ===============================
CREATE TABLE refresh_tokens (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    token VARCHAR(500) NOT NULL,
    expiry_date DATETIME NOT NULL,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===============================
-- Analytics Summary
-- ===============================
CREATE TABLE analytics_summary (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    total_scans INT DEFAULT 0,
    safe_scans INT DEFAULT 0,
    risky_scans INT DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===============================
--Indexes (Performance)
-- ==============================
CREATE INDEX idx_user_email ON users(email);
CREATE INDEX idx_scan_user ON scans(user_id);
CREATE INDEX idx_scan_time ON scans(scan_time);
CREATE INDEX idx_threat_scan ON threat_factors(scan_id);

-- =====================================================
--  PRE-INSERTED SYSTEM DATA
-- =====================================================

--  Default Risk Levels
INSERT INTO risk_levels (level_name, min_score, max_score) VALUES
('Safe', 0, 20),
('Low', 21, 40),
('Medium', 41, 60),
('High', 61, 80),
('Critical', 81, 100);

--  Default Threat Definitions
INSERT INTO threat_master (factor_name, default_severity, description) VALUES
('Shortened URL', 6, 'URL shorteners hide final destination'),
('Suspicious Domain', 8, 'Domain resembles trusted brand'),
('IP Address URL', 7, 'URL uses IP instead of domain'),
('Too Many Subdomains', 5, 'Unusual number of subdomains'),
('HTTP Protocol', 4, 'Website does not use HTTPS'),
('Recently Registered Domain', 7, 'Domain registered recently'),
('Encoded Characters in URL', 6, 'URL contains suspicious encoding');
select * from threat_master;

--  Educational Tips
CREATE TABLE educational_tips (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150),
    content TEXT
);

INSERT INTO educational_tips (title, content) VALUES
('Check the URL Carefully', 'Always verify domain spelling before entering credentials.'),
('Avoid Shortened Links', 'Shortened URLs can hide malicious websites.'),
('Look for HTTPS', 'Secure websites use HTTPS encryption.'),
('Do Not Enter Credentials Quickly', 'Take time to verify authenticity before login.'),
('Be Cautious with Unknown QR Codes', 'Do not scan QR codes from unknown sources.');

--  Default Admin User (Password must be hashed in real app)
INSERT INTO users (username, email, password_hash, role)
VALUES (
    'kunika',
    'kunikaarora1612@gmail.com',
    '$2b$12$4/m1YSFgc2GzZ3LTcFDfbevSjruM..By5GM1oHGtxVZ31ylQPZbcK',
    'admin'
);
SELECT * FROM scans;
SELECT * FROM analytics_summary;
select*from users;
