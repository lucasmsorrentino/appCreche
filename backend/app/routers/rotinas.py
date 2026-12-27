from datetime import date
from typing import Optional

from fastapi import APIRouter, status
from sqlmodel import select

from ..deps import EquipeDep, SessionDep, UsuarioDep, exige_acesso_crianca
from ..models import Rotina, RotinaCreate, RotinaRead

router = APIRouter(prefix="/criancas/{crianca_id}/rotinas", tags=["rotina"])


@router.get("", response_model=list[RotinaRead])
def listar(crianca_id: int, session: SessionDep, usuario: UsuarioDep, dia: Optional[date] = None):
    exige_acesso_crianca(session, usuario, crianca_id)
    q = select(Rotina).where(Rotina.crianca_id == crianca_id).order_by(Rotina.dia.desc())
    if dia:
        q = q.where(Rotina.dia == dia)
    return session.exec(q).all()


@router.post("", response_model=RotinaRead, status_code=status.HTTP_201_CREATED)
def registrar(crianca_id: int, dados: RotinaCreate, session: SessionDep, usuario: EquipeDep):
    exige_acesso_crianca(session, usuario, crianca_id)
    rotina = Rotina(**dados.model_dump(exclude={"crianca_id"}), crianca_id=crianca_id, autor_id=usuario.id)
    session.add(rotina)
    session.commit()
    session.refresh(rotina)
    return rotina
