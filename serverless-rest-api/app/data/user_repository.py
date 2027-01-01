from sqlalchemy.orm import Session

from app.models.users import User


# READ: Retrieve one user by ID

def get_user_by_id(db: Session, user_id: int):
    return db.query(User).filter(User.id == user_id).first()

# CREATE: Store a new user

def create_user(db: Session, user_data: dict):
    db_user = User(**user_data)

    db.add(db_user)
    db.commit()
    db.refresh(db_user)

    return db_user

# READ: Retrieve all users

def get_all_users(db: Session):
    return db.query(User).all()


# READ: Retrieve one user by email

def get_user_by_email(db: Session, email: str):
    return db.query(User).filter(User.email == email).first()

# UPDATE: Modify an existing user

def update_user(db: Session, user_id: int, user_data: dict):
    db_user = get_user_by_id(db, user_id)

    if db_user is None:
        return None

    for key, value in user_data.items():
        setattr(db_user, key, value)

    db.commit()
    db.refresh(db_user)

    return db_user


# DELETE: Remove a user

def delete_user(db: Session, user_id: int):
    db_user = get_user_by_id(db, user_id)

    if db_user is None:
        return False

    db.delete(db_user)
    db.commit()

    return True