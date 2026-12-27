from fastapi import APIRouter, status
from sqlmodel import select

from ..deps import EquipeDep, SessionDep, UsuarioDep, exige_acesso_crianca
from ..models import Saude, SaudeCreate, SaudeRead

router = APIRouter(prefix="/criancas/{crianca_id}/saude", tags=["saúde"])


@router.get("", response_model=list[SaudeRead])
def listar(crianca_id: int, session: SessionDep, usuario: UsuarioDep):
    exige_acesso_crianca(session, usuario, crianca_id)
    q = select(Saude).where(Saude.crianca_id == crianca_id).order_by(Saude.momento.desc())
    return session.exec(q).all()


@router.post("", response_model=SaudeRead, status_code=status.HTTP_201_CREATED)
def registrar(crianca_id: int, dados: SaudeCreate, session: SessionDep, usuario: EquipeDep):
    exige_acesso_crianca(session, usuario, crianca_id)
    registro = Saude(**dados.model_dump(exclude={"crianca_id"}), crianca_id=crianca_id, autor_id=usuario.id)
    session.add(registro)
    session.commit()
    session.refresh(registro)
    return registro
