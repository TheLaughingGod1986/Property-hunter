"""Entitlement checks for paid features."""

from fastapi import Depends, HTTPException, status

from app.core.deps import get_current_user
from app.models.user import SubscriptionTier, User


async def require_paid(user: User = Depends(get_current_user)) -> User:
    """Dependency that requires a paid subscription."""
    if user.subscription_tier != SubscriptionTier.paid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This feature requires a paid subscription. Please upgrade.",
        )
    return user
