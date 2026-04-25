"""Tests for GET /api/v1/me/usage.

State coverage:
  trial_available  — free user, property_count < free_max_properties
  trial_near_limit — free user, property_count == free_max_properties - 1
  trial_complete   — free user, property_count == free_max_properties
  paid             — paid user, unlimited

Regression assertions:
  - Response NEVER contains marketing copy ("See the difference",
    "Your free trial is almost used", "Golden retriever", etc.)
  - No before/after sample sections surfaced through the API
  - Unauthenticated request is rejected (401)
"""

import pytest
from httpx import AsyncClient


PROPERTY_PAYLOAD = {
    "postcode": "SW1A 1AA",
    "bedrooms": 2,
    "asking_price": "250000.00",
}

FREE_MAX = 3  # mirrors settings.free_max_properties


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

async def _add_properties(client: AsyncClient, headers: dict, count: int):
    for i in range(count):
        resp = await client.post(
            "/api/v1/properties",
            json={**PROPERTY_PAYLOAD, "postcode": f"E{i}C 1AA"},
            headers=headers,
        )
        assert resp.status_code == 201


# ---------------------------------------------------------------------------
# Auth guard
# ---------------------------------------------------------------------------

@pytest.mark.asyncio
async def test_usage_unauthenticated(client: AsyncClient):
    # HTTPBearer returns 403 when no Authorization header is supplied
    resp = await client.get("/api/v1/me/usage")
    assert resp.status_code == 403


# ---------------------------------------------------------------------------
# trial_available — free tier, slots still open
# ---------------------------------------------------------------------------

@pytest.mark.asyncio
async def test_usage_trial_available_zero_properties(client: AsyncClient, auth_headers: dict):
    resp = await client.get("/api/v1/me/usage", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()

    assert data["subscription_tier"] == "free"
    assert data["property_count"] == 0
    assert data["property_limit"] == FREE_MAX
    assert data["properties_remaining"] == FREE_MAX

    # No marketing strings in any API response
    raw = resp.text
    assert "See the difference" not in raw
    assert "Your free trial is almost used" not in raw
    assert "Golden retriever" not in raw
    assert "Review your first results" not in raw
    assert "Fix 2 images in seconds" not in raw
    assert "Saves hours of manual work" not in raw
    assert "unlock 50 generations" not in raw


@pytest.mark.asyncio
async def test_usage_trial_available_two_properties(client: AsyncClient, auth_headers: dict):
    await _add_properties(client, auth_headers, 2)

    resp = await client.get("/api/v1/me/usage", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()

    assert data["subscription_tier"] == "free"
    assert data["property_count"] == 2
    assert data["property_limit"] == FREE_MAX
    assert data["properties_remaining"] == 1  # near limit


# ---------------------------------------------------------------------------
# trial_near_limit — free tier, exactly one slot left
# ---------------------------------------------------------------------------

@pytest.mark.asyncio
async def test_usage_trial_near_limit(client: AsyncClient, auth_headers: dict):
    await _add_properties(client, auth_headers, FREE_MAX - 1)

    resp = await client.get("/api/v1/me/usage", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()

    assert data["properties_remaining"] == 1
    assert data["property_count"] == FREE_MAX - 1


# ---------------------------------------------------------------------------
# trial_complete — free user, at the limit
# ---------------------------------------------------------------------------

@pytest.mark.asyncio
async def test_usage_trial_complete(client: AsyncClient, auth_headers: dict):
    await _add_properties(client, auth_headers, FREE_MAX)

    resp = await client.get("/api/v1/me/usage", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()

    assert data["subscription_tier"] == "free"
    assert data["property_count"] == FREE_MAX
    assert data["property_limit"] == FREE_MAX
    assert data["properties_remaining"] == 0  # at limit — conversion CTA should appear

    # Conversion CTA is signalled by remaining == 0; no marketing section in payload
    raw = resp.text
    assert "See the difference" not in raw
    assert "before/after" not in raw.lower()


# ---------------------------------------------------------------------------
# paid tier — unlimited, no limit fields
# ---------------------------------------------------------------------------

@pytest.mark.asyncio
async def test_usage_paid_unlimited(client: AsyncClient, paid_auth_headers: dict):
    resp = await client.get("/api/v1/me/usage", headers=paid_auth_headers)
    assert resp.status_code == 200
    data = resp.json()

    assert data["subscription_tier"] == "paid"
    assert data["property_count"] == 0
    assert data["property_limit"] is None       # unlimited
    assert data["properties_remaining"] is None  # unlimited


@pytest.mark.asyncio
async def test_usage_paid_unlimited_with_properties(client: AsyncClient, paid_auth_headers: dict):
    # Add more than the free limit — paid tier should report no cap
    await _add_properties(client, paid_auth_headers, FREE_MAX + 2)

    resp = await client.get("/api/v1/me/usage", headers=paid_auth_headers)
    assert resp.status_code == 200
    data = resp.json()

    assert data["subscription_tier"] == "paid"
    assert data["property_count"] == FREE_MAX + 2
    assert data["property_limit"] is None
    assert data["properties_remaining"] is None
