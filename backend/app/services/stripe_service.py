"""Stripe integration service.

Handles checkout sessions, customer portal, and webhook event processing.
Uses Stripe's API for subscription management — no custom billing logic.
"""

import uuid
from datetime import datetime, timezone

import stripe
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.core.config import get_settings
from app.models.user import SubscriptionTier, User

settings = get_settings()
stripe.api_key = settings.stripe_secret_key


async def get_or_create_customer(user: User, session: AsyncSession) -> str:
    """Ensure the user has a Stripe customer ID."""
    if user.stripe_customer_id:
        return user.stripe_customer_id

    customer = stripe.Customer.create(
        email=user.email,
        metadata={"user_id": str(user.id)},
    )
    user.stripe_customer_id = customer.id
    user.updated_at = datetime.now(timezone.utc)
    session.add(user)
    await session.commit()
    return customer.id


async def create_checkout_session(
    user: User,
    price_id: str,
    success_url: str,
    cancel_url: str,
    session: AsyncSession,
) -> str:
    """Create a Stripe Checkout session and return the URL."""
    customer_id = await get_or_create_customer(user, session)

    checkout = stripe.checkout.Session.create(
        customer=customer_id,
        payment_method_types=["card"],
        mode="subscription",
        line_items=[{"price": price_id, "quantity": 1}],
        success_url=success_url,
        cancel_url=cancel_url,
        metadata={"user_id": str(user.id)},
    )
    return checkout.url


async def create_customer_portal_session(
    user: User,
    return_url: str,
    session: AsyncSession,
) -> str:
    """Create a Stripe Customer Portal session."""
    customer_id = await get_or_create_customer(user, session)
    portal = stripe.billing_portal.Session.create(
        customer=customer_id,
        return_url=return_url,
    )
    return portal.url


async def handle_checkout_completed(event_data: dict, session: AsyncSession):
    """Process checkout.session.completed — activate subscription."""
    customer_id = event_data.get("customer")
    user_id = event_data.get("metadata", {}).get("user_id")
    if not user_id:
        return
    result = await session.execute(
        select(User).where(User.id == uuid.UUID(user_id))
    )
    user = result.scalar_one_or_none()
    if user:
        user.subscription_tier = SubscriptionTier.paid
        user.stripe_customer_id = customer_id
        user.updated_at = datetime.now(timezone.utc)
        session.add(user)
        await session.commit()


async def handle_subscription_updated(event_data: dict, session: AsyncSession):
    """Process customer.subscription.updated — handle cancellations and renewals."""
    customer_id = event_data.get("customer")
    status = event_data.get("status")  # active, past_due, canceled, unpaid

    result = await session.execute(
        select(User).where(User.stripe_customer_id == customer_id)
    )
    user = result.scalar_one_or_none()
    if not user:
        return

    if status in ("active", "trialing"):
        user.subscription_tier = SubscriptionTier.paid
    elif status in ("canceled", "unpaid"):
        user.subscription_tier = SubscriptionTier.free
    # past_due = grace period — keep as paid for now

    user.updated_at = datetime.now(timezone.utc)
    session.add(user)
    await session.commit()


async def handle_subscription_deleted(event_data: dict, session: AsyncSession):
    """Process customer.subscription.deleted — downgrade to free."""
    customer_id = event_data.get("customer")
    result = await session.execute(
        select(User).where(User.stripe_customer_id == customer_id)
    )
    user = result.scalar_one_or_none()
    if user:
        user.subscription_tier = SubscriptionTier.free
        user.updated_at = datetime.now(timezone.utc)
        session.add(user)
        await session.commit()
