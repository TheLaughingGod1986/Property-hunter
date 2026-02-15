"""Group and collaboration endpoints."""

import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.core.entitlements import require_paid
from app.db.session import get_session
from app.models.collaboration import AuditLog, Group, GroupRole, Membership
from app.models.user import User
from app.schemas.collaboration import (
    GroupCreate,
    GroupResponse,
    InviteRequest,
    MemberResponse,
)

router = APIRouter(prefix="/groups", tags=["groups"])


async def _get_user_group(user: User, session: AsyncSession) -> Group | None:
    """Get the group the user belongs to (either as owner or member)."""
    # Check ownership first
    result = await session.execute(
        select(Group).where(Group.owner_id == user.id)
    )
    group = result.scalar_one_or_none()
    if group:
        return group

    # Check membership
    result = await session.execute(
        select(Membership).where(Membership.user_id == user.id)
    )
    membership = result.scalar_one_or_none()
    if membership:
        result = await session.execute(
            select(Group).where(Group.id == membership.group_id)
        )
        return result.scalar_one_or_none()
    return None


async def _build_group_response(group: Group, session: AsyncSession) -> GroupResponse:
    """Build a full group response with members."""
    result = await session.execute(
        select(Membership).where(Membership.group_id == group.id)
    )
    memberships = result.scalars().all()

    members = []
    # Add owner
    owner_result = await session.execute(select(User).where(User.id == group.owner_id))
    owner = owner_result.scalar_one()
    members.append(MemberResponse(
        user_id=owner.id, email=owner.email, role=GroupRole.owner, joined_at=group.created_at
    ))

    for m in memberships:
        if m.user_id == group.owner_id:
            continue
        user_result = await session.execute(select(User).where(User.id == m.user_id))
        u = user_result.scalar_one_or_none()
        if u:
            members.append(MemberResponse(
                user_id=u.id, email=u.email, role=m.role, joined_at=m.joined_at
            ))

    return GroupResponse(
        id=group.id,
        name=group.name,
        owner_id=group.owner_id,
        created_at=group.created_at,
        members=members,
    )


@router.post("", response_model=GroupResponse, status_code=status.HTTP_201_CREATED)
async def create_group(
    body: GroupCreate,
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """Create a new collaboration group (paid feature)."""
    existing = await _get_user_group(user, session)
    if existing:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Already in a group")

    group = Group(name=body.name, owner_id=user.id)
    session.add(group)
    # Auto-add owner as member
    membership = Membership(user_id=user.id, group_id=group.id, role=GroupRole.owner)
    session.add(membership)
    await session.commit()
    await session.refresh(group)
    return await _build_group_response(group, session)


@router.get("", response_model=GroupResponse)
async def get_my_group(
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """Get the current user's group."""
    group = await _get_user_group(user, session)
    if not group:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No group found")
    return await _build_group_response(group, session)


@router.post("/invite", response_model=GroupResponse)
async def invite_member(
    body: InviteRequest,
    user: User = Depends(require_paid),
    session: AsyncSession = Depends(get_session),
):
    """Invite a user to the group by email (owner only)."""
    result = await session.execute(select(Group).where(Group.owner_id == user.id))
    group = result.scalar_one_or_none()
    if not group:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Only group owners can invite")

    # Find invitee
    invitee_result = await session.execute(select(User).where(User.email == body.email))
    invitee = invitee_result.scalar_one_or_none()
    if not invitee:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    # Check not already member
    existing = await session.execute(
        select(Membership).where(
            Membership.user_id == invitee.id,
            Membership.group_id == group.id,
        )
    )
    if existing.scalar_one_or_none():
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="User already in group")

    membership = Membership(user_id=invitee.id, group_id=group.id, role=GroupRole.member)
    session.add(membership)
    await session.commit()
    return await _build_group_response(group, session)
