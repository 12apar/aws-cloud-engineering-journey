import pytest

from fastapi.testclient import TestClient
from app.main import app
from app.data import user_repository


client = TestClient(app)


@pytest.fixture
def clean_users_db():
    user_repository.users_db.clear()
    user_repository.next_user_id = 1

    yield

    user_repository.users_db.clear()
    user_repository.next_user_id = 1


def test_home_endpoint():
    response = client.get("/")

    assert response.status_code == 200

    assert response.json() == {
        "message": "Serverless REST API is running!",
        "status": "success"
    }


def test_create_user(clean_users_db):
    response = client.post(
        "/users/",
        json={
            "name": "Test User",
            "email": "test@example.com",
            "age": 25
        }
    )

    assert response.status_code == 201

    assert response.json() == {
        "id": 1,
        "name": "Test User",
        "email": "test@example.com",
        "age": 25
    }
    
def test_duplicate_email(clean_users_db):
    user_data = {
        "name": "Test User",
        "email": "test@example.com",
        "age": 25
    }

    first_response = client.post("/users/", json=user_data)
    second_response = client.post("/users/", json=user_data)

    assert first_response.status_code == 201
    assert second_response.status_code == 409

    assert second_response.json() == {
        "detail": "Email address is already registered"
    }
    
    
def test_create_user_invalid_data(clean_users_db):
    response = client.post(
        "/users/",
        json={
            "name": "A",
            "email": "invalid-email",
            "age": 15
        }
    )

    assert response.status_code == 422
    
    
    
def test_get_all_users(clean_users_db):
    client.post(
        "/users/",
        json={
            "name": "Apar",
            "email": "apar@example.com",
            "age": 23
        }
    )

    response = client.get("/users/")

    assert response.status_code == 200
    assert len(response.json()) == 1
    assert response.json()[0]["name"] == "Apar"
    
    
    
def test_get_user_by_id(clean_users_db):
    create_response = client.post(
        "/users/",
        json={
            "name": "Apar",
            "email": "apar@example.com",
            "age": 23
        }
    )

    user_id = create_response.json()["id"]

    response = client.get(f"/users/{user_id}")

    assert response.status_code == 200
    assert response.json()["id"] == user_id
    assert response.json()["name"] == "Apar"
    
    
    
def test_get_nonexistent_user(clean_users_db):
    response = client.get("/users/999")

    assert response.status_code == 404

    assert response.json() == {
        "detail": "User not found"
    }
    

def test_update_user(clean_users_db):
    create_response = client.post(
        "/users/",
        json={
            "name": "Apar",
            "email": "apar@example.com",
            "age": 23
        }
    )

    user_id = create_response.json()["id"]

    response = client.put(
        f"/users/{user_id}",
        json={
            "name": "Apar Sharma",
            "email": "apar.updated@example.com",
            "age": 24
        }
    )

    assert response.status_code == 200
    assert response.json()["id"] == user_id
    assert response.json()["name"] == "Apar Sharma"
    assert response.json()["email"] == "apar.updated@example.com"
    assert response.json()["age"] == 24
    
    
    
def test_delete_user(clean_users_db):
    create_response = client.post(
        "/users/",
        json={
            "name": "Apar",
            "email": "apar@example.com",
            "age": 23
        }
    )

    user_id = create_response.json()["id"]

    response = client.delete(f"/users/{user_id}")

    assert response.status_code == 204
    assert response.content == b""

    get_response = client.get(f"/users/{user_id}")

    assert get_response.status_code == 404
    
    
def test_delete_nonexistent_user(clean_users_db):
    response = client.delete("/users/999")

    assert response.status_code == 404

    assert response.json() == {
        "detail": "User not found"
    }
    
    
    
def test_update_user_with_duplicate_email(clean_users_db):
    first_user = client.post(
        "/users/",
        json={
            "name": "User One",
            "email": "one@example.com",
            "age": 25
        }
    )

    second_user = client.post(
        "/users/",
        json={
            "name": "User Two",
            "email": "two@example.com",
            "age": 26
        }
    )

    second_user_id = second_user.json()["id"]

    response = client.put(
        f"/users/{second_user_id}",
        json={
            "name": "User Two Updated",
            "email": "one@example.com",
            "age": 27
        }
    )

    assert response.status_code == 409
    assert response.json() == {
        "detail": "Email address is already registered"
    }
    
    
    
def test_update_nonexistent_user(clean_users_db):
    response = client.put(
        "/users/999",
        json={
            "name": "Unknown User",
            "email": "unknown@example.com",
            "age": 25
        }
    )

    assert response.status_code == 404
    assert response.json() == {
        "detail": "User not found"
    }