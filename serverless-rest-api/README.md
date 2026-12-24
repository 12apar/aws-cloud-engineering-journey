# Serverless REST API

A REST API built with Python and FastAPI, developed as part of my cloud engineering journey.

## Project Overview

This project demonstrates backend development fundamentals, REST API design, CRUD operations, input validation, business logic separation, and automated testing.

The application currently uses an in-memory repository for local development. It will later be integrated with AWS services.

## Features

- Create users
- Retrieve all users
- Retrieve a user by ID
- Update users
- Delete users
- Email uniqueness validation
- Request data validation
- HTTP error handling
- Automated API testing

## Technology Stack

- Python 3.12
- FastAPI
- Pydantic
- Uvicorn
- Pytest
- HTTPX
- Postman
- Git and GitHub

## Project Structure

```text
serverless-rest-api/
├── app/
│   ├── main.py
│   ├── routes/
│   ├── services/
│   ├── schemas/
│   └── data/
├── tests/
│   └── test_api.py
├── .gitignore
├── requirements.txt
└── README.md