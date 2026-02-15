"""Intelligence enhancement endpoints."""

import uuid

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.analysis.comparables import (
    compute_price_position,
    get_area_price_per_bedroom,
    get_area_stats,
)
from app.core.deps import get_current_user
from app.db.session import get_session
from app.models.price_history import PriceChange
from app.models.property import Property
from app.models.user import User
from app.schemas.intelligence import (
    AreaStatsResponse,
    PriceChangeResponse,
    PricePositionResponse,
)

router = APIRouter(prefix="/intelligence", tags=["intelligence"])


def _postcode_prefix(postcode: str) -> str:
    """Extract the outward code (first part) from a UK postcode."""
    parts = postcode.strip().upper().split()
    return parts[0] if parts else postcode[:4]


@router.get("/area/{postcode}", response_model=AreaStatsResponse)
async def get_area_intelligence(
    postcode: str,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Get area-level statistics for a postcode area."""
    prefix = _postcode_prefix(postcode)
    stats = await get_area_stats(prefix, session)
    ppb = await get_area_price_per_bedroom(prefix, session)
    return AreaStatsResponse(
        postcode_prefix=prefix,
        property_count=stats["property_count"],
        avg_price=stats["avg_price"],
        min_price=stats["min_price"],
        max_price=stats["max_price"],
        price_per_bedroom=str(ppb) if ppb else None,
    )


@router.get("/position/{property_id}", response_model=PricePositionResponse)
async def get_price_position(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Get over/under area average indicator for a property."""
    result = await session.execute(
        select(Property).where(Property.id == property_id, Property.user_id == user.id)
    )
    prop = result.scalar_one_or_none()
    if not prop:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Property not found")

    prefix = _postcode_prefix(prop.postcode)
    stats = await get_area_stats(prefix, session)
    area_avg = stats["avg_price"]
    from decimal import Decimal
    area_avg_dec = Decimal(area_avg) if area_avg else None
    position = compute_price_position(prop.asking_price, area_avg_dec)

    return PricePositionResponse(
        property_id=prop.id,
        asking_price=str(prop.asking_price),
        area_avg_price=area_avg,
        position=position,
    )


@router.get("/price-history/{property_id}", response_model=list[PriceChangeResponse])
async def get_price_history(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Get price change history for a property."""
    result = await session.execute(
        select(Property).where(Property.id == property_id, Property.user_id == user.id)
    )
    if not result.scalar_one_or_none():
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Property not found")

    changes = await session.execute(
        select(PriceChange)
        .where(PriceChange.property_id == property_id)
        .order_by(PriceChange.recorded_at.desc())
    )
    return [PriceChangeResponse.model_validate(c) for c in changes.scalars().all()]
