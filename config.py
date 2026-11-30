# =============================================
#  MiniAmazon — config.py
#  app.py ni same folder ma mukjo
# =============================================

import os

class Config:
    # ─── SECRET KEY ───────────────────────────
    SECRET_KEY = "miniamazon_secret_key_2024"

    # ─── DATABASE ─────────────────────────────
    DB_HOST     = "localhost"
    DB_USER     = "root"
    DB_PASSWORD = ""           # XAMPP default password blank hoy che
    DB_NAME     = "miniamazon"

    # ─── FILE UPLOAD ──────────────────────────
    UPLOAD_FOLDER   = os.path.join(os.path.dirname(os.path.abspath(__file__)), "static", "uploads")
    ALLOWED_EXTENSIONS = {"png", "jpg", "jpeg", "gif", "webp"}
    MAX_CONTENT_LENGTH = 5 * 1024 * 1024   # 5 MB max image size

    # ─── DEBUG ────────────────────────────────
    DEBUG = True


# ─── DB CONFIG DICT (app.py ma use thay che) ──
DB_CONFIG = {
    "host":     Config.DB_HOST,
    "user":     Config.DB_USER,
    "password": Config.DB_PASSWORD,
    "database": Config.DB_NAME,
}