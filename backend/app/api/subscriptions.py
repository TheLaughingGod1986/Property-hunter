"""Subscription and Stripe webhook endpoints."""

from fastapi import APIRouter, Depends, Header, HTTPException, Request, status
from sqlalchemy.ext.asyncio import AsyncSession

import stripe

from app.core.config import get_settings
from app.core.deps import get_current_user
from app.db.session import get_session
from app.models.user import User
from app.schemas.subscription import (
    CheckoutResponse,
    CreateCheckoutRequest,
    CustomerPortalResponse,
    SubscriptionInfo,
    SubscriptionStatus,
)
from app.services.stripe_service import (
    create_checkout_session,
    create_customer_portal_session,
    handle_checkout_completed,
    handle_subscription_deleted,
    handle_subscription_updated,
)

router = APIRouter(prefix="/subscriptions", tags=["subscriptions"])
settings = get_settings()


@router.get("/status", response_model=SubscriptionInfo)
async def get_subscription_status(user: User = Depends(get_current_user)):
    """Get the current user's subscription status."""
    sub_status = SubscriptionStatus.active if user.subscription_tier.value == "paid" else SubscriptionStatus.inactive
    return SubscriptionInfo(
        tier=user.subscription_tier.value,
        status=sub_status,
        stripe_customer_id=user.stripe_customer_id,
    )


@router.post("/checkout", response_model=CheckoutResponse)
async def create_checkout(
    body: CreateCheckoutRequest,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Create a Stripe Checkout session for subscription purchase."""
    if not settings.stripe_secret_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Stripe not configured",
        )
    url = await create_checkout_session(
        user=user,
        price_id=body.price_id,
        success_url=body.success_url,
        cancel_url=body.cancel_url,
        session=session,
    )
    return CheckoutResponse(checkout_url=url)


@router.post("/portal", response_model=CustomerPortalResponse)
async def create_portal(
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
):
    """Create a Stripe Customer Portal session for subscription management."""
    if not settings.stripe_secret_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Stripe not configured",
        )
    url = await create_customer_portal_session(
        user=user,
        return_url="propertyengine://settings",
        session=session,
    )
    return CustomerPortalResponse(portal_url=url)


@router.post("/webhook", include_in_schema=False)
async def stripe_webhook(
    request: Request,
    stripe_signature: str = Header(alias="stripe-signature"),
    session: AsyncSession = Depends(get_session),
):
    """Handle incoming Stripe webhook events with signature verification."""
    if not settings.stripe_webhook_secret:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Webhook secret not configured",
        )

    payload = await request.body()

    try:
        event = stripe.Webhook.construct_event(
            payload, stripe_signature, settings.stripe_webhook_secret
        )
    except stripe.SignatureVerificationError:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid webhook signature",
        )

    event_type = event["type"]
    event_data = event["data"]["object"]

    if event_type == "checkout.session.completed":
        await handle_checkout_completed(event_data, session)
    elif event_type == "customer.subscription.updated":
        await handle_subscription_updated(event_data, session)
    elif event_type == "customer.subscription.deleted":
        await handle_subscription_deleted(event_data, session)

    return {"status": "ok"}
