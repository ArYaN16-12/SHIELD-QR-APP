from database.db import mysql

def create_user(username, email, password_hash):
    """Inserts a new user into the users table."""
    cur = mysql.connection.cursor()
    # Explicitly using password_hash to match your latest SQL schema
    cur.execute("""
        INSERT INTO users (username, email, password_hash)
        VALUES (%s, %s, %s)
    """, (username, email, password_hash))
    mysql.connection.commit()
    cur.close()

def get_user_by_email(email):
    """Fetches a user by email with a fixed column order."""
    cur = mysql.connection.cursor()
    # Explicitly naming columns ensures index 0=id, 1=username, 2=email, 3=password_hash
    cur.execute("""
        SELECT id, username, email, password_hash 
        FROM users 
        WHERE email = %s
    """, (email,))
    user = cur.fetchone()
    cur.close()
    return user