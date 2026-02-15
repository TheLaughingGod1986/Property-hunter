"""Subscription and entitlement tests."""

import uuid

import pytest
from httpx import AsyncClient

from app.models.user import SubscriptionTier


PROPERTY_PAYLOAD = {
    "postcode": "SW1A 1AA",
    "bedrooms": 2,
    "asking_price": "250000.00",
}


@pytest.mark.asyncio
async def test_get_subscription_status_free(client: AsyncClient, auth_headers: dict):
    resp = await client.get("/api/v1/subscriptions/status", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["tier"] == "free"
    assert data["status"] == "inactive"


@pytest.mark.asyncio
async def test_get_subscription_status_paid(client: AsyncClient, paid_auth_headers: dict):
    resp = await client.get("/api/v1/subscriptions/status", headers=paid_auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["tier"] == "paid"
    assert data["status"] == "active"


@pytest.mark.asyncio
async def test_checkout_requires_stripe_config(client: AsyncClient, auth_headers: dict):
    resp = await client.post("/api/v1/subscriptions/checkout", json={
        "price_id": "price_test123",
        "success_url": "https://example.com/success",
        "cancel_url": "https://example.com/cancel",
    }, headers=auth_headers)
    # Stripe not configured in test env → 503
    assert resp.status_code == 503


@pytest.mark.asyncio
async def test_portal_requires_stripe_config(client: AsyncClient, auth_headers: dict):
    resp = await client.post("/api/v1/subscriptions/portal", headers=auth_headers)
    assert resp.status_code == 503


@pytest.mark.asyncio
async def test_export_csv_requires_paid(client: AsyncClient, auth_headers: dict):
    """Free users cannot export CSV."""
    resp = await client.get("/api/v1/export/properties/csv", headers=auth_headers)
    assert resp.status_code == 403
    assert "paid subscription" in resp.json()["detail"]


@pytest.mark.asyncio
async def test_export_csv_paid_user(client: AsyncClient, paid_auth_headers: dict):
    """Paid users can export CSV."""
    # Create a property first
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    resp = await client.get("/api/v1/export/properties/csv", headers=paid_auth_headers)
    assert resp.status_code == 200
    assert "text/csv" in resp.headers.get("content-type", "")
    content = resp.text
    assert "Postcode" in content  # Header row
    assert "SW1A 1AA" in content  # Data row


@pytest.mark.asyncio
async def test_webhook_rejects_missing_signature(client: AsyncClient):
    """Webhook endpoint rejects requests without valid Stripe signature."""
    resp = await client.post(
        "/api/v1/subscriptions/webhook",
        content=b'{}',
        headers={"stripe-signature": "invalid"},
    )
    # Either 503 (no webhook secret) or 400 (invalid sig)
    assert resp.status_code in (400, 503)
