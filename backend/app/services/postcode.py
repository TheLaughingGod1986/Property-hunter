"""Postcode validation via Postcodes.io (free, public API)."""

from dataclasses import dataclass
from typing import Optional

import httpx

POSTCODES_IO_URL = "https://api.postcodes.io/postcodes"


@dataclass
class PostcodeInfo:
    postcode: str
    latitude: Optional[float]
    longitude: Optional[float]
    admin_district: Optional[str]
    region: Optional[str]
    valid: bool


async def validate_postcode(postcode: str) -> PostcodeInfo:
    """Validate and normalise a UK postcode using Postcodes.io."""
    clean = postcode.strip().upper()
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            resp = await client.get(f"{POSTCODES_IO_URL}/{clean}")
        if resp.status_code == 200:
            data = resp.json()["result"]
            return PostcodeInfo(
                postcode=data["postcode"],
                latitude=data.get("latitude"),
                longitude=data.get("longitude"),
                admin_district=data.get("admin_district"),
                region=data.get("region"),
                valid=True,
            )
    except Exception:
        pass
    return PostcodeInfo(
        postcode=clean,
        latitude=None,
        longitude=None,
        admin_district=None,
        region=None,
        valid=False,
    )
