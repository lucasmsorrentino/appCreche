from fastapi import APIRouter, HTTPException, status
from sqlmodel import select

from ..deps import AdminDep, SessionDep
from ..models import Usuario, UsuarioCreate, UsuarioRead
from ..security import hash_senha

router = APIRouter(prefix="/usuarios", tags=["usuários"])


@router.get("", response_model=list[UsuarioRead])
def listar(session: SessionDep, _: AdminDep):
    return session.exec(select(Usuario).order_by(Usuario.nome)).all()


@router.post("", response_model=UsuarioRead, status_code=status.HTTP_201_CREATED)
def criar(dados: UsuarioCreate, session: SessionDep, _: AdminDep):
    email = dados.email.strip().lower()
    if session.exec(select(Usuario).where(Usuario.email == email)).first():
        raise HTTPException(status.HTTP_409_CONFLICT, "Já existe um usuário com esse e-mail")
    usuario = Usuario(nome=dados.nome, email=email, perfil=dados.perfil, senha_hash=hash_senha(dados.senha))
    session.add(usuario)
    session.commit()
    session.refresh(usuario)
    return usuario
