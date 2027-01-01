# Project 4 — REST API with FastAPI, PostgreSQL and Docker

A containerised REST API built with Python and FastAPI. This project demonstrates backend architecture, CRUD operations, database integration, automated testing, Docker containerisation and cloud deployment exploration.

## Project Objectives

- Build RESTful API endpoints using FastAPI.
- Implement complete CRUD operations.
- Integrate PostgreSQL for persistent data storage.
- Use SQLAlchemy for database operations.
- Organise application code into separate layers.
- Containerise the application using Docker.
- Manage multiple services using Docker Compose.
- Implement automated API and database tests.
- Explore AWS serverless architecture.

## Technology Stack

| Technology         | Purpose                        |
| ------------------ | ------------------------------ |
| Python 3.12        | Backend programming            |
| FastAPI            | REST API framework             |
| Pydantic           | Request validation             |
| PostgreSQL 17      | Relational database            |
| SQLAlchemy         | ORM and database operations    |
| Psycopg 3          | PostgreSQL driver              |
| Docker             | Application containerisation   |
| Docker Compose     | Multi-container orchestration  |
| Pytest             | Automated testing              |
| HTTPX              | API testing                    |
| Uvicorn            | ASGI application server        |
| AWS Lambda         | Serverless compute exploration |
| Amazon DynamoDB    | NoSQL database exploration     |
| Amazon API Gateway | HTTP API exploration           |
| Amazon Cognito     | Authentication exploration     |

## Application Architecture

The application follows a layered architecture:

```text
Client
  |
  v
FastAPI Application
  |
  v
API Routes
  |
  v
Service Layer
  |
  v
Repository Layer
  |
  v
SQLAlchemy
  |
  v
PostgreSQL Database
```

### Layer Responsibilities

- **Routes:** Handle HTTP requests, responses and status codes.
- **Schemas:** Define request and response structures and validate input.
- **Services:** Implement application logic and business rules.
- **Repository:** Perform database queries and CRUD operations.
- **Database:** Manage SQLAlchemy engine, sessions and database connections.

### Database Design

The application uses a PostgreSQL table named `users`.

| Column | Type        | Description          |
| ------ | ----------- | -------------------- |
| id     | Integer     | Primary key          |
| name   | String(50)  | User name            |
| email  | String(255) | Unique email address |
| age    | Integer     | User age             |

Email addresses are required and unique.

SQLAlchemy manages database interactions, while Psycopg provides PostgreSQL connectivity.

The application creates missing tables during startup using SQLAlchemy's `Base.metadata.create_all()`.

Note: `create_all()` creates missing tables but does not replace a database migration system.

## Docker Compose Architecture

The project uses three services:

| Service  | Responsibility               |
| -------- | ---------------------------- |
| web      | Runs the FastAPI application |
| test     | Executes automated tests     |
| database | Runs PostgreSQL 17           |

Docker Compose manages service configuration, networking, environment variables and dependencies.

The database service includes:

- PostgreSQL health checks using `pg_isready`.
- Persistent storage through a named Docker volume.
- Database initialization scripts mounted from `database/init`.
- Dependency health checks before application and test services start.

### Database Initialization

The project includes:

```text
database/
└── init/
    └── 01-create-test-database.sql
```

The SQL initialization script creates the separate `appdb_test` database when PostgreSQL initializes a new, empty data directory.

PostgreSQL initialization scripts run only during first-time database initialization. Adding a script to an already initialized volume does not execute it automatically.

### Environment Configuration

Sensitive configuration is stored in a local `.env` file.

The repository provides `.env.example` as a template.

Required variables:

```env
POSTGRES_DB=appdb
POSTGRES_USER=appuser
POSTGRES_PASSWORD=replace_with_your_local_password

TEST_DATABASE_URL=postgresql+psycopg://appuser:replace_with_your_local_password@database:5432/appdb_test
```

Never commit the actual `.env` file or expose database credentials.

## Application Structure

```text
serverless-rest-api/
├── app/
│   ├── __init__.py
│   ├── main.py
│   ├── database.py
│   ├── data/
│   │   └── user_repository.py
│   ├── models/
│   │   └── users.py
│   ├── routes/
│   │   └── users.py
│   ├── schemas/
│   │   └── user.py
│   └── services/
│       └── user_service.py
├── database/
│   └── init/
│       └── 01-create-test-database.sql
├── tests/
│   ├── conftest.py
│   └── test_api.py
├── .env.example
├── .gitignore
├── compose.yaml
├── Dockerfile
├── requirements.txt
└── README.md
```

## Running the Project

### Prerequisites

- Docker Desktop
- Docker Compose
- Git

### 1. Configure environment variables

Create a local `.env` file using `.env.example` as a template.

```powershell
Copy-Item .env.example .env
```

Set a local database password in `.env`.

### 2. Start the application

From the `serverless-rest-api` directory:

```powershell
docker compose up --build -d web database
```

### 3. Access the API

Application:

```text
http://localhost:8000
```

Interactive Swagger documentation:

```text
http://localhost:8000/docs
```

