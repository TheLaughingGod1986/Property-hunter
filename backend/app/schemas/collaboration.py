"""Collaboration schemas."""

import uuid
from datetime import datetime
from typing import Optional

from pydantic import BaseModel, Field

from app.models.collaboration import GroupRole


# --- Groups ---

class GroupCreate(BaseModel):
    name: str = "My Group"


class GroupResponse(BaseModel):
    id: uuid.UUID
    name: str
    owner_id: uuid.UUID
    created_at: datetime
    members: list["MemberResponse"] = []

    model_config = {"from_attributes": True}


class InviteRequest(BaseModel):
    email: str


class MemberResponse(BaseModel):
    user_id: uuid.UUID
    email: str
    role: GroupRole
    joined_at: datetime


# --- Ratings ---

class RatingCreate(BaseModel):
    rating: int = Field(ge=1, le=10)
    note: Optional[str] = None


class RatingResponse(BaseModel):
    id: uuid.UUID
    property_id: uuid.UUID
    user_id: uuid.UUID
    rating: int
    note: Optional[str]
    created_at: datetime

    model_config = {"from_attributes": True}


class AlignmentResponse(BaseModel):
    property_id: uuid.UUID
    ratings: list[RatingResponse]
    average: float
    variance: float
    aligned: bool  # True if variance <= 2.0


# --- Photos ---

class PhotoResponse(BaseModel):
    id: uuid.UUID
    property_id: uuid.UUID
    uploaded_by: uuid.UUID
    image_url: str
    caption: Optional[str]
    created_at: datetime

    model_config = {"from_attributes": True}


# --- Audit ---

class AuditLogResponse(BaseModel):
    id: uuid.UUID
    property_id: uuid.UUID
    user_id: uuid.UUID
    action: str
    detail: Optional[str]
    created_at: datetime

    model_config = {"from_attributes": True}
