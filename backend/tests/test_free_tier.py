"""Free-tier enforcement tests."""

import pytest
from httpx import AsyncClient


PROPERTY_PAYLOAD = {
    "postcode": "SW1A 1AA",
    "bedrooms": 2,
    "asking_price": "250000.00",
}


@pytest.mark.asyncio
async def test_free_tier_allows_three_properties(client: AsyncClient, auth_headers: dict):
    for i in range(3):
        resp = await client.post(
            "/api/v1/properties",
            json={**PROPERTY_PAYLOAD, "postcode": f"SW1A {i}AA"},
            headers=auth_headers,
        )
        assert resp.status_code == 201


@pytest.mark.asyncio
async def test_free_tier_blocks_fourth_property(client: AsyncClient, auth_headers: dict):
    for i in range(3):
        await client.post(
            "/api/v1/properties",
            json={**PROPERTY_PAYLOAD, "postcode": f"EC{i}A 1BB"},
            headers=auth_headers,
        )
    resp = await client.post(
        "/api/v1/properties",
        json=PROPERTY_PAYLOAD,
        headers=auth_headers,
    )
    assert resp.status_code == 403
    assert "Free tier" in resp.json()["detail"]


@pytest.mark.asyncio
async def test_paid_tier_unlimited(client: AsyncClient, paid_auth_headers: dict):
    for i in range(5):
        resp = await client.post(
            "/api/v1/properties",
            json={**PROPERTY_PAYLOAD, "postcode": f"W{i}C 2HN"},
            headers=paid_auth_headers,
        )
        assert resp.status_code == 201
