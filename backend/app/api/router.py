"""API router aggregation."""

from fastapi import APIRouter

from app.api.auth import router as auth_router
from app.api.properties import router as properties_router

api_router = APIRouter()
api_router.include_router(auth_router)
api_router.include_router(properties_router)
