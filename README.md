## SHIELD-QR-APP

# Shield QR

Shield QR is a cybersecurity-focused QR Code Threat Analysis System designed to protect users from malicious QR codes. Unlike traditional QR scanners that simply decode content, Shield QR analyzes QR data for security threats such as phishing links, suspicious URLs, unsafe domains, and malicious redirects before allowing users to access them.

The system combines a Flutter-based mobile application, a Python Flask backend, JWT authentication, and a MySQL database to provide secure QR scanning and threat intelligence.

## Features
### User Features
- User Registration and Login
- JWT-based Secure Authentication
- QR Code Scanning
- URL and Domain Extraction
- Real-Time Threat Analysis
- Risk Score Generation
- Risk Level Classification
- Scan History Tracking
- Security Awareness Tips

### Admin Features
- View All Scan Records
- Monitor Threat Statistics
- Track User Activity
- Analyze Risk Trends
- Dashboard Analytics

## Risk Detection Mechanism
Shield QR analyzes scanned QR content using multiple security checks:
- HTTPS Verification
- URL Length Analysis
- Suspicious Keyword Detection
- URL Shortener Detection
- Domain Analysis
- Google Safe Browsing Integration
- Phishing Pattern Detection
- IP-Based URL Detection

## Technology Stack
### Frontend
- Flutter
- Dart
### Backend
- Python
- Flask
- Flask Blueprints
### Database
- MySQL
### Authentication
- JWT (JSON Web Token)
- Bcrypt Password Hashing
### APIs
- Google Safe Browsing API

## System Workflow
1. User registers or logs in.
2. User scans a QR code.
3. QR content is sent to the Flask backend.
4. Backend extracts URL and domain information.
5. Security checks are performed.
6. Risk score is calculated.
7. Risk level is assigned.
8. Scan details are stored in MySQL.
9. Results are displayed to the user.
10. Admin can monitor all scans through the dashboard.


