"""Property and AnalysisSnapshot models."""

import uuid
from datetime import datetime, timezone
from decimal import Decimal
from enum import Enum
from typing import Optional

from sqlmodel import Column, Field, SQLModel, JSON


class PropertyStatus(str, Enum):
    watching = "watching"
    viewing_booked = "viewing_booked"
    offer_made = "offer_made"
    rejected = "rejected"
    completed = "completed"


class Property(SQLModel, table=True):
    __tablename__ = "properties"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="users.id", index=True)
    url: Optional[str] = Field(default=None, max_length=2048)
    address_line: Optional[str] = Field(default=None, max_length=500)
    postcode: str = Field(max_length=10, index=True)
    bedrooms: int = Field(ge=0)
    asking_price: Decimal = Field(max_digits=12, decimal_places=2)
    status: PropertyStatus = Field(default=PropertyStatus.watching)
    days_on_market: Optional[int] = Field(default=None, ge=0)
    listed_at: Optional[datetime] = Field(default=None)
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
    updated_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))


class AnalysisSnapshot(SQLModel, table=True):
    __tablename__ = "analysis_snapshots"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    property_id: uuid.UUID = Field(foreign_key="properties.id", index=True)
    avg_rent_estimate: Optional[Decimal] = Field(default=None, max_digits=10, decimal_places=2)
    gross_yield: Optional[Decimal] = Field(default=None, max_digits=5, decimal_places=2)
    past_growth_5yr_proxy: Optional[Decimal] = Field(default=None, max_digits=5, decimal_places=2)
    future_projection_cagr: Optional[Decimal] = Field(default=None, max_digits=5, decimal_places=4)
    estimated_market_value_proxy: Optional[Decimal] = Field(default=None, max_digits=12, decimal_places=2)
    price_vs_estimate_pct: Optional[Decimal] = Field(default=None, max_digits=6, decimal_places=2)
    investment_score: Decimal = Field(max_digits=5, decimal_places=2)
    data_confidence: Decimal = Field(max_digits=3, decimal_places=2)
    explanation_breakdown: dict = Field(default={}, sa_column=Column(JSON))
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
