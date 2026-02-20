"""Property request/response schemas."""

import uuid
from datetime import datetime
from decimal import Decimal
from typing import Optional

from pydantic import BaseModel, Field

from app.models.property import PropertyStatus


class PropertyCreate(BaseModel):
    url: Optional[str] = None
    address_line: Optional[str] = None
    postcode: str
    bedrooms: int = Field(ge=0)
    asking_price: Decimal = Field(gt=0)
    status: PropertyStatus = PropertyStatus.watching
    days_on_market: Optional[int] = Field(default=None, ge=0)
    listed_at: Optional[datetime] = None
    # Optional overrides for analysis
    monthly_rent_override: Optional[Decimal] = None
    estimated_value_override: Optional[Decimal] = None


class PropertyUpdate(BaseModel):
    url: Optional[str] = None
    address_line: Optional[str] = None
    postcode: Optional[str] = None
    bedrooms: Optional[int] = Field(default=None, ge=0)
    asking_price: Optional[Decimal] = Field(default=None, gt=0)
    status: Optional[PropertyStatus] = None
    days_on_market: Optional[int] = Field(default=None, ge=0)
    listed_at: Optional[datetime] = None
    monthly_rent_override: Optional[Decimal] = None
    estimated_value_override: Optional[Decimal] = None


class AnalysisSnapshotResponse(BaseModel):
    id: uuid.UUID
    property_id: uuid.UUID
    avg_rent_estimate: Optional[Decimal]
    gross_yield: Optional[Decimal]
    past_growth_5yr_proxy: Optional[Decimal]
    future_projection_cagr: Optional[Decimal]
    estimated_market_value_proxy: Optional[Decimal]
    price_vs_estimate_pct: Optional[Decimal]
    investment_score: Decimal
    data_confidence: Decimal
    explanation_breakdown: dict
    created_at: datetime

    model_config = {"from_attributes": True}


class PropertyResponse(BaseModel):
    id: uuid.UUID
    user_id: uuid.UUID
    url: Optional[str]
    address_line: Optional[str]
    postcode: str
    bedrooms: int
    asking_price: Decimal
    status: PropertyStatus
    days_on_market: Optional[int] = None
    listed_at: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime
    latest_analysis: Optional[AnalysisSnapshotResponse] = None

    model_config = {"from_attributes": True}


class PropertyListResponse(BaseModel):
    properties: list[PropertyResponse]
    total: int
    best_property_id: Optional[uuid.UUID] = None
