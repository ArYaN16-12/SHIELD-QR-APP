from flask import Blueprint, request, jsonify
from models.user_model import create_user, get_user_by_email
from utils.security import hash_password, check_password
from flask_jwt_extended import create_access_token

auth_bp = Blueprint("auth", __name__)

@auth_bp.route("/register", methods=["POST"])
def register():
    try:
        data = request.get_json()
        username = data.get("username")
        email = data.get("email")
        password = data.get("password")

        if not username or not email or not password:
            return jsonify({"message": "All fields are required"}), 400

        # Check for existing user to avoid 409 errors without feedback
        if get_user_by_email(email):
            return jsonify({"message": "Email already exists. Try logging in."}), 409

        hashed = hash_password(password)
        create_user(username, email, hashed)
        return jsonify({"message": "Registration successful"}), 201
    except Exception as e:
        print(f"Registration Error: {e}")
        return jsonify({"message": "Internal server error"}), 500

@auth_bp.route("/login", methods=["POST"])
def login():
    try:
        data = request.get_json()
        email = data.get("email")
        password = data.get("password")

        user = get_user_by_email(email)

        # user[3] is password_hash, user[1] is username based on your SQL
        if user and check_password(password, user[3]):
            token = create_access_token(identity=str(user[0]))
            return jsonify({
                "token": token, 
                "username": user[1],
                "message": "Login successful"
            }), 200

        return jsonify({"message": "Invalid email or password"}), 401
    except Exception as e:
        return jsonify({"message": str(e)}), 500