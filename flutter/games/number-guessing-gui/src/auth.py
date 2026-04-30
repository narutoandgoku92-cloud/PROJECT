import json
import os

USERS_FILE = os.path.join(os.path.dirname(__file__), "../users.json")

users = {
    "admin": "pass",
    "tom": "sleep",
    "lady": "drink",
}

def load_users():
    if os.path.exists(USERS_FILE):
        try:
            with open(USERS_FILE, "r", encoding="utf-8") as f:
                data = json.load(f)
                if isinstance(data, dict):
                    users.update(data)
        except Exception:
            pass

def save_users():
    try:
        with open(USERS_FILE, "w", encoding="utf-8") as f:
            json.dump(users, f, indent=2, ensure_ascii=False)
    except Exception:
        pass

def register_user(user_name, password):
    if user_name in users:
        return False
    users[user_name] = password
    save_users()
    return True

def login(user_name, password):
    return users.get(user_name) == password
    print(f'Welcome {user_name}')