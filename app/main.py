from fastapi import FastAPI

app = FastAPI(title="CloudTasks", version="0.2.0")


@app.get("/")
def root():
    return {"service": "CloudTasks", "version": "0.2.0"}


@app.get("/health")
def health():
    # Проверяет только обработку запроса процессом приложения.
    return {"status": "ok"}

@app.get("/about")
def about():
    return {
        "service": "CloudTasks",
        "purpose": "Учебный сервис управления задачами",
        "stage": "Первое серверное приложение",
    }
@app.get("/info")
def info():
    return {
        "project": "CloudTasks",
        "author": "Arti",
        "lesson": "4",
    }