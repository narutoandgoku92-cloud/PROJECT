def validate_username(username):
    if not username or len(username) < 3:
        return False
    return True


def validate_password(password):
    if not password or len(password) < 6:
        return False
    return True


def update_score(score, points):
    new_score = score + points
    return max(new_score, 0)  # Ensure score doesn't go below 0


def load_users_from_file(file_path):
    import json
    import os

    if os.path.exists(file_path):
        with open(file_path, "r", encoding="utf-8") as f:
            return json.load(f)
    return {}


def save_users_to_file(file_path, users):
    import json

    with open(file_path, "w", encoding="utf-8") as f:
        json.dump(users, f, indent=2, ensure_ascii=False)