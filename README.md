## 1) Запуск PostgreSQL в Docker

```bash
docker compose up -d
```

SQL-скрипт инициализации выполнится автоматически (`sql/init.sql`).

## 2) Запуск Flask приложения

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

`http://127.0.0.1:5001`
