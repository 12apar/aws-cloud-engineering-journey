from fastapi import FastAPI
from app.routes.users import router as users_router

app = FastAPI(
    title="Serverless REST API",
    description="Our first backend application",
    version="1.0.0"
)

app.include_router(users_router)


@app.get("/")
def home():
    return {
        "message": "Serverless REST API is running!",
        "status": "success"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy"
    }