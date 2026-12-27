from datetime import datetime

from fastapi import APIRouter, HTTPException, status
from sqlmodel import or_, select

from ..deps import EquipeDep, SessionDep, UsuarioDep, criancas_visiveis
from ..models import Aviso, AvisoCreate, AvisoRead, AvisoUpdate, Perfil

router = APIRouter(prefix="/avisos", tags=["avisos"])


@router.get("", response_model=list[AvisoRead])
def listar(session: SessionDep, usuario: UsuarioDep):
    """Mais recentes primeiro. Responsáveis veem os avisos gerais e os da turma dos filhos."""
    q = select(Aviso).order_by(Aviso.criado_em.desc())
    if usuario.perfil == Perfil.responsavel:
        turmas = {c.turma for c in criancas_visiveis(session, usuario)}
        q = q.where(or_(Aviso.turma.is_(None), Aviso.turma.in_(turmas)))
    return session.exec(q).all()


@router.post("", response_model=AvisoRead, status_code=status.HTTP_201_CREATED)
def criar(dados: AvisoCreate, session: SessionDep, usuario: EquipeDep):
    aviso = Aviso(**dados.model_dump(), autor_id=usuario.id)
    session.add(aviso)
    session.commit()
    session.refresh(aviso)
    return aviso


@router.patch("/{aviso_id}", response_model=AvisoRead)
def editar(aviso_id: int, dados: AvisoUpdate, session: SessionDep, _: EquipeDep):
    aviso = session.get(Aviso, aviso_id)
    if not aviso:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Aviso não encontrado")
    for campo, valor in dados.model_dump(exclude_unset=True).items():
        setattr(aviso, campo, valor)
    aviso.atualizado_em = datetime.now()
    session.add(aviso)
    session.commit()
    session.refresh(aviso)
    return aviso


@router.delete("/{aviso_id}", status_code=status.HTTP_204_NO_CONTENT)
def apagar(aviso_id: int, session: SessionDep, _: EquipeDep):
    aviso = session.get(Aviso, aviso_id)
    if not aviso:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Aviso não encontrado")
    session.delete(aviso)
    session.commit()
