from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(
    title="Service A API",
    description="Demo backend service A for APISIX API Gateway sharing.",
    version="1.0.0",
)


class Item(BaseModel):
    id: int
    name: str
    owner: str


@app.get("/health")
def health():
    return {
        "service": "service-a-api",
        "status": "ok",
        "message": "Service A is reachable through Apache APISIX.",
    }


@app.get("/items")
def list_items():
    return {
        "service": "service-a-api",
        "items": [
            {"id": 1, "name": "demo-item-001", "owner": "team-alpha"},
            {"id": 2, "name": "demo-item-002", "owner": "team-beta"},
        ],
    }


@app.get("/items/{item_id}")
def get_item(item_id: int):
    return {
        "service": "service-a-api",
        "item": {"id": item_id, "name": f"demo-item-{item_id:03d}", "owner": "team-alpha"},
    }
