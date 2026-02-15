"""Intelligence enhancement tests."""

import pytest
from httpx import AsyncClient


PROPERTY_PAYLOAD = {
    "postcode": "SW1A 1AA",
    "bedrooms": 2,
    "asking_price": "250000.00",
}

PROPERTY_PAYLOAD_2 = {
    "postcode": "SW1A 2BB",
    "bedrooms": 3,
    "asking_price": "350000.00",
}


@pytest.mark.asyncio
async def test_area_stats(client: AsyncClient, paid_auth_headers: dict):
    """Area stats should reflect stored properties."""
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD_2, headers=paid_auth_headers)

    resp = await client.get("/api/v1/intelligence/area/SW1A 1AA", headers=paid_auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["postcode_prefix"] == "SW1A"
    assert data["property_count"] == 2
    assert data["avg_price"] is not None


@pytest.mark.asyncio
async def test_area_price_per_bedroom(client: AsyncClient, paid_auth_headers: dict):
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD_2, headers=paid_auth_headers)

    resp = await client.get("/api/v1/intelligence/area/SW1A 1AA", headers=paid_auth_headers)
    data = resp.json()
    assert data["price_per_bedroom"] is not None
    ppb = float(data["price_per_bedroom"])
    assert ppb > 0


@pytest.mark.asyncio
async def test_price_position(client: AsyncClient, paid_auth_headers: dict):
    """Price position should show over/under/at area average."""
    # Create two properties for area context
    resp1 = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD_2, headers=paid_auth_headers)
    prop_id = resp1.json()["id"]

    resp = await client.get(f"/api/v1/intelligence/position/{prop_id}", headers=paid_auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["position"] is not None  # Should be "under" since 250k < avg of 300k


@pytest.mark.asyncio
async def test_price_change_tracking(client: AsyncClient, paid_auth_headers: dict):
    """Price changes should be recorded when asking_price is updated."""
    resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = resp.json()["id"]

    # Update price
    await client.patch(
        f"/api/v1/properties/{prop_id}",
        json={"asking_price": "240000.00"},
        headers=paid_auth_headers,
    )

    # Check history
    hist_resp = await client.get(
        f"/api/v1/intelligence/price-history/{prop_id}",
        headers=paid_auth_headers,
    )
    assert hist_resp.status_code == 200
    changes = hist_resp.json()
    assert len(changes) == 1
    assert changes[0]["old_price"] == "250000.00"
    assert changes[0]["new_price"] == "240000.00"


@pytest.mark.asyncio
async def test_multiple_price_changes(client: AsyncClient, paid_auth_headers: dict):
    resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = resp.json()["id"]

    await client.patch(f"/api/v1/properties/{prop_id}", json={"asking_price": "240000.00"}, headers=paid_auth_headers)
    await client.patch(f"/api/v1/properties/{prop_id}", json={"asking_price": "230000.00"}, headers=paid_auth_headers)

    hist_resp = await client.get(f"/api/v1/intelligence/price-history/{prop_id}", headers=paid_auth_headers)
    assert len(hist_resp.json()) == 2


@pytest.mark.asyncio
async def test_empty_area_returns_nulls(client: AsyncClient, auth_headers: dict):
    resp = await client.get("/api/v1/intelligence/area/ZZ99 9ZZ", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["property_count"] == 0
    assert data["avg_price"] is None
