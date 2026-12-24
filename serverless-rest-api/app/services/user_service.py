from app.data import user_repository


def create_user(user_data: dict):
    existing_user = user_repository.get_user_by_email(
        user_data["email"]
    )

    if existing_user:
        raise ValueError("Email address is already registered")

    return user_repository.create_user(user_data)


def get_all_users():
    return user_repository.get_all_users()


def get_user_by_id(user_id: int):
    return user_repository.get_user_by_id(user_id)


def update_user(user_id: int, user_data: dict):
    existing_user = user_repository.get_user_by_id(user_id)

    if existing_user is None:
        return None

    email_owner = user_repository.get_user_by_email(
        user_data["email"]
    )

    if email_owner and email_owner["id"] != user_id:
        raise ValueError("Email address is already registered")

    return user_repository.update_user(user_id, user_data)


def delete_user(user_id: int):
    return user_repository.delete_user(user_id)