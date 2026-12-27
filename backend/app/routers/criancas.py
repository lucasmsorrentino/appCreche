from fastapi import APIRouter, HTTPException, status

from ..deps import AdminDep, SessionDep, UsuarioDep, criancas_visiveis, exige_acesso_crianca
from ..models import Crianca, CriancaCreate, CriancaRead, Perfil, Usuario, Vinculo

router = APIRouter(prefix="/criancas", tags=["crianças"])


@router.get("", response_model=list[CriancaRead])
def listar(session: SessionDep, usuario: UsuarioDep):
    """Responsáveis veem só as próprias crianças; a equipe vê todas."""
    return criancas_visiveis(session, usuario)


@router.get("/{crianca_id}", response_model=CriancaRead)
def detalhe(crianca_id: int, session: SessionDep, usuario: UsuarioDep):
    return exige_acesso_crianca(session, usuario, crianca_id)


@router.post("", response_model=CriancaRead, status_code=status.HTTP_201_CREATED)
def criar(dados: CriancaCreate, session: SessionDep, _: AdminDep):
    crianca = Crianca.model_validate(dados)
    session.add(crianca)
    session.commit()
    session.refresh(crianca)
    return crianca


@router.put("/{crianca_id}/responsaveis/{responsavel_id}", status_code=status.HTTP_204_NO_CONTENT)
def vincular(crianca_id: int, responsavel_id: int, session: SessionDep, _: AdminDep):
    crianca, resp = session.get(Crianca, crianca_id), session.get(Usuario, responsavel_id)
    if not crianca or not resp:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Criança ou responsável não encontrado")
    if resp.perfil != Perfil.responsavel:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_ENTITY, "O usuário não é um responsável")
    if not session.get(Vinculo, (responsavel_id, crianca_id)):
        session.add(Vinculo(responsavel_id=responsavel_id, crianca_id=crianca_id))
        session.commit()
