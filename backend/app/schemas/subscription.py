"""Subscription schemas."""

from enum import Enum

from pydantic import BaseModel


class SubscriptionStatus(str, Enum):
    active = "active"
    cancelled = "cancelled"
    grace_period = "grace_period"
    inactive = "inactive"


class SubscriptionInfo(BaseModel):
    tier: str
    status: SubscriptionStatus
    stripe_customer_id: str | None = None
    current_period_end: str | None = None


class CreateCheckoutRequest(BaseModel):
    price_id: str
    success_url: str
    cancel_url: str


class CheckoutResponse(BaseModel):
    checkout_url: str


class CustomerPortalResponse(BaseModel):
    portal_url: str


class UsageResponse(BaseModel):
    subscription_tier: str
    property_count: int
    property_limit: int | None  # None = unlimited (paid tier)
    properties_remaining: int | None  # None = unlimited (paid tier)
