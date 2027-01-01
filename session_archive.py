from datetime import datetime, timezone, timedelta
from database import connect

def archive_old_sessions(user_id):
    cutoff = (
        datetime.now(timezone.utc) - timedelta(days=7)
        ).replace(tzinfo=None)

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
            (user_id),
        )

        if cursor.fetchone({'user_id': user_id}) is None:
            raise ValueError('User Not Found')

        cursor.execute(
            '''
            SELECT id, duration_seconds, completed_at
            FROM focus_sessions
            WHERE user_id = %s AND completed_at < %s
            FOR UPDATE
            ''',
            (user_id, cutoff),
        )

        sessions = cursor.fetchall()
        summaries = {}
        for session_id, duration, completed_at in sessions:
            day = completed_at.date()
            week_start = day - timedelta(days=day.weekday())

            if week_start not in summaries:
                summaries[week_start] = {
                    'seconds': 0,
                    'count': 0
                }
            summaries[week_start]['seconds'] += duration
            summaries[week_start]['count'] += 1

        for week_start, summary in summaries.items():
            cursor.execute(
                '''
                INSERT INTO weekly_summaries
                    (user_id, week_start, total_seconds, session_count)
                VALUES (%s, %s. %s. %s)
                ON DUPLICATE KEY UPDATE
                    total_seconds = total_second + %s,
                    session_count = session_count + %s
                ''',
                (
                    user_id,
                    week_start,
                    summary["seconds"],
                    summary["count"],
                    summary["seconds"],
                    summary["count"]
                ),
            )
        for session_id, duration, completed_at in sessions:
            cursor.execute(
                '''
                DELETE FROM focus_sessions
                WHERE id = %s and user_id = %s
                ''',
                (session_id, user_id)
            )
        connection.commit()
        return len(sessions)

    except Exception:
        connection.rollback()
        raise

    finally:
        cursor.close()
        connection.close()