"""Tabelas e esquemas da API.

Perfis:
- responsavel: vê só as crianças ligadas a ele, os registros delas e os avisos da turma delas;
- educador: registra rotina e saúde, publica avisos e eventos;
- admin: tudo o que o educador faz, mais cadastro de usuários e crianças.
"""
from datetime import date, datetime
from enum import Enum
from typing import Optional

from sqlmodel import Field, SQLModel


class Perfil(str, Enum):
    responsavel = "responsavel"
    educador = "educador"
    admin = "admin"


# ---------- usuários ----------
class UsuarioBase(SQLModel):
    nome: str
    email: str = Field(index=True, unique=True)
    perfil: Perfil = Perfil.responsavel


class Usuario(UsuarioBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    senha_hash: str
    ativo: bool = True
    criado_em: datetime = Field(default_factory=datetime.now)


class UsuarioCreate(UsuarioBase):
    senha: str = Field(min_length=6)


class UsuarioRead(UsuarioBase):
    id: int
    ativo: bool


# ---------- crianças ----------
class CriancaBase(SQLModel):
    nome: str
    nascimento: date
    turma: str


class Crianca(CriancaBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)


class CriancaCreate(CriancaBase):
    pass


class CriancaRead(CriancaBase):
    id: int


class Vinculo(SQLModel, table=True):
    """Liga um responsável a uma criança (muitos para muitos)."""
    responsavel_id: int = Field(foreign_key="usuario.id", primary_key=True)
    crianca_id: int = Field(foreign_key="crianca.id", primary_key=True)


# ---------- avisos ----------
class AvisoBase(SQLModel):
    titulo: str = Field(min_length=1)
    conteudo: str = Field(min_length=1)
    turma: Optional[str] = None  # None = para todas as turmas


class Aviso(AvisoBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    autor_id: int = Field(foreign_key="usuario.id")
    criado_em: datetime = Field(default_factory=datetime.now)
    atualizado_em: Optional[datetime] = None


class AvisoCreate(AvisoBase):
    pass


class AvisoUpdate(SQLModel):
    titulo: Optional[str] = None
    conteudo: Optional[str] = None
    turma: Optional[str] = None


class AvisoRead(AvisoBase):
    id: int
    autor_id: int
    criado_em: datetime
    atualizado_em: Optional[datetime]


# ---------- rotina ----------
class RotinaBase(SQLModel):
    crianca_id: int = Field(foreign_key="crianca.id")
    dia: date = Field(default_factory=date.today)
    alimentacao: str = ""
    sono: str = ""
    atividades: str = ""
    observacoes: Optional[str] = None


class Rotina(RotinaBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    autor_id: int = Field(foreign_key="usuario.id")


class RotinaCreate(RotinaBase):
    pass


class RotinaRead(RotinaBase):
    id: int
    autor_id: int


# ---------- saúde ----------
class SaudeBase(SQLModel):
    crianca_id: int = Field(foreign_key="crianca.id")
    momento: datetime = Field(default_factory=datetime.now)
    tipo: str = "observacao"  # medicacao | sintoma | observacao
    descricao: str = Field(min_length=1)
    temperatura: Optional[float] = Field(default=None, ge=30, le=45)


class Saude(SaudeBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    autor_id: int = Field(foreign_key="usuario.id")


class SaudeCreate(SaudeBase):
    pass


class SaudeRead(SaudeBase):
    id: int
    autor_id: int


# ---------- calendário ----------
class EventoBase(SQLModel):
    titulo: str = Field(min_length=1)
    descricao: str = ""
    inicio: date
    fim: Optional[date] = None
    tipo: str = "evento"  # evento | feriado | reuniao | cardapio


class Evento(EventoBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)


class EventoCreate(EventoBase):
    pass


class EventoRead(EventoBase):
    id: int
