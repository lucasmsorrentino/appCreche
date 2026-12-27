"""Dados fictícios para demonstração. Nomes e e-mails são inventados."""
from datetime import date, datetime, timedelta

from sqlmodel import Session, select

from .models import Aviso, Crianca, Evento, Perfil, Rotina, Saude, Usuario, Vinculo
from .security import hash_senha

SENHA_DEMO = "demo1234"


def popular(session: Session) -> bool:
    if session.exec(select(Usuario)).first():
        return False
    hoje = date.today()
    admin = Usuario(nome="Direção CMEI", email="direcao@exemplo.org", perfil=Perfil.admin, senha_hash=hash_senha(SENHA_DEMO))
    prof = Usuario(nome="Prof. Helena", email="helena@exemplo.org", perfil=Perfil.educador, senha_hash=hash_senha(SENHA_DEMO))
    mae = Usuario(nome="Carla Souza", email="carla@exemplo.org", perfil=Perfil.responsavel, senha_hash=hash_senha(SENHA_DEMO))
    session.add_all([admin, prof, mae])
    session.flush()
    ana = Crianca(nome="Ana Souza", nascimento=date(hoje.year - 3, 5, 12), turma="Maternal II")
    beto = Crianca(nome="Beto Souza", nascimento=date(hoje.year - 1, 9, 3), turma="Berçário")
    caio = Crianca(nome="Caio Lima", nascimento=date(hoje.year - 3, 2, 20), turma="Maternal II")
    session.add_all([ana, beto, caio])
    session.flush()
    session.add_all([Vinculo(responsavel_id=mae.id, crianca_id=ana.id), Vinculo(responsavel_id=mae.id, crianca_id=beto.id)])
    session.add_all([
        Aviso(titulo="Reunião de pais", conteudo="Quinta-feira às 18h, no pátio. Traga sugestões para a festa junina.", autor_id=admin.id),
        Aviso(titulo="Passeio ao parque", conteudo="Mandem boné e garrafinha de água na sexta.", turma="Maternal II", autor_id=prof.id, criado_em=datetime.now() - timedelta(hours=3)),
        Aviso(titulo="Troca de fraldas", conteudo="Por favor, reponham o pacote de fraldas na mochila.", turma="Berçário", autor_id=prof.id, criado_em=datetime.now() - timedelta(days=1)),
    ])
    session.add_all([
        Rotina(crianca_id=ana.id, dia=hoje, alimentacao="Comeu tudo no almoço; aceitou fruta no lanche.", sono="Dormiu 1h30 após o almoço.", atividades="Pintura com guache e roda de música.", autor_id=prof.id),
        Rotina(crianca_id=ana.id, dia=hoje - timedelta(days=1), alimentacao="Comeu metade do almoço.", sono="Dormiu 1h.", atividades="Brincadeira no parquinho.", observacoes="Estava um pouco sonolenta pela manhã.", autor_id=prof.id),
        Rotina(crianca_id=beto.id, dia=hoje, alimentacao="Mamadeira às 9h e papinha às 11h.", sono="Duas sonecas de 40 min.", atividades="Estimulação sensorial com tecidos.", autor_id=prof.id),
    ])
    session.add_all([
        Saude(crianca_id=ana.id, momento=datetime.now() - timedelta(hours=2), tipo="medicacao", descricao="Antitérmico conforme receita enviada pela família.", temperatura=37.9, autor_id=prof.id),
        Saude(crianca_id=beto.id, momento=datetime.now() - timedelta(days=2), tipo="observacao", descricao="Pequena assadura; família avisada.", autor_id=prof.id),
    ])
    session.add_all([
        Evento(titulo="Reunião de pais", inicio=hoje + timedelta(days=3), tipo="reuniao"),
        Evento(titulo="Festa junina", descricao="Apresentações das turmas a partir das 15h.", inicio=hoje + timedelta(days=12), tipo="evento"),
        Evento(titulo="Feriado municipal", inicio=hoje + timedelta(days=20), tipo="feriado"),
    ])
    session.commit()
    return True
