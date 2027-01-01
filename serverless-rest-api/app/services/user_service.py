
from sqlalchemy.orm import Session

from app.data import user_repository


def create_user(db: Session, user_data: dict):
    existing_user = user_repository.get_user_by_email(
        db, user_data["email"]
    )

    if existing_user:
        raise ValueError("Email address is already registered")

    return user_repository.create_user(db, user_data)


def get_all_users(db: Session):
    return user_repository.get_all_users(db)


def get_user_by_id(db: Session, user_id: int):
    return user_repository.get_user_by_id(db, user_id)


def update_user(db: Session, user_id: int, user_data: dict):
    existing_user = user_repository.get_user_by_id(db, user_id)

    if existing_user is None:
        return None

    email_owner = user_repository.get_user_by_email(
        db, user_data["email"]
    )

    if email_owner and email_owner.id != user_id:
        raise ValueError("Email address is already registered")

    return user_repository.update_user(db, user_id, user_data)


def delete_user(db: Session, user_id: int):
    return user_repository.delete_user(db, user_id)
