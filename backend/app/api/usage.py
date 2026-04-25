"""User usage and subscription-status endpoint."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import func, select

from app.core.config import get_settings
from app.core.deps import get_current_user
from app.db.session import get_session
from app.models.property import Property
from app.models.user import SubscriptionTier, User
from app.schemas.subscription import UsageResponse

router = APIRouter(prefix="/me", tags=["me"])
settings = get_settings()


@router.get("/usage", response_model=UsageResponse)
async def get_usage(
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Return subscription tier and property slot usage for the current user."""
    result = await session.execute(
        select(func.count()).select_from(Property).where(Property.user_id == user.id)
    )
    count = result.scalar_one()

    is_paid = user.subscription_tier == SubscriptionTier.paid
    limit = None if is_paid else settings.free_max_properties
    remaining = None if is_paid else max(0, settings.free_max_properties - count)

    return UsageResponse(
        subscription_tier=user.subscription_tier.value,
        property_count=count,
        property_limit=limit,
        properties_remaining=remaining,
    )
