"""Property rating and alignment endpoints."""

import statistics
import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.core.deps import get_current_user
from app.db.session import get_session
from app.models.collaboration import AuditLog, Membership, PropertyRating
from app.models.property import Property
from app.models.user import User
from app.schemas.collaboration import (
    AlignmentResponse,
    RatingCreate,
    RatingResponse,
)

router = APIRouter(prefix="/properties/{property_id}/ratings", tags=["ratings"])


async def _verify_property_access(
    property_id: uuid.UUID, user: User, session: AsyncSession
) -> Property:
    """Verify user owns or shares access to the property."""
    # Direct ownership
    result = await session.execute(
        select(Property).where(Property.id == property_id, Property.user_id == user.id)
    )
    prop = result.scalar_one_or_none()
    if prop:
        return prop

    # Group membership — check if property owner is in same group
    result = await session.execute(
        select(Membership).where(Membership.user_id == user.id)
    )
    user_memberships = result.scalars().all()

    for m in user_memberships:
        group_members = await session.execute(
            select(Membership).where(Membership.group_id == m.group_id)
        )
        member_ids = [gm.user_id for gm in group_members.scalars().all()]
        # Check if property belongs to anyone in the group
        prop_result = await session.execute(
            select(Property).where(
                Property.id == property_id,
                Property.user_id.in_(member_ids),
            )
        )
        prop = prop_result.scalar_one_or_none()
        if prop:
            return prop

    raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Property not found")


@router.post("", response_model=RatingResponse, status_code=status.HTTP_201_CREATED)
async def rate_property(
    property_id: uuid.UUID,
    body: RatingCreate,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Rate a property (upsert — one rating per user per property)."""
    prop = await _verify_property_access(property_id, user, session)

    # Upsert
    result = await session.execute(
        select(PropertyRating).where(
            PropertyRating.property_id == property_id,
            PropertyRating.user_id == user.id,
        )
    )
    existing = result.scalar_one_or_none()

    if existing:
        existing.rating = body.rating
        existing.note = body.note
        existing.updated_at = datetime.now(timezone.utc)
        session.add(existing)
        rating = existing
    else:
        rating = PropertyRating(
            property_id=property_id,
            user_id=user.id,
            rating=body.rating,
            note=body.note,
        )
        session.add(rating)

    # Audit
    audit = AuditLog(
        property_id=property_id,
        user_id=user.id,
        action="rated",
        detail=f"Rated {body.rating}/10",
    )
    session.add(audit)
    await session.commit()
    await session.refresh(rating)
    return RatingResponse.model_validate(rating)


@router.get("", response_model=list[RatingResponse])
async def get_ratings(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Get all ratings for a property."""
    await _verify_property_access(property_id, user, session)
    result = await session.execute(
        select(PropertyRating)
        .where(PropertyRating.property_id == property_id)
        .order_by(PropertyRating.created_at.desc())
    )
    return [RatingResponse.model_validate(r) for r in result.scalars().all()]


@router.get("/alignment", response_model=AlignmentResponse)
async def get_alignment(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Get alignment score for a property (how closely group members agree)."""
    await _verify_property_access(property_id, user, session)
    result = await session.execute(
        select(PropertyRating).where(PropertyRating.property_id == property_id)
    )
    ratings = result.scalars().all()

    if not ratings:
        return AlignmentResponse(
            property_id=property_id,
            ratings=[],
            average=0.0,
            variance=0.0,
            aligned=True,
        )

    values = [r.rating for r in ratings]
    avg = statistics.mean(values)
    var = statistics.variance(values) if len(values) > 1 else 0.0

    return AlignmentResponse(
        property_id=property_id,
        ratings=[RatingResponse.model_validate(r) for r in ratings],
        average=round(avg, 1),
        variance=round(var, 1),
        aligned=var <= 2.0,
    )