Health endpoint:

```text
http://localhost:8000/health
```

### 4. Run automated tests

```powershell
docker compose run --rm test
```

### 5. View container logs

```powershell
docker compose logs -f web
```

### 6. Stop the services

```powershell
docker compose down
```

The named database volume is retained when using `docker compose down`.

**Warning:** `docker compose down -v` removes the named database volume and its stored data. Do not use it unless you intentionally want to reset the database.

## API Endpoints

| Method | Endpoint           | Purpose               |
| ------ | ------------------ | --------------------- |
| GET    | `/`                | Application status    |
| GET    | `/health`          | Health check          |
| POST   | `/users/`          | Create a user         |
| GET    | `/users/`          | Retrieve all users    |
| GET    | `/users/{user_id}` | Retrieve a user by ID |
| PUT    | `/users/{user_id}` | Update a user         |
| DELETE | `/users/{user_id}` | Delete a user         |

### Error Handling

| HTTP Status | Meaning                   |
| ----------- | ------------------------- |
| 201         | User successfully created |
| 200         | Request successful        |
| 204         | User successfully deleted |
| 404         | User not found            |
| 409         | Duplicate email address   |
| 422         | Request validation failed |

## Automated Testing

The project uses Pytest and FastAPI's TestClient.

A separate PostgreSQL database, `appdb_test`, is used for automated testing.

The test configuration:

- Creates a dedicated SQLAlchemy test engine.
- Overrides the application's database dependency.
- Creates test tables before each test.
- Removes test tables after each test.

### Test Coverage

- Application homepage.
- User creation.
- Duplicate email prevention.
- Invalid input validation.
- Retrieving all users.
- Retrieving users by ID.
- Handling nonexistent users.
- Updating users.
- Deleting users.
- Preventing duplicate emails during updates.

**Latest verified result: 12/12 tests passed using Docker Compose.**

## Troubleshooting and Lessons Learned

### PostgreSQL password mismatch

During Docker Compose integration, PostgreSQL authentication failed because the existing database user's password did not match the password configured in `.env`.

The issue was resolved by updating the existing PostgreSQL user's password.

Important lesson:

The official PostgreSQL image uses `POSTGRES_USER`, `POSTGRES_PASSWORD` and `POSTGRES_DB` during initial database setup. Changing these environment variables later does not automatically change credentials inside an already initialized persistent database volume.

### Database persistence

Docker named volumes preserve PostgreSQL data beyond container restarts and ordinary Compose shutdowns.

Database initialization scripts are processed only when the database data directory is first initialized.

## AWS Serverless Architecture — Learning Milestones

AWS services were explored during the earlier serverless implementation phase:

- Created an AWS Lambda function using Python 3.12.
- Explored integrating FastAPI with Lambda using Mangum.
- Created a DynamoDB table named `Users`.
- Configured a Lambda execution role and DynamoDB permissions.
- Explored API Gateway HTTP API configuration.
- Tested the Lambda function directly.
- Explored Amazon Cognito authentication and API Gateway JWT authorisation.

**Current status:** A complete, verified end-to-end AWS deployment has not been completed. API Gateway integration was removed during project scope simplification. Cognito/JWT remains exploratory.

## Render Deployment History

**Platform:** Render

**Previously deployed service URL:**

https://aws-cloud-engineering-journey.onrender.com

The initial deployment used:

- Runtime: Python
- Root directory: `serverless-rest-api`
- Build command: `pip install -r requirements.txt`
- Start command: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`

The initial deployment was successful before the PostgreSQL and Docker Compose migration.

The current database configuration uses the Docker Compose hostname `database`. The previous Render deployment should therefore not be considered verified against the new PostgreSQL implementation.

## CI/CD

- CI platform: GitHub Actions
- Workflow: `.github/workflows/ci.yml`
- Automated test execution: Pytest
- CI-gated deployment: Pending end-to-end verification

## Current Project Status

| Component                                  | Status                 |
| ------------------------------------------ | ---------------------- |
| FastAPI application                        | Implemented            |
| Layered architecture                       | Implemented            |
| CRUD operations                            | Implemented            |
| PostgreSQL integration                     | Implemented            |
| SQLAlchemy ORM                             | Implemented            |
| Dockerfile                                 | Implemented            |
| Docker Compose                             | Implemented            |
| Persistent database volume                 | Verified               |
| Separate test database                     | Verified               |
| Database initialization script             | Added                  |
| Automated tests                            | 12/12 passed           |
| AWS serverless exploration                 | Initial implementation |
| Complete AWS deployment                    | Pending                |
| Render deployment after database migration | Not yet verified       |

## Future Improvements

1. Introduce Alembic for database migrations.
2. Improve database connection configuration for different environments.
3. Add production-ready authentication and authorisation.
4. Improve logging and monitoring.
5. Expand automated test coverage.
6. Complete AWS serverless deployment.
7. Verify production deployment with managed PostgreSQL.

---

**Project focus:** Backend engineering, REST API development, relational database integration, containerisation, automated testing and cloud architecture fundamentals.
