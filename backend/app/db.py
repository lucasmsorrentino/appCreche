from collections.abc import Iterator

from sqlmodel import Session, SQLModel, create_engine
from sqlalchemy.pool import StaticPool

from .config import settings


def make_engine(url: str):
    if url.startswith("sqlite"):
        kwargs = {"connect_args": {"check_same_thread": False}}
        if url in ("sqlite://", "sqlite:///:memory:"):
            kwargs["poolclass"] = StaticPool
        return create_engine(url, **kwargs)
    return create_engine(url)


engine = make_engine(settings.database_url)


def create_db_and_tables(bind=None) -> None:
    from . import models  # noqa: F401  (registra as tabelas)

    SQLModel.metadata.create_all(bind or engine)


def get_session() -> Iterator[Session]:
    with Session(engine) as session:
        yield session
