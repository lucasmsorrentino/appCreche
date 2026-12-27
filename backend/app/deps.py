from typing import Annotated

from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlmodel import Session, select

from .db import get_session
from .models import Crianca, Perfil, Usuario, Vinculo
from .security import le_token

oauth2 = OAuth2PasswordBearer(tokenUrl="/token")

SessionDep = Annotated[Session, Depends(get_session)]


def usuario_atual(session: SessionDep, token: Annotated[str, Depends(oauth2)]) -> Usuario:
    uid = le_token(token)
    usuario = session.get(Usuario, uid) if uid else None
    if not usuario or not usuario.ativo:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Sessão inválida ou expirada",
                            headers={"WWW-Authenticate": "Bearer"})
    return usuario


UsuarioDep = Annotated[Usuario, Depends(usuario_atual)]


def equipe(usuario: UsuarioDep) -> Usuario:
    if usuario.perfil == Perfil.responsavel:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Só a equipe do CMEI pode fazer isso")
    return usuario


def admin(usuario: UsuarioDep) -> Usuario:
    if usuario.perfil != Perfil.admin:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Só a administração pode fazer isso")
    return usuario


EquipeDep = Annotated[Usuario, Depends(equipe)]
AdminDep = Annotated[Usuario, Depends(admin)]


def criancas_visiveis(session: Session, usuario: Usuario) -> list[Crianca]:
    if usuario.perfil != Perfil.responsavel:
        return list(session.exec(select(Crianca).order_by(Crianca.turma, Crianca.nome)))
    q = (select(Crianca).join(Vinculo, Vinculo.crianca_id == Crianca.id)
         .where(Vinculo.responsavel_id == usuario.id).order_by(Crianca.nome))
    return list(session.exec(q))


def exige_acesso_crianca(session: Session, usuario: Usuario, crianca_id: int) -> Crianca:
    crianca = session.get(Crianca, crianca_id)
    if not crianca:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Criança não encontrada")
    if usuario.perfil == Perfil.responsavel and not session.get(Vinculo, (usuario.id, crianca_id)):
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Criança não encontrada")
    return crianca
