"""Health endpoint tests."""

import pytest
from httpx import ASGITransport, AsyncClient

from app.main import app as fastapi_app


@pytest.mark.asyncio
async def test_health_endpoint():
    transport = ASGITransport(app=fastapi_app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "version" in data
