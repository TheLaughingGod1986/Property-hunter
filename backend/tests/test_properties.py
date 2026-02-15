"""Property CRUD and analysis endpoint tests."""

import pytest
from httpx import AsyncClient


PROPERTY_PAYLOAD = {
    "postcode": "SW1A 1AA",
    "bedrooms": 2,
    "asking_price": "250000.00",
    "monthly_rent_override": "1200.00",
    "estimated_value_override": "270000.00",
}


@pytest.mark.asyncio
async def test_create_property(client: AsyncClient, auth_headers: dict):
    resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    assert resp.status_code == 201
    data = resp.json()
    assert data["postcode"] == "SW1A 1AA"
    assert data["bedrooms"] == 2
    assert data["status"] == "watching"
    assert data["latest_analysis"] is not None
    assert float(data["latest_analysis"]["investment_score"]) > 0


@pytest.mark.asyncio
async def test_list_properties(client: AsyncClient, auth_headers: dict):
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    resp = await client.get("/api/v1/properties", headers=auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["total"] >= 1
    assert len(data["properties"]) >= 1


@pytest.mark.asyncio
async def test_get_property(client: AsyncClient, auth_headers: dict):
    create_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    prop_id = create_resp.json()["id"]
    resp = await client.get(f"/api/v1/properties/{prop_id}", headers=auth_headers)
    assert resp.status_code == 200
    assert resp.json()["id"] == prop_id


@pytest.mark.asyncio
async def test_update_property(client: AsyncClient, auth_headers: dict):
    create_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    prop_id = create_resp.json()["id"]
    resp = await client.patch(
        f"/api/v1/properties/{prop_id}",
        json={"status": "offer_made", "asking_price": "240000.00"},
        headers=auth_headers,
    )
    assert resp.status_code == 200
    assert resp.json()["status"] == "offer_made"
    assert resp.json()["asking_price"] == "240000.00"


@pytest.mark.asyncio
async def test_delete_property(client: AsyncClient, auth_headers: dict):
    create_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    prop_id = create_resp.json()["id"]
    resp = await client.delete(f"/api/v1/properties/{prop_id}", headers=auth_headers)
    assert resp.status_code == 204
    get_resp = await client.get(f"/api/v1/properties/{prop_id}", headers=auth_headers)
    assert get_resp.status_code == 404


@pytest.mark.asyncio
async def test_status_filter(client: AsyncClient, auth_headers: dict):
    await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    resp = await client.get("/api/v1/properties?status=watching", headers=auth_headers)
    assert resp.status_code == 200
    for prop in resp.json()["properties"]:
        assert prop["status"] == "watching"


@pytest.mark.asyncio
async def test_reanalyse_property(client: AsyncClient, auth_headers: dict):
    create_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    prop_id = create_resp.json()["id"]
    resp = await client.post(f"/api/v1/properties/{prop_id}/analyse", headers=auth_headers)
    assert resp.status_code == 200
    assert "investment_score" in resp.json()


@pytest.mark.asyncio
async def test_analysis_history(client: AsyncClient, auth_headers: dict):
    create_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    prop_id = create_resp.json()["id"]
    # Create another snapshot
    await client.post(f"/api/v1/properties/{prop_id}/analyse", headers=auth_headers)
    resp = await client.get(f"/api/v1/properties/{prop_id}/history", headers=auth_headers)
    assert resp.status_code == 200
    assert len(resp.json()) >= 2


@pytest.mark.asyncio
async def test_property_not_found(client: AsyncClient, auth_headers: dict):
    resp = await client.get("/api/v1/properties/00000000-0000-0000-0000-000000000000", headers=auth_headers)
    assert resp.status_code == 404


@pytest.mark.asyncio
async def test_unauthorized_access(client: AsyncClient):
    resp = await client.get("/api/v1/properties")
    assert resp.status_code == 403
