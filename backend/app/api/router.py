"""API router aggregation."""

from fastapi import APIRouter

from app.api.auth import router as auth_router
from app.api.export import router as export_router
from app.api.groups import router as groups_router
from app.api.intelligence import router as intelligence_router
from app.api.photos import router as photos_router
from app.api.properties import router as properties_router
from app.api.ratings import router as ratings_router
from app.api.subscriptions import router as subscriptions_router
from app.api.usage import router as usage_router

api_router = APIRouter()
api_router.include_router(auth_router)
api_router.include_router(usage_router)
api_router.include_router(properties_router)
api_router.include_router(subscriptions_router)
api_router.include_router(export_router)
api_router.include_router(groups_router)
api_router.include_router(ratings_router)
api_router.include_router(photos_router)
api_router.include_router(intelligence_router)
