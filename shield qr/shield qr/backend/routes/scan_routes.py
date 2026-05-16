import requests
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from database.db import mysql
from urllib.parse import urlparse
from datetime import datetime

scan_bp = Blueprint("scan", __name__)

GOOGLE_API_KEY = "AIzaSyBvasN0jfmm_jTQsuF2cBtQ2oASvw6BZwU"
SUSPICIOUS_KEYWORDS = ["login", "verify", "bank", "offer", "free", "win", "update", "secure"]
SHORTENERS = ["bit.ly", "tinyurl", "t.co", "goo.gl", "qrco.de"]

def check_google_safety(url):
    api_url = f"https://safebrowsing.googleapis.com/v4/threatMatches:find?key={GOOGLE_API_KEY}"
    payload = {
        "client": {"clientId": "qr_shield", "clientVersion": "1.0.0"},
        "threatInfo": {
            "threatTypes": ["MALWARE", "SOCIAL_ENGINEERING", "UNWANTED_SOFTWARE"],
            "platformTypes": ["ANY_PLATFORM"],
            "threatEntryTypes": ["URL"],
            "threatEntries": [{"url": url}]
        }
    }
    try:
        response = requests.post(api_url, json=payload, timeout=5)
        return "Malicious" if "matches" in response.json() else "Safe"
    except:
        return "Unknown"

@scan_bp.route("/qr", methods=["POST"])
@jwt_required()
def scan_qr():
    data = request.get_json()
    qr_data = data.get("qr_data", "").strip()
    if not qr_data:
        return jsonify({"message": "No data found"}), 400

    user_id = get_jwt_identity()
    reasons = []
    risk_score = 0

    # --- Logic 1: Protocol ---
    if qr_data.lower().startswith("https://"):
        reasons.append("✅ Connection is encrypted (HTTPS)")
    elif qr_data.lower().startswith("http://"):
        risk_score += 30
        reasons.append("⚠️ Connection is not secure (HTTP)")
    else:
        reasons.append("ℹ️ Plain text or non-web content detected")

    # --- Logic 2: Shorteners ---
    is_shortened = any(s in qr_data.lower() for s in SHORTENERS)
    if is_shortened:
        risk_score += 25
        reasons.append("⚠️ Uses a URL shortener (hides destination)")

    # --- Logic 3: Keywords ---
    found_keywords = [kw for kw in SUSPICIOUS_KEYWORDS if kw in qr_data.lower()]
    if found_keywords:
        risk_score += (len(found_keywords) * 15)
        reasons.append(f"⚠️ Suspicious keywords found: {', '.join(found_keywords)}")

    # --- Logic 4: Google Check ---
    google_status = check_google_safety(qr_data)
    if google_status == "Malicious":
        risk_score = 100
        reasons.append("🚨 Flagged as DANGEROUS by Google Safe Browsing")

    # Final Level Calculation
    if risk_score <= 20: risk_level = "Safe"
    elif risk_score <= 45: risk_level = "Low"
    elif risk_score <= 70: risk_level = "Medium"
    else: risk_level = "High"

    parsed = urlparse(qr_data)
    domain = parsed.netloc if parsed.netloc else "N/A"

    # Database Ops
    cursor = mysql.connection.cursor()
    # 1. Save scan
    cursor.execute("INSERT INTO scans (user_id, qr_content, domain_name, risk_score, risk_level, scan_time) VALUES (%s,%s,%s,%s,%s,%s)",
                   (user_id, qr_data, domain, risk_score, risk_level, datetime.now()))
    
    # 2. Fetch Tip
    cursor.execute("SELECT title, content FROM educational_tips ORDER BY RAND() LIMIT 1")
    tip_row = cursor.fetchone()
    
    mysql.connection.commit()
    cursor.close()

    return jsonify({
        "qr_content": qr_data,
        "risk_score": min(risk_score, 100),
        "risk_level": risk_level,
        "reasons": reasons,
        "tip": {"title": tip_row[0], "content": tip_row[1]} if tip_row else None
    }), 200

@scan_bp.route("/history", methods=["GET"])
@jwt_required()
def get_history():
    """Retrieves all scan records for the logged-in user."""
    try:
        user_id = get_jwt_identity()
        cursor = mysql.connection.cursor()
        
        # Querying based on your database schema
        cursor.execute("""
            SELECT qr_content, domain_name, risk_score, risk_level, scan_time 
            FROM scans 
            WHERE user_id = %s 
            ORDER BY scan_time DESC
        """, (user_id,))
        
        rows = cursor.fetchall()
        cursor.close()
        
        # Formatting for Flutter
        history_list = []
        for r in rows:
            history_list.append({
                "qr_content": r[0],
                "domain_name": r[1],
                "risk_score": r[2],
                "risk_level": r[3],
                "time": r[4].strftime("%Y-%m-%d %H:%M:%S")
            })
            
        return jsonify(history_list), 200
    except Exception as e:
        print(f"Error fetching history: {e}")
        return jsonify({"message": "Internal server error"}), 500