def test_login_errado(client):
    r = client.post("/token", data={"username": "carla@exemplo.org", "password": "errada"})
    assert r.status_code == 401


def test_sem_token(client):
    assert client.get("/avisos").status_code == 401


def test_token_invalido(client):
    assert client.get("/eu", headers={"Authorization": "Bearer xyz"}).status_code == 401


def test_eu(client, responsavel):
    r = client.get("/eu", headers=responsavel)
    assert r.status_code == 200
    assert r.json()["perfil"] == "responsavel"
    assert "senha_hash" not in r.json()


def test_email_sem_diferenca_de_maiusculas(client):
    r = client.post("/token", data={"username": " Carla@Exemplo.org ", "password": "demo1234"})
    assert r.status_code == 200
