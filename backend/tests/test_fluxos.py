def test_educador_registra_rotina_e_responsavel_ve(client, educador, responsavel):
    ana = next(c["id"] for c in client.get("/criancas", headers=responsavel).json() if c["nome"] == "Ana Souza")
    r = client.post(f"/criancas/{ana}/rotinas", headers=educador, json={
        "crianca_id": ana, "dia": "2030-03-04", "alimentacao": "Comeu bem", "sono": "1h", "atividades": "Massinha"})
    assert r.status_code == 201
    dias = [x["dia"] for x in client.get(f"/criancas/{ana}/rotinas?dia=2030-03-04", headers=responsavel).json()]
    assert dias == ["2030-03-04"]


def test_saude_valida_temperatura(client, educador):
    ana = client.get("/criancas", headers=educador).json()[0]["id"]
    ruim = {"crianca_id": ana, "descricao": "febre", "temperatura": 60}
    assert client.post(f"/criancas/{ana}/saude", headers=educador, json=ruim).status_code == 422
    ok = {"crianca_id": ana, "tipo": "sintoma", "descricao": "febre", "temperatura": 38.2}
    assert client.post(f"/criancas/{ana}/saude", headers=educador, json=ok).status_code == 201


def test_aviso_editar_e_apagar(client, educador):
    a = client.post("/avisos", headers=educador, json={"titulo": "T", "conteudo": "C"}).json()
    r = client.patch(f"/avisos/{a['id']}", headers=educador, json={"titulo": "T2"})
    assert r.json()["titulo"] == "T2" and r.json()["atualizado_em"]
    assert client.delete(f"/avisos/{a['id']}", headers=educador).status_code == 204
    assert client.patch(f"/avisos/{a['id']}", headers=educador, json={"titulo": "x"}).status_code == 404


def test_admin_cadastra_familia(client, admin):
    u = client.post("/usuarios", headers=admin, json={"nome": "Davi", "email": "Davi@exemplo.org", "senha": "segredo1"})
    assert u.status_code == 201 and u.json()["email"] == "davi@exemplo.org"
    assert client.post("/usuarios", headers=admin, json={"nome": "D", "email": "davi@exemplo.org", "senha": "segredo1"}).status_code == 409
    c = client.post("/criancas", headers=admin, json={"nome": "Eva", "nascimento": "2023-01-01", "turma": "Jardim I"}).json()
    assert client.put(f"/criancas/{c['id']}/responsaveis/{u.json()['id']}", headers=admin).status_code == 204
    novo = client.post("/token", data={"username": "davi@exemplo.org", "password": "segredo1"}).json()["access_token"]
    nomes = [x["nome"] for x in client.get("/criancas", headers={"Authorization": f"Bearer {novo}"}).json()]
    assert nomes == ["Eva"]


def test_evento_datas(client, educador):
    ruim = {"titulo": "X", "inicio": "2030-05-10", "fim": "2030-05-01"}
    assert client.post("/eventos", headers=educador, json=ruim).status_code == 422
    assert len(client.get("/eventos", headers=educador).json()) == 3


def test_status(client):
    assert client.get("/saude-api").json()["status"] == "ok"
