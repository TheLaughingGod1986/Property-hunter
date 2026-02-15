"""Export endpoints (paid tier only)."""

import csv
import io

from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.core.entitlements import require_paid
from app.db.session import get_session
from app.models.property import AnalysisSnapshot, Property
from app.models.user import User

router = APIRouter(prefix="/export", tags=["export"])


@router.get("/properties/csv")
async def export_properties_csv(
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """Export all properties as CSV (paid feature)."""
    result = await session.execute(
        select(Property).where(Property.user_id == user.id).order_by(Property.created_at.desc())
    )
    properties = result.scalars().all()

    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow([
        "Address", "Postcode", "Bedrooms", "Asking Price", "Status",
        "Investment Score", "Gross Yield", "Data Confidence", "Created",
    ])

    for prop in properties:
        snap_result = await session.execute(
            select(AnalysisSnapshot)
            .where(AnalysisSnapshot.property_id == prop.id)
            .order_by(AnalysisSnapshot.created_at.desc())
            .limit(1)
        )
        snapshot = snap_result.scalar_one_or_none()

        writer.writerow([
            prop.address_line or "",
            prop.postcode,
            prop.bedrooms,
            str(prop.asking_price),
            prop.status.value,
            str(snapshot.investment_score) if snapshot else "",
            str(snapshot.gross_yield) if snapshot and snapshot.gross_yield else "",
            str(snapshot.data_confidence) if snapshot else "",
            prop.created_at.isoformat(),
        ])

    output.seek(0)
    return StreamingResponse(
        iter([output.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": "attachment; filename=properties.csv"},
    )
