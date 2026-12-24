
# Temporary in-memory database

users_db = {}
next_user_id = 1


# CREATE: Store a new user

def create_user(user_data: dict):
    global next_user_id

    user_id = next_user_id

    user = {
        "id": user_id,
        **user_data
    }

    users_db[user_id] = user
    next_user_id += 1

    return user


# READ: Retrieve all users

def get_all_users():
    return list(users_db.values())


# READ: Retrieve one user by ID

def get_user_by_id(user_id: int):
    return users_db.get(user_id)


# READ: Retrieve one user by email

def get_user_by_email(email: str):
    for user in users_db.values():
        if user["email"] == email:
            return user

    return None


# UPDATE: Modify an existing user

def update_user(user_id: int, user_data: dict):
    if user_id not in users_db:
        return None

    updated_user = {
        "id": user_id,
        **user_data
    }

    users_db[user_id] = updated_user

    return updated_user


# DELETE: Remove a user

def delete_user(user_id: int):
    if user_id not in users_db:
        return False

    del users_db[user_id]

    return True
