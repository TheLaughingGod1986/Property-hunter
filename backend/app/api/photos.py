"""Property photo upload endpoints."""

import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Form, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.core.config import get_settings
from app.core.entitlements import require_paid
from app.db.session import get_session
from app.models.collaboration import AuditLog, PropertyPhoto
from app.models.property import Property
from app.models.user import User
from app.schemas.collaboration import PhotoResponse

router = APIRouter(prefix="/properties/{property_id}/photos", tags=["photos"])
settings = get_settings()


async def _get_property(property_id: uuid.UUID, user: User, session: AsyncSession) -> Property:
    result = await session.execute(
        select(Property).where(Property.id == property_id, Property.user_id == user.id)
    )
    prop = result.scalar_one_or_none()
    if not prop:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Property not found")
    return prop


@router.post("", response_model=PhotoResponse, status_code=status.HTTP_201_CREATED)
async def upload_photo(
    property_id: uuid.UUID,
    caption: str = Form(default=None),
    file: UploadFile = File(...),
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """Upload a viewing photo for a property (paid feature).

    In production, this uploads to S3. For now, we store a placeholder URL.
    """
    prop = await _get_property(property_id, user, session)

    # Validate file type
    allowed_types = {"image/jpeg", "image/png", "image/webp", "image/heic"}
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"File type {file.content_type} not allowed. Use JPEG, PNG, WebP, or HEIC.",
        )

    # In production: upload to S3
    # For now, generate a placeholder URL
    photo_id = uuid.uuid4()
    image_url = f"https://s3.{settings.s3_region}.amazonaws.com/{settings.s3_bucket}/{property_id}/{photo_id}"

    photo = PropertyPhoto(
        id=photo_id,
        property_id=property_id,
        uploaded_by=user.id,
        image_url=image_url,
        caption=caption,
    )
    session.add(photo)

    audit = AuditLog(
        property_id=property_id,
        user_id=user.id,
        action="photo_uploaded",
        detail=f"Uploaded photo: {file.filename}",
    )
    session.add(audit)

    await session.commit()
    await session.refresh(photo)
    return PhotoResponse.model_validate(photo)


@router.get("", response_model=list[PhotoResponse])
async def list_photos(
    property_id: uuid.UUID,
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """List all photos for a property."""
    await _get_property(property_id, user, session)
    result = await session.execute(
        select(PropertyPhoto)
        .where(PropertyPhoto.property_id == property_id)
        .order_by(PropertyPhoto.created_at.desc())
    )
    return [PhotoResponse.model_validate(p) for p in result.scalars().all()]


@router.delete("/{photo_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_photo(
    property_id: uuid.UUID,
    photo_id: uuid.UUID,
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """Delete a photo (owner only)."""
    result = await session.execute(
        select(PropertyPhoto).where(
            PropertyPhoto.id == photo_id,
            PropertyPhoto.property_id == property_id,
            PropertyPhoto.uploaded_by == user.id,
        )
    )
    photo = result.scalar_one_or_none()
    if not photo:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Photo not found")
    await session.delete(photo)
    await session.commit()
