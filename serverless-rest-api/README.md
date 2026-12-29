# Project 4 — Serverless REST API

A REST API built with Python and FastAPI to practise backend development, API design, data validation, CRUD operations, testing, and serverless architecture.

## Project Objectives

- Build RESTful API endpoints.
- Implement Create, Read, Update, and Delete operations.
- Validate incoming request data.
- Handle errors and duplicate email addresses.
- Organise code into separate application layers.
- Explore deploying a Python API using AWS serverless services.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.12 | Backend programming |
| FastAPI | REST API framework |
| Pydantic | Request validation |
| Uvicorn | Local development server |
| Pytest | Automated testing |
| HTTPX | API testing |
| AWS Lambda | Serverless compute exploration |
| Amazon API Gateway | HTTP API exploration |
| Amazon DynamoDB | NoSQL database exploration |
| AWS Cognito | Authentication exploration |

## Application Structure

```text
serverless-rest-api/
├── app/
│   ├── main.py
│   ├── routes/
│   │   └── users.py
│   ├── schemas/
│   │   └── user.py
│   ├── services/
│   │   └── user_service.py
│   └── data/
│       └── user_repository.py
├── tests/
├── .gitignore
├── requirements.txt
└── README.md
```

## Application Architecture

The local application follows a layered structure:

```text
Client
  |
  v
FastAPI Application
  |
  v
Routes
  |
  v
Service Layer
  |
  v
Repository Layer
  |
  v
In-Memory Storage
```

Each layer has a separate responsibility:

- **Routes:** Handle HTTP requests.
- **Schemas:** Define and validate data structures.
- **Services:** Handle application logic.
- **Repository:** Handle data operations.

The current committed repository uses in-memory storage. Data is not persisted after the application restarts.

## API Capabilities

The application supports:

- Create a user.
- Retrieve all users.
- Retrieve an individual user.
- Retrieve users by email.
- Update an existing user.
- Delete a user.
- Validate user input.
- Handle duplicate email addresses.
- Return appropriate HTTP errors.

Additional endpoints:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Application status |
| GET | `/health` | Health check |
| POST | `/users` | Create a user |
| GET | `/users` | Retrieve users |
| GET | `/users/{user_id}` | Retrieve one user |
| PUT | `/users/{user_id}` | Update a user |
| DELETE | `/users/{user_id}` | Delete a user |

## Local Development

Install dependencies:

```bash
pip install -r requirements.txt
```

Start the development server:

```bash
uvicorn app.main:app --reload
```

Open the interactive API documentation:

```text
http://127.0.0.1:8000/docs
```

Run automated tests:

```bash
pytest -v
```

## AWS Implementation — Learning Milestones

AWS services were explored as part of the serverless implementation:

- Created an AWS Lambda function using Python 3.12.
- Explored integrating FastAPI with Lambda using Mangum.
- Created a DynamoDB table named `Users`.
- Configured a Lambda execution role and DynamoDB permissions.
- Configured an API Gateway HTTP API.
- Tested the Lambda function directly.
- Explored Amazon Cognito authentication and API Gateway JWT authorisation.

**Current limitation:** The AWS work did not reach a verified, complete end-to-end deployment. API Gateway routes and integration were subsequently removed during project scope simplification. Cognito/JWT authentication remains exploratory and is not part of the current project deliverable.

## Testing Progress

The local test suite previously reached **12 passing tests**.

Tested behaviour included CRUD operations, request validation, and duplicate email handling.

## Current Project Status

| Area | Status |
|---|---|
| FastAPI application | Implemented |
| CRUD operations | Implemented |
| Layered application structure | Implemented |
| Request validation | Implemented |
| Automated tests | Previously 12 passed |
| Lambda exploration | Completed initial testing |
| DynamoDB exploration | Resources configured |
| API Gateway integration | Not currently configured |
| Cognito/JWT | Deferred |
| Complete AWS deployment | Not yet completed |

## Future Improvements

1. Replace in-memory storage with persistent DynamoDB integration.
2. Restore and verify API Gateway integration.
3. Complete Lambda deployment and end-to-end testing.
4. Add appropriate security and error handling.
5. Improve automated test coverage.
6. Document deployment and cleanup procedures.

---

**Project focus:** Understand backend architecture, API communication, data validation, CRUD operations, testing, and the fundamentals of serverless application deployment.

## Render Deployment

**Deployment platform:** Render  
**Service URL:** https://aws-cloud-engineering-journey.onrender.com

### Deployment Configuration

- Runtime: Python 3
- Root Directory: `serverless-rest-api`
- Build Command: `pip install -r requirements.txt`
- Start Command: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- Compute: Free instance

### CI/CD Integration

- CI: GitHub Actions
- Workflow: `.github/workflows/ci.yml`
- Test command: `pytest`
- Deployment trigger: After CI Checks Pass

### Deployment Verification

- Homepage: Working
- Health endpoint: Working
- Swagger documentation: Working
- Initial Render deployment: Successful
- Automated CI-gated deployment: Pending end-to-end verification

