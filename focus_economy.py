from database import connect

SECONDS_PER_COIN = 60
SECONDS_PER_SKILL = 3600

def redeem_coins(user_id, coins):
    if type(coins) is not int or coins <= 0:
        raise ValueError("Coins must be a positive integer value")

    cost = coins*SECONDS_PER_COIN
    connection = connect()
    cursor = connection.cursor()
    try:
        cursor.execute(
                '''
                SELECT available_seconds
                FROM users
                WHERE user_id = %s
                FOR UPDATE
                ''',
                (user_id,)
            )
        user = cursor.fetchone()
        if not user:
            raise ValueError('User not found')
        
        cursor.execute(
            '''
            UPDATE users
            SET available_seconds = available_seconds - %s,
                money = money + %s
            WHERE user_id = %s AND available_seconds >= %s
            ''',
            (cost, coins, user_id, cost,)
        )

        if cursor.rowcount == 0:
            raise ValueError('Insufficient Focus 🥺')

        connection.commit()
        return coins
    except:
        connection.rollback()
        raise

    finally:
        cursor.close()
        connection.close()


def redeem_skills(user_id, skills):
    cost = SECONDS_PER_SKILL*skills
    connection = connect()
    cursor = connection.cursor()
    if type(skills) is not int or skills <= 0:
        raise ValueError("Skills must be a positive integer")
    try:
        cursor.execute(
            '''
            SELECT available_seconds
            FROM users
            WHERE user_id = %s
            FOR UPDATE
            ''',
            (user_id,)
        )

        user = cursor.fetchone()
        if not user:
            raise ValueError('User not found')

        cursor.execute(
            '''
            UPDATE users
            SET available_seconds = available_seconds-%s,
                skill_points = skill_points + %s
            WHERE user_id = %s AND available_seconds >= %s
            ''',
            (cost, skills, user_id, cost)
        )

        if cursor.rowcount == 0:
            raise ValueError('Insufficient Focus 🥺')
        connection.commit()
        return skills
    except:
        connection.rollback()
        raise

    finally:
        cursor.close()
        connection.close()


def get_balance(user_id):
    connection = connect()
    cursor = connection.cursor(dictionary=True)

    try:
        cursor.execute(
            """
            SELECT user_id, total_minutes, available_seconds,
                   skill_points, money
            FROM users
            WHERE user_id = %s
            """,
            (user_id,)
        )

        return cursor.fetchone()

    finally:
        cursor.close()
        connection.close()