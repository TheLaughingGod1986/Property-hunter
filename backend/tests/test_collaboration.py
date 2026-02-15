"""Collaboration tests: groups, ratings, alignment, photos, access control."""

import io

import pytest
from httpx import AsyncClient


PROPERTY_PAYLOAD = {
    "postcode": "SW1A 1AA",
    "bedrooms": 2,
    "asking_price": "250000.00",
}


# --- Group Tests ---

@pytest.mark.asyncio
async def test_create_group(client: AsyncClient, paid_auth_headers: dict):
    resp = await client.post("/api/v1/groups", json={"name": "Test Group"}, headers=paid_auth_headers)
    assert resp.status_code == 201
    data = resp.json()
    assert data["name"] == "Test Group"
    assert len(data["members"]) == 1
    assert data["members"][0]["role"] == "owner"


@pytest.mark.asyncio
async def test_free_user_cannot_create_group(client: AsyncClient, auth_headers: dict):
    resp = await client.post("/api/v1/groups", json={"name": "Nope"}, headers=auth_headers)
    assert resp.status_code == 403


@pytest.mark.asyncio
async def test_invite_member(client: AsyncClient, paid_auth_headers: dict, paid_user_2):
    # Create group
    await client.post("/api/v1/groups", json={"name": "Collab"}, headers=paid_auth_headers)
    # Invite
    resp = await client.post(
        "/api/v1/groups/invite",
        json={"email": paid_user_2.email},
        headers=paid_auth_headers,
    )
    assert resp.status_code == 200
    assert len(resp.json()["members"]) == 2


@pytest.mark.asyncio
async def test_get_group(client: AsyncClient, paid_auth_headers: dict):
    await client.post("/api/v1/groups", json={"name": "My Group"}, headers=paid_auth_headers)
    resp = await client.get("/api/v1/groups", headers=paid_auth_headers)
    assert resp.status_code == 200
    assert resp.json()["name"] == "My Group"


@pytest.mark.asyncio
async def test_duplicate_group_creation_blocked(client: AsyncClient, paid_auth_headers: dict):
    await client.post("/api/v1/groups", json={"name": "First"}, headers=paid_auth_headers)
    resp = await client.post("/api/v1/groups", json={"name": "Second"}, headers=paid_auth_headers)
    assert resp.status_code == 409


# --- Rating Tests ---

@pytest.mark.asyncio
async def test_rate_property(client: AsyncClient, paid_auth_headers: dict):
    # Create property
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    # Rate it
    resp = await client.post(
        f"/api/v1/properties/{prop_id}/ratings",
        json={"rating": 8, "note": "Great location"},
        headers=paid_auth_headers,
    )
    assert resp.status_code == 201
    assert resp.json()["rating"] == 8


@pytest.mark.asyncio
async def test_upsert_rating(client: AsyncClient, paid_auth_headers: dict):
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    # Rate
    await client.post(
        f"/api/v1/properties/{prop_id}/ratings",
        json={"rating": 5},
        headers=paid_auth_headers,
    )
    # Update
    resp = await client.post(
        f"/api/v1/properties/{prop_id}/ratings",
        json={"rating": 9, "note": "Changed my mind"},
        headers=paid_auth_headers,
    )
    assert resp.status_code == 201
    assert resp.json()["rating"] == 9


@pytest.mark.asyncio
async def test_get_ratings(client: AsyncClient, paid_auth_headers: dict):
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    await client.post(
        f"/api/v1/properties/{prop_id}/ratings",
        json={"rating": 7},
        headers=paid_auth_headers,
    )
    resp = await client.get(f"/api/v1/properties/{prop_id}/ratings", headers=paid_auth_headers)
    assert resp.status_code == 200
    assert len(resp.json()) >= 1


@pytest.mark.asyncio
async def test_alignment_score(client: AsyncClient, paid_auth_headers: dict, paid_auth_headers_2: dict, paid_user_2):
    # Create group + invite partner
    await client.post("/api/v1/groups", json={"name": "Partners"}, headers=paid_auth_headers)
    await client.post("/api/v1/groups/invite", json={"email": paid_user_2.email}, headers=paid_auth_headers)

    # Create property
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    # Both rate
    await client.post(f"/api/v1/properties/{prop_id}/ratings", json={"rating": 8}, headers=paid_auth_headers)
    await client.post(f"/api/v1/properties/{prop_id}/ratings", json={"rating": 7}, headers=paid_auth_headers_2)

    # Check alignment
    resp = await client.get(f"/api/v1/properties/{prop_id}/ratings/alignment", headers=paid_auth_headers)
    assert resp.status_code == 200
    data = resp.json()
    assert data["aligned"] is True  # variance of 8,7 = 0.5
    assert len(data["ratings"]) == 2


# --- Photo Tests ---

@pytest.mark.asyncio
async def test_upload_photo(client: AsyncClient, paid_auth_headers: dict):
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    resp = await client.post(
        f"/api/v1/properties/{prop_id}/photos",
        data={"caption": "Front of house"},
        files={"file": ("photo.jpg", io.BytesIO(b"fake-image-data"), "image/jpeg")},
        headers=paid_auth_headers,
    )
    assert resp.status_code == 201
    assert resp.json()["caption"] == "Front of house"
    assert "image_url" in resp.json()


@pytest.mark.asyncio
async def test_free_user_cannot_upload_photo(client: AsyncClient, auth_headers: dict):
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=auth_headers)
    prop_id = prop_resp.json()["id"]

    resp = await client.post(
        f"/api/v1/properties/{prop_id}/photos",
        files={"file": ("photo.jpg", io.BytesIO(b"fake"), "image/jpeg")},
        headers=auth_headers,
    )
    assert resp.status_code == 403


@pytest.mark.asyncio
async def test_list_photos(client: AsyncClient, paid_auth_headers: dict):
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    await client.post(
        f"/api/v1/properties/{prop_id}/photos",
        files={"file": ("photo.jpg", io.BytesIO(b"fake"), "image/jpeg")},
        headers=paid_auth_headers,
    )
    resp = await client.get(f"/api/v1/properties/{prop_id}/photos", headers=paid_auth_headers)
    assert resp.status_code == 200
    assert len(resp.json()) >= 1


@pytest.mark.asyncio
async def test_invalid_file_type_rejected(client: AsyncClient, paid_auth_headers: dict):
    prop_resp = await client.post("/api/v1/properties", json=PROPERTY_PAYLOAD, headers=paid_auth_headers)
    prop_id = prop_resp.json()["id"]

    resp = await client.post(
        f"/api/v1/properties/{prop_id}/photos",
        files={"file": ("doc.pdf", io.BytesIO(b"fake"), "application/pdf")},
        headers=paid_auth_headers,
    )
    assert resp.status_code == 400
