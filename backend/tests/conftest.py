"""Shared test fixtures."""

import uuid

import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine, async_sessionmaker
from sqlmodel import SQLModel

from app.core.security import create_access_token, hash_password
from app.db.session import get_session
from app.main import app as fastapi_app
from app.models.user import User, SubscriptionTier
from app.models.property import Property, AnalysisSnapshot  # noqa: F401
from app.models.collaboration import Group, Membership, PropertyRating, PropertyPhoto, AuditLog  # noqa: F401
from app.models.price_history import PriceChange  # noqa: F401

TEST_DB_URL = "sqlite+aiosqlite://"


@pytest_asyncio.fixture
async def engine():
    eng = create_async_engine(TEST_DB_URL, echo=False)
    async with eng.begin() as conn:
        await conn.run_sync(SQLModel.metadata.create_all)
    yield eng
    async with eng.begin() as conn:
        await conn.run_sync(SQLModel.metadata.drop_all)
    await eng.dispose()


@pytest_asyncio.fixture
async def session(engine):
    factory = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    async with factory() as sess:
        yield sess


@pytest_asyncio.fixture
async def client(engine):
    """HTTP test client with its own DB session per request."""
    factory = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)

    async def _override():
        async with factory() as sess:
            yield sess

    fastapi_app.dependency_overrides[get_session] = _override
    transport = ASGITransport(app=fastapi_app)
    async with AsyncClient(transport=transport, base_url="http://test") as c:
        yield c
    fastapi_app.dependency_overrides.clear()


@pytest_asyncio.fixture
async def test_user(session) -> User:
    user = User(
        id=uuid.uuid4(),
        email=f"test-{uuid.uuid4().hex[:8]}@example.com",
        hashed_password=hash_password("testpass123"),
        subscription_tier=SubscriptionTier.free,
    )
    session.add(user)
    await session.commit()
    await session.refresh(user)
    return user


@pytest_asyncio.fixture
async def paid_user(session) -> User:
    user = User(
        id=uuid.uuid4(),
        email=f"paid-{uuid.uuid4().hex[:8]}@example.com",
        hashed_password=hash_password("testpass123"),
        subscription_tier=SubscriptionTier.paid,
    )
    session.add(user)
    await session.commit()
    await session.refresh(user)
    return user


@pytest.fixture
def auth_headers(test_user: User) -> dict:
    token = create_access_token(test_user.id)
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture
def paid_auth_headers(paid_user: User) -> dict:
    token = create_access_token(paid_user.id)
    return {"Authorization": f"Bearer {token}"}


@pytest_asyncio.fixture
async def paid_user_2(session) -> User:
    user = User(
        id=uuid.uuid4(),
        email=f"paid2-{uuid.uuid4().hex[:8]}@example.com",
        hashed_password=hash_password("testpass123"),
        subscription_tier=SubscriptionTier.paid,
    )
    session.add(user)
    await session.commit()
    await session.refresh(user)
    return user


@pytest.fixture
def paid_auth_headers_2(paid_user_2: User) -> dict:
    token = create_access_token(paid_user_2.id)
    return {"Authorization": f"Bearer {token}"}
