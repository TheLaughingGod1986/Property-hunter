"""Price change tracking model."""

import uuid
from datetime import datetime, timezone
from decimal import Decimal

from sqlmodel import Field, SQLModel


class PriceChange(SQLModel, table=True):
    __tablename__ = "price_changes"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    property_id: uuid.UUID = Field(foreign_key="properties.id", index=True)
    old_price: Decimal = Field(max_digits=12, decimal_places=2)
    new_price: Decimal = Field(max_digits=12, decimal_places=2)
    change_pct: Decimal = Field(max_digits=6, decimal_places=2)
    recorded_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
