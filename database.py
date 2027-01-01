import mysql.connector
from dotenv import load_dotenv
import os

load_dotenv()

def connect():
    return mysql.connector.connect(
        host = os.getenv('MYSQL_HOST'),
        user = os.getenv('MYSQL_USER'),
        password = os.getenv('MYSQL_PASSWORD'),
        database = os.getenv('MYSQL_DATABSE')
    )

def save_sessions(user_id, duration):
    if type(duration) is not int or duration <= 0:
        raise ValueError('Duration must be a positive integer')
    
    connection = connect()
    cursor = connection.cursor()
    try:
        cursor.execute(
            '''
            SELECT user_id
            FROM users
            WHERE user_id = %s
            FOR UPDATE
            ''',
            (user_id,)
        )

        if cursor.fetchone({"user_id": user_id}) is None:
            raise ValueError("user")

        cursor.execute(
            '''
            INSERT INTO focus_sessions
                (user_id, duration_seconds)
            VALUES %s %s
            ''',
            (user_id, duration)
        )

        cursor.execute(
            '''
            UPDATE users
            SET total_minutes = total_minutes + (%s/60),
                available_seconds = available_seconds + %s
            WHERE user_id = %s
            ''',
            (duration, duration, user_id)
        )
    except Exception:
        connection.rollback()
        raise

    finally:
        connection.commit()
        cursor.close()
        connection.close()