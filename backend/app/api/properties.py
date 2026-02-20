"""Property CRUD and analysis endpoints."""

import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import func, select

from app.core.config import get_settings
from app.core.deps import get_current_user
from app.db.session import get_session
from app.models.collaboration import AuditLog
from app.models.price_history import PriceChange
from app.models.property import AnalysisSnapshot, Property, PropertyStatus
from app.models.user import SubscriptionTier, User
from app.schemas.property import (
    AnalysisSnapshotResponse,
    PropertyCreate,
    PropertyListResponse,
    PropertyResponse,
    PropertyUpdate,
)
from app.services.analysis_service import run_analysis

router = APIRouter(prefix="/properties", tags=["properties"])
settings = get_settings()


async def _check_free_tier_limit(user: User, session: AsyncSession):
    """Enforce free-tier property limit."""
    if user.subscription_tier == SubscriptionTier.paid:
        return
    result = await session.execute(
        select(func.count()).select_from(Property).where(Property.user_id == user.id)
    )
    count = result.scalar_one()
    if count >= settings.free_max_properties:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Free tier limited to {settings.free_max_properties} properties. Upgrade to add more.",
        )


async def _get_latest_snapshot(property_id: uuid.UUID, session: AsyncSession) -> AnalysisSnapshot | None:
    result = await session.execute(
        select(AnalysisSnapshot)
        .where(AnalysisSnapshot.property_id == property_id)
        .order_by(AnalysisSnapshot.created_at.desc())
        .limit(1)
    )
    return result.scalar_one_or_none()


def _build_response(prop: Property, snapshot: AnalysisSnapshot | None) -> PropertyResponse:
    resp = PropertyResponse.model_validate(prop)
    if snapshot:
        resp.latest_analysis = AnalysisSnapshotResponse.model_validate(snapshot)
    return resp


@router.post("", response_model=PropertyResponse, status_code=status.HTTP_201_CREATED)
async def create_property(
    body: PropertyCreate,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    await _check_free_tier_limit(user, session)
    prop = Property(
        user_id=user.id,
        url=body.url,
        address_line=body.address_line,
        postcode=body.postcode.strip().upper(),
        bedrooms=body.bedrooms,
        asking_price=body.asking_price,
        status=body.status,
        days_on_market=body.days_on_market,
        listed_at=body.listed_at,
    )
    session.add(prop)
    await session.commit()
    await session.refresh(prop)

    snapshot = await run_analysis(
        prop, session,
        monthly_rent_override=body.monthly_rent_override,
        estimated_value_override=body.estimated_value_override,
    )
    return _build_response(prop, snapshot)


@router.get("", response_model=PropertyListResponse)
async def list_properties(
    status_filter: PropertyStatus | None = Query(default=None, alias="status"),
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    query = select(Property).where(Property.user_id == user.id)
    if status_filter:
        query = query.where(Property.status == status_filter)
    query = query.order_by(Property.created_at.desc())

    result = await session.execute(query)
    properties = result.scalars().all()

    count_result = await session.execute(
        select(func.count()).select_from(Property).where(Property.user_id == user.id)
    )
    total = count_result.scalar_one()

    items = []
    best_property_id = None
    best_score = -1.0
    for prop in properties:
        snapshot = await _get_latest_snapshot(prop.id, session)
        item = _build_response(prop, snapshot)
        items.append(item)
        if snapshot and float(snapshot.investment_score) > best_score:
            best_score = float(snapshot.investment_score)
            best_property_id = prop.id

    return PropertyListResponse(
        properties=items,
        total=total,
        best_property_id=best_property_id if best_score > 0 else None,
    )


@router.get("/{property_id}", response_model=PropertyResponse)
async def get_property(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    prop = await _get_user_property(property_id, user, session)
    snapshot = await _get_latest_snapshot(prop.id, session)
    return _build_response(prop, snapshot)


@router.patch("/{property_id}", response_model=PropertyResponse)
async def update_property(
    property_id: uuid.UUID,
    body: PropertyUpdate,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    prop = await _get_user_property(property_id, user, session)
    update_data = body.model_dump(exclude_unset=True)
    re_analyse = False
    rent_override = update_data.pop("monthly_rent_override", None)
    value_override = update_data.pop("estimated_value_override", None)

    old_status = prop.status
    old_price = prop.asking_price
    for key, value in update_data.items():
        if key == "postcode" and value:
            value = value.strip().upper()
        setattr(prop, key, value)

    # Track price changes
    if "asking_price" in update_data and prop.asking_price != old_price:
        from decimal import Decimal
        change_pct = (float(prop.asking_price) - float(old_price)) / float(old_price) * 100
        price_change = PriceChange(
            property_id=prop.id,
            old_price=old_price,
            new_price=prop.asking_price,
            change_pct=Decimal(str(round(change_pct, 2))),
        )
        session.add(price_change)

    if any(k in update_data for k in ("asking_price", "bedrooms", "postcode")) or rent_override or value_override:
        re_analyse = True

    # Audit status changes
    if "status" in update_data and prop.status != old_status:
        audit = AuditLog(
            property_id=prop.id,
            user_id=user.id,
            action="status_changed",
            detail=f"{old_status.value} → {prop.status.value}",
        )
        session.add(audit)

    prop.updated_at = datetime.now(timezone.utc)
    session.add(prop)
    await session.commit()
    await session.refresh(prop)

    snapshot = await _get_latest_snapshot(prop.id, session)
    if re_analyse:
        snapshot = await run_analysis(prop, session, rent_override, value_override)

    return _build_response(prop, snapshot)


@router.delete("/{property_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_property(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    prop = await _get_user_property(property_id, user, session)
    # Delete associated snapshots first
    snapshots = await session.execute(
        select(AnalysisSnapshot).where(AnalysisSnapshot.property_id == prop.id)
    )
    for snap in snapshots.scalars().all():
        await session.delete(snap)
    await session.delete(prop)
    await session.commit()


@router.post("/{property_id}/analyse", response_model=AnalysisSnapshotResponse)
async def reanalyse_property(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Trigger a fresh analysis snapshot for a property."""
    prop = await _get_user_property(property_id, user, session)
    snapshot = await run_analysis(prop, session)
    return AnalysisSnapshotResponse.model_validate(snapshot)


@router.get("/{property_id}/history", response_model=list[AnalysisSnapshotResponse])
async def get_analysis_history(
    property_id: uuid.UUID,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Get all analysis snapshots for a property (newest first)."""
    await _get_user_property(property_id, user, session)
    result = await session.execute(
        select(AnalysisSnapshot)
        .where(AnalysisSnapshot.property_id == property_id)
        .order_by(AnalysisSnapshot.created_at.desc())
    )
    return [AnalysisSnapshotResponse.model_validate(s) for s in result.scalars().all()]


async def _get_user_property(
    property_id: uuid.UUID, user: User, session: AsyncSession
) -> Property:
    result = await session.execute(
        select(Property).where(Property.id == property_id, Property.user_id == user.id)
    )
    prop = result.scalar_one_or_none()
    if prop is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Property not found")
    return prop
