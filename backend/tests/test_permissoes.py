def _ids(client, headers):
    return {c["nome"]: c["id"] for c in client.get("/criancas", headers=headers).json()}


def test_responsavel_ve_so_os_filhos(client, responsavel, educador):
    assert set(_ids(client, responsavel)) == {"Ana Souza", "Beto Souza"}
    assert len(_ids(client, educador)) == 3


def test_responsavel_nao_abre_crianca_de_outro(client, responsavel, educador):
    caio = _ids(client, educador)["Caio Lima"]
    assert client.get(f"/criancas/{caio}", headers=responsavel).status_code == 404
    assert client.get(f"/criancas/{caio}/rotinas", headers=responsavel).status_code == 404
    assert client.get(f"/criancas/{caio}/saude", headers=responsavel).status_code == 404


def test_responsavel_nao_escreve(client, responsavel):
    ana = _ids(client, responsavel)["Ana Souza"]
    assert client.post("/avisos", headers=responsavel, json={"titulo": "x", "conteudo": "y"}).status_code == 403
    assert client.post(f"/criancas/{ana}/rotinas", headers=responsavel, json={"crianca_id": ana}).status_code == 403
    assert client.post("/eventos", headers=responsavel, json={"titulo": "x", "inicio": "2030-01-01"}).status_code == 403


def test_avisos_filtrados_por_turma(client, responsavel, educador):
    client.post("/avisos", headers=educador, json={"titulo": "Só Jardim", "conteudo": "z", "turma": "Jardim I"})
    titulos = {a["titulo"] for a in client.get("/avisos", headers=responsavel).json()}
    assert "Só Jardim" not in titulos
    assert {"Reunião de pais", "Passeio ao parque", "Troca de fraldas"} <= titulos


def test_educador_nao_cadastra_usuario(client, educador):
    r = client.post("/usuarios", headers=educador, json={"nome": "X", "email": "x@x.org", "senha": "123456"})
    assert r.status_code == 403
