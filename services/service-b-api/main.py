from fastapi import FastAPI

app = FastAPI(
    title="Service B API",
    description="Demo backend service B for APISIX API Gateway sharing.",
    version="1.0.0",
)


@app.get("/health")
def health():
    return {
        "service": "service-b-api",
        "status": "ok",
        "message": "Service B is protected by API key through Apache APISIX.",
    }


@app.get("/records")
def list_records():
    return {
        "service": "service-b-api",
        "records": [
            {"id": "R001", "category": "daily-summary", "value": 98.7},
            {"id": "R002", "category": "quality-check", "value": 99.2},
        ],
    }


@app.get("/records/{record_id}")
def get_record(record_id: str):
    return {
        "service": "service-b-api",
        "record": {
            "id": record_id,
            "category": "demo-record",
            "value": 100,
        },
    }
