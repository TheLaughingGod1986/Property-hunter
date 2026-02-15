"""Intelligence enhancement schemas."""

import uuid
from datetime import datetime
from decimal import Decimal
from typing import Optional

from pydantic import BaseModel


class AreaStatsResponse(BaseModel):
    postcode_prefix: str
    property_count: int
    avg_price: Optional[str]
    min_price: Optional[str]
    max_price: Optional[str]
    price_per_bedroom: Optional[str]


class PricePositionResponse(BaseModel):
    property_id: uuid.UUID
    asking_price: str
    area_avg_price: Optional[str]
    position: Optional[str]  # "under", "at", "over" with percentage


class PriceChangeResponse(BaseModel):
    id: uuid.UUID
    property_id: uuid.UUID
    old_price: Decimal
    new_price: Decimal
    change_pct: Decimal
    recorded_at: datetime

    model_config = {"from_attributes": True}
