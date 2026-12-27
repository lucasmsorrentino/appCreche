import pytest
from fastapi.testclient import TestClient
from sqlmodel import Session, SQLModel

from app import db as app_db
from app.db import get_session, make_engine
from app.main import app
from app.seed import SENHA_DEMO, popular


@pytest.fixture()
def client():
    engine = make_engine("sqlite://")
    app_db.create_db_and_tables(engine)
    with Session(engine) as s:
        popular(s)

    def _session():
        with Session(engine) as s:
            yield s

    app.dependency_overrides[get_session] = _session
    app_db.engine = engine
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()
    SQLModel.metadata.drop_all(engine)


def entrar(client, email):
    r = client.post("/token", data={"username": email, "password": SENHA_DEMO})
    assert r.status_code == 200, r.text
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


@pytest.fixture()
def admin(client):
    return entrar(client, "direcao@exemplo.org")


@pytest.fixture()
def educador(client):
    return entrar(client, "helena@exemplo.org")


@pytest.fixture()
def responsavel(client):
    return entrar(client, "carla@exemplo.org")
