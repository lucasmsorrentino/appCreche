from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlmodel import Session, select

from .config import settings
from .db import create_db_and_tables, engine
from .routers import auth, avisos, calendario, criancas, rotinas, saude, usuarios


@asynccontextmanager
async def lifespan(app: FastAPI):
    create_db_and_tables()
    if settings.seed_demo:
        from .seed import popular

        with Session(engine) as s:
            popular(s)
    yield


app = FastAPI(
    title="CMEI Conecta API",
    version="0.2.0",
    description="Agenda digital entre creche (CMEI) e famílias: avisos, rotina, saúde e calendário.",
    lifespan=lifespan,
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_methods=["*"],
    allow_headers=["*"],
)

for r in (auth, usuarios, criancas, avisos, rotinas, saude, calendario):
    app.include_router(r.router)


@app.get("/saude-api", tags=["status"])
def status_api():
    with Session(engine) as s:
        s.exec(select(1)).one()
    return {"status": "ok", "versao": app.version}
