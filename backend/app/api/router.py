"""API router aggregation."""

from fastapi import APIRouter

from app.api.auth import router as auth_router
from app.api.export import router as export_router
from app.api.properties import router as properties_router
from app.api.subscriptions import router as subscriptions_router

api_router = APIRouter()
api_router.include_router(auth_router)
api_router.include_router(properties_router)
api_router.include_router(subscriptions_router)
api_router.include_router(export_router)
