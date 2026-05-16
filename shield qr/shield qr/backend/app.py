from flask import Flask
from config import Config
from database.db import mysql
from flask_jwt_extended import JWTManager

# Import Blueprints
from routes.auth_routes import auth_bp
from routes.scan_routes import scan_bp
from routes.url_routes import url_bp
from routes.admin_routes import admin_bp   #  Import once

app = Flask(__name__)
app.config.from_object(Config)

# Initialize Extensions  
mysql.init_app(app)  #flask connected to mysql
jwt = JWTManager(app)

# Home Route
@app.route("/")
def home():
    return "QR Threat Backend Running"

# Register Blueprints
app.register_blueprint(auth_bp, url_prefix="/auth")
app.register_blueprint(scan_bp, url_prefix="/scan")
app.register_blueprint(url_bp, url_prefix="/url")
app.register_blueprint(admin_bp, url_prefix="/admin")   #  Register admin

# Run Server
if __name__ == "__main__":
    app.run(debug=True)