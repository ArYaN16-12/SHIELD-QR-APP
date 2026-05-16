from flask import Blueprint, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from database.db import mysql

admin_bp = Blueprint("admin", __name__)

# Existing /admin/scans route already here...

# -----------------------------
# New: /admin/stats
# -----------------------------
@admin_bp.route("/stats", methods=["GET"])
@jwt_required()
def admin_stats():
    current_user_id = int(get_jwt_identity())
    cursor = mysql.connection.cursor()

    # Check if user is admin
    cursor.execute("SELECT role FROM users WHERE id = %s", (current_user_id,))
    result = cursor.fetchone()
    if not result or result[0] != "admin":
        cursor.close()
        return jsonify({"error": "Access forbidden: Admin only"}), 403

    # Get total counts of scans by risk level
    cursor.execute("""
        SELECT 
            SUM(CASE WHEN risk_level = 'Safe' THEN 1 ELSE 0 END) AS safe_count,
            SUM(CASE WHEN risk_level = 'Medium' THEN 1 ELSE 0 END) AS medium_count,
            SUM(CASE WHEN risk_level = 'Dangerous' THEN 1 ELSE 0 END) AS dangerous_count,
            COUNT(*) AS total_scans
        FROM scans
    """)
    counts = cursor.fetchone()
    cursor.close()

    return jsonify({
        "total_scans": counts[3],
        "safe": counts[0],
        "medium": counts[1],
        "dangerous": counts[2]
    })