from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from database.db import mysql
from urllib.parse import urlparse

url_bp = Blueprint("url", __name__)

@url_bp.route("/check", methods=["POST"])
@jwt_required()
def check_url():

    current_user_id = int(get_jwt_identity())

    data = request.get_json()

    if not data:
        return jsonify({"error": "No JSON received"}), 400

    if "url" not in data:
        return jsonify({"error": "URL key missing"}), 400

    url = data["url"]

    # -------------------------
    # Basic Risk Logic
    # -------------------------
    risk_score = 0

    if url.startswith("http://"):
        risk_score += 10

    if "@" in url:
        risk_score += 15

    parsed = urlparse(url)
    domain = parsed.netloc

    # -------------------------
    # Database Operations
    # -------------------------
    cursor = mysql.connection.cursor()

    # Get Risk Level
    cursor.execute(
        "SELECT level_name FROM risk_levels WHERE %s BETWEEN min_score AND max_score",
        (risk_score,)
    )
    result = cursor.fetchone()
    risk_level = result[0] if result else "Safe"

    # -------------------------
    # Insert Into scans Table
    # -------------------------
    cursor.execute("""
        INSERT INTO scans 
        (user_id, qr_content, qr_type, expanded_url, domain_name, risk_score, risk_level)
        VALUES (%s, %s, 'url', %s, %s, %s, %s)
    """, (current_user_id, url, url, domain, risk_score, risk_level))

    # -------------------------
    # Update Analytics Summary
    # -------------------------
    cursor.execute(
        "SELECT id FROM analytics_summary WHERE user_id = %s",
        (current_user_id,)
    )
    analytics = cursor.fetchone()

    if analytics:
        if risk_level == "Safe":
            cursor.execute("""
                UPDATE analytics_summary
                SET total_scans = total_scans + 1,
                    safe_scans = safe_scans + 1
                WHERE user_id = %s
            """, (current_user_id,))
        else:
            cursor.execute("""
                UPDATE analytics_summary
                SET total_scans = total_scans + 1,
                    risky_scans = risky_scans + 1
                WHERE user_id = %s
            """, (current_user_id,))
    else:
        if risk_level == "Safe":
            cursor.execute("""
                INSERT INTO analytics_summary
                (user_id, total_scans, safe_scans, risky_scans)
                VALUES (%s, 1, 1, 0)
            """, (current_user_id,))
        else:
            cursor.execute("""
                INSERT INTO analytics_summary
                (user_id, total_scans, safe_scans, risky_scans)
                VALUES (%s, 1, 0, 1)
            """, (current_user_id,))

    # Commit all changes once
    mysql.connection.commit()

    # Close cursor
    cursor.close()

    return jsonify({
        "url": url,
        "risk_score": risk_score,
        "risk_level": risk_level
    })