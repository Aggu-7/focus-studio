from pymongo import MongoClient

client = MongoClient(
    "mongodb://127.0.0.1:27017"
)

db = client["focus_app"]
collection = db["profiles"]

def create_profile(user_id, username, email):
    document = {
        "user_id": user_id,
        "username": username,
        "email": email
    }
    result = collection.insert_one(document)
    return result.inserted_id

def get_profile(user_id):
    return collection.find_one({'user_id': user_id})

def close_connection():
    client.close()