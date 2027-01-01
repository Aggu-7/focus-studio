from database import connect
from focus_economy import (
    get_balance,
    redeem_coins,
    redeem_skills
)


def create_test_user():
    connection = connect()
    cursor = connection.cursor()

    try:
        cursor.execute(
            """
            INSERT INTO users
                (total_minutes, available_seconds,
                 money, skill_points)
            VALUES (%s, %s, %s, %s)
            """,
            (180, 10800, 0, 0)
        )

        user_id = cursor.lastrowid
        connection.commit()

        return user_id

    except Exception:
        connection.rollback()
        raise

    finally:
        cursor.close()
        connection.close()


def check_balance(user_id):
    balance = get_balance(user_id)

    available = balance["available_seconds"]
    money = balance["money"]
    skills = balance["skill_points"]

    accounted_seconds = (
        available
        + 60 * money
        + 3600 * skills
    )

    lifetime_seconds = round(
        balance["total_minutes"] * 60
    )

    print("Balance:", balance)
    print("Accounted seconds:", accounted_seconds)
    print("Lifetime seconds:", lifetime_seconds)

    assert accounted_seconds == lifetime_seconds

    print("Accounting check passed!")
    print()


def main():
    user_id = create_test_user()

    print("Created test user:", user_id)

    print("\n--- Initial balance ---")
    check_balance(user_id)

    print("--- Redeem 30 coins ---")
    redeem_coins(user_id, 30)
    check_balance(user_id)

    print("--- Redeem 1 skill ---")
    redeem_skills(user_id, 1)
    check_balance(user_id)

    print("Workflow passed!")


if __name__ == "__main__":
    main()