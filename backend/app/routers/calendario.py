from datetime import date
from typing import Optional

from fastapi import APIRouter, HTTPException, status
from sqlmodel import select

from ..deps import EquipeDep, SessionDep, UsuarioDep
from ..models import Evento, EventoCreate, EventoRead

router = APIRouter(prefix="/eventos", tags=["calendário"])


@router.get("", response_model=list[EventoRead])
def listar(session: SessionDep, _: UsuarioDep, desde: Optional[date] = None):
    q = select(Evento).order_by(Evento.inicio)
    if desde:
        q = q.where(Evento.inicio >= desde)
    return session.exec(q).all()


@router.post("", response_model=EventoRead, status_code=status.HTTP_201_CREATED)
def criar(dados: EventoCreate, session: SessionDep, _: EquipeDep):
    if dados.fim and dados.fim < dados.inicio:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_ENTITY, "O fim não pode ser antes do início")
    evento = Evento.model_validate(dados)
    session.add(evento)
    session.commit()
    session.refresh(evento)
    return evento


@router.delete("/{evento_id}", status_code=status.HTTP_204_NO_CONTENT)
def apagar(evento_id: int, session: SessionDep, _: EquipeDep):
    evento = session.get(Evento, evento_id)
    if not evento:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Evento não encontrado")
    session.delete(evento)
    session.commit()
