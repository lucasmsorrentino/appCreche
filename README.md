# CMEI Conecta

**A agenda da creche no celular da família.** Protótipo de app para CMEIs (Centros Municipais de Educação Infantil) trocarem a agenda de papel por um canal digital: a equipe publica avisos e registra a rotina e a saúde de cada criança, e cada família vê só o que é dos seus filhos.

[![CI](https://github.com/lucasmsorrentino/appCreche/actions/workflows/ci.yml/badge.svg)](https://github.com/lucasmsorrentino/appCreche/actions/workflows/ci.yml)

**▶ [Abrir a demonstração](https://lucasmsorrentino.github.io/appCreche/)** — roda no navegador, com dados fictícios. Escolha um perfil na tela de entrada.

![Telas do app: entrada, avisos, rotina, saúde e agenda](docs/capturas/telas.png)

Nasceu como trabalho de extensão universitária, para a inclusão digital de famílias atendidas por creches públicas.

## O que o app faz

| Perfil | Pode |
|---|---|
| **Responsável** | ver os avisos gerais e os da turma dos filhos, a rotina do dia (alimentação, sono, atividades), os registros de saúde e a agenda |
| **Educador(a)** | tudo acima para todas as crianças, mais publicar e apagar avisos, registrar rotina e saúde e marcar eventos |
| **Direção** | tudo acima, mais cadastrar famílias e crianças e ligar cada criança aos responsáveis |

As permissões ficam na API, não só nas telas: uma família que tentar abrir a ficha de outra criança recebe "não encontrada".

## Arquitetura

```mermaid
flowchart LR
    app["App Flutter<br/>Android, iOS e web"] -- HTTPS + JWT --> api["API FastAPI"]
    api --> db[(SQLite / PostgreSQL<br/>via SQLModel)]
    app -. sem API_URL .-> demo["Modo demonstração<br/>dados em memória"]
```

| Parte | Tecnologia | Onde |
|---|---|---|
| API | FastAPI, SQLModel, JWT (PyJWT), senhas com bcrypt | [`backend/app`](backend/app) |
| Regras de acesso | dependências do FastAPI por perfil e por vínculo com a criança | [`backend/app/deps.py`](backend/app/deps.py) |
| App | Flutter (Material 3), Provider, http | [`app/lib`](app/lib) |
| Modo demonstração | repositório em memória com as mesmas regras da API | [`app/lib/data/demo_repositorio.dart`](app/lib/data/demo_repositorio.dart) |
| Testes | pytest (16) e flutter test (9) | [`backend/tests`](backend/tests), [`app/test`](app/test) |

## Como rodar

### API

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
cp .env.example .env          # troque a SECRET_KEY
uvicorn app.main:app --reload
```

A documentação interativa fica em <http://localhost:8000/docs>. Com `SEED_DEMO=1`, a primeira execução cria três contas fictícias, todas com a senha `demo1234`: `direcao@exemplo.org`, `helena@exemplo.org` e `carla@exemplo.org`.

Ou com Docker: `docker compose up --build`.

### App

```bash
cd app
flutter pub get
flutter run                                              # modo demonstração
flutter run --dart-define=API_URL=http://10.0.2.2:8000   # emulador Android ligado à API local
```

### Testes

```bash
cd backend && pytest -q
cd app && flutter test test
```

## Endpoints principais

| Método e rota | Quem | O que faz |
|---|---|---|
| `POST /token` | todos | entra com e-mail e senha e recebe o token |
| `GET /eu` | todos | dados de quem está logado |
| `GET /criancas` | todos | crianças visíveis para o perfil |
| `GET, POST /criancas/{id}/rotinas` | ver: família e equipe · registrar: equipe | rotina do dia |
| `GET, POST /criancas/{id}/saude` | ver: família e equipe · registrar: equipe | medicação, sintomas e observações |
| `GET, POST /avisos` · `PATCH, DELETE /avisos/{id}` | ver: todos · escrever: equipe | avisos gerais ou por turma |
| `GET, POST /eventos` | ver: todos · criar: equipe | agenda da creche |
| `POST /usuarios` · `POST /criancas` · `PUT /criancas/{id}/responsaveis/{uid}` | direção | cadastro de famílias |

## Próximos passos

- Notificação no celular quando sair um aviso ou um registro de saúde (Firebase Cloud Messaging).
- Cardápio da semana e confirmação de leitura dos avisos.
- Telas de cadastro para a direção no próprio app (hoje o cadastro é pela API).
- Migrações de banco com Alembic e deploy da API.

## Licença

MIT.
