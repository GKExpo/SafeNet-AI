from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routes import chat, dashboard, scan


app = FastAPI(
    title="SafeNet AI Backend",
    version="1.0.0",
    description="FastAPI service for SafeNet AI – Smart Cybersecurity Assistant.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(scan.router, prefix="/api")
app.include_router(chat.router, prefix="/api")
app.include_router(dashboard.router, prefix="/api")


@app.get("/")
async def root() -> dict[str, str]:
    return {
        "name": "SafeNet AI Backend",
        "status": "ok",
        "docs": "/docs",
    }

