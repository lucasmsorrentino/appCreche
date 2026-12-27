from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from pydantic import BaseModel
from sqlmodel import select

from ..deps import SessionDep, UsuarioDep
from ..models import Usuario, UsuarioRead
from ..security import confere_senha, cria_token

router = APIRouter(tags=["autenticação"])


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


@router.post("/token", response_model=Token)
def entrar(session: SessionDep, form: Annotated[OAuth2PasswordRequestForm, Depends()]):
    """Login com e-mail (no campo username) e senha. Devolve um token JWT."""
    usuario = session.exec(select(Usuario).where(Usuario.email == form.username.strip().lower())).first()
    if not usuario or not usuario.ativo or not confere_senha(form.password, usuario.senha_hash):
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "E-mail ou senha incorretos")
    return Token(access_token=cria_token(usuario.id))


@router.get("/eu", response_model=UsuarioRead)
def eu(usuario: UsuarioDep):
    return usuario
