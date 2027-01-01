
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.database import Base, engine
from app.models.users import User
from app.routes.users import router as users_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(
    title="Serverless REST API",
    description="Our first backend application",
    version="1.0.0",
    lifespan=lifespan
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
