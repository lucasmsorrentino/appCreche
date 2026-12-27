"""Configuração lida do ambiente (ou de um arquivo .env)."""
import os
import secrets

from dotenv import load_dotenv

load_dotenv()


class Settings:
    def __init__(self) -> None:
        self.secret_key = os.getenv("SECRET_KEY") or secrets.token_urlsafe(48)
        self.database_url = os.getenv("DATABASE_URL", "sqlite:///./cmei.db")
        self.access_token_minutes = int(os.getenv("ACCESS_TOKEN_MINUTES", "480"))
        self.cors_origins = [o.strip() for o in os.getenv("CORS_ORIGINS", "*").split(",") if o.strip()]
        self.seed_demo = os.getenv("SEED_DEMO", "0") == "1"


settings = Settings()
