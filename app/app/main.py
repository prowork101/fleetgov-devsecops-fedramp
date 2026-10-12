"""FleetGov: synthetic defense fleet readiness demo, not for operational use."""
import hmac
import os
import uuid
from datetime import datetime, timezone
from threading import Lock
from typing import Literal

from fastapi import Depends, FastAPI, Header, HTTPException, Response, status
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field
from pathlib import Path

app = FastAPI(title="FleetGov", description="Synthetic fleet readiness dashboard", version="1.0.0", docs_url=None, redoc_url=None)
STATIC = Path(__file__).parent / "static"
app.mount("/static", StaticFiles(directory=STATIC), name="static")

@app.middleware("http")
async def headers(request, call_next):
    response = await call_next(request)
    response.headers.update({"X-Content-Type-Options": "nosniff", "X-Frame-Options": "DENY", "Cache-Control": "no-store", "Content-Security-Policy": "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; connect-src 'self'; base-uri 'none'; frame-ancestors 'none'"})
    return response

class Aircraft(BaseModel):
    id: str
    tail_number: str
    model: str
    unit: str
    status: Literal["Mission Ready", "Limited", "Maintenance"]
    flight_hours: int
    next_inspection_hours: int
    location: str

class WorkOrderInput(BaseModel):
    aircraft_id: str
    title: str = Field(min_length=3, max_length=120)
    priority: Literal["Low", "Medium", "High", "Critical"] = "Medium"
    category: Literal["Inspection", "Avionics", "Engine", "Airframe", "Logistics"] = "Inspection"

class WorkOrder(WorkOrderInput):
    id: str
    status: Literal["Open", "In Progress", "Resolved"] = "Open"
    created_at: datetime

class StatusUpdate(BaseModel):
    status: Literal["Open", "In Progress", "Resolved"]

AIRCRAFT = [
    Aircraft(id="AC-101", tail_number="FG-0101", model="C-130J", unit="Mobility Wing 12", status="Mission Ready", flight_hours=4380, next_inspection_hours=4500, location="North Sector"),
    Aircraft(id="AC-102", tail_number="FG-0102", model="C-130J", unit="Mobility Wing 12", status="Maintenance", flight_hours=5120, next_inspection_hours=5100, location="North Sector"),
    Aircraft(id="AC-103", tail_number="FG-0103", model="KC-46A", unit="Support Wing 08", status="Mission Ready", flight_hours=2820, next_inspection_hours=3000, location="East Sector"),
    Aircraft(id="AC-104", tail_number="FG-0104", model="KC-46A", unit="Support Wing 08", status="Limited", flight_hours=3065, next_inspection_hours=3100, location="East Sector"),
    Aircraft(id="AC-105", tail_number="FG-0105", model="C-17A", unit="Mobility Wing 12", status="Mission Ready", flight_hours=6210, next_inspection_hours=6400, location="West Sector"),
    Aircraft(id="AC-106", tail_number="FG-0106", model="C-17A", unit="Mobility Wing 12", status="Mission Ready", flight_hours=3890, next_inspection_hours=4100, location="West Sector"),
    Aircraft(id="AC-107", tail_number="FG-0107", model="C-130J", unit="Reserve Wing 03", status="Limited", flight_hours=4780, next_inspection_hours=4800, location="South Sector"),
    Aircraft(id="AC-108", tail_number="FG-0108", model="KC-46A", unit="Support Wing 08", status="Mission Ready", flight_hours=1940, next_inspection_hours=2100, location="South Sector"),
]
ORDERS: dict[str, WorkOrder] = {}
LOCK = Lock()

def authenticate(x_api_key: str | None = Header(default=None)):
    expected = os.getenv("FLEETGOV_API_KEY", "")
    if not expected:
        raise HTTPException(status_code=503, detail="API authentication not configured")
    if not x_api_key or not hmac.compare_digest(x_api_key, expected):
        raise HTTPException(status_code=401, detail="Unauthorized")

def aircraft_exists(aircraft_id: str):
    if not any(a.id == aircraft_id for a in AIRCRAFT):
        raise HTTPException(status_code=404, detail="Aircraft not found")

@app.get("/", include_in_schema=False)
def index():
    return FileResponse(STATIC / "index.html")

@app.get("/health")
def health():
    return {"status": "healthy", "service": "fleetgov"}

@app.get("/ready")
def ready():
    if not os.getenv("FLEETGOV_API_KEY"):
        raise HTTPException(status_code=503, detail="API authentication not configured")
    return {"status": "ready"}

@app.get("/api/aircraft", response_model=list[Aircraft])
def aircraft():
    return AIRCRAFT

@app.get("/api/summary")
def summary():
    total = len(AIRCRAFT)
    ready_count = sum(a.status == "Mission Ready" for a in AIRCRAFT)
    with LOCK:
        active = sum(o.status != "Resolved" for o in ORDERS.values())
        critical = sum(o.priority == "Critical" and o.status != "Resolved" for o in ORDERS.values())
    return {"total_aircraft": total, "mission_ready": ready_count, "readiness_percent": round(ready_count / total * 100), "maintenance": sum(a.status == "Maintenance" for a in AIRCRAFT), "limited": sum(a.status == "Limited" for a in AIRCRAFT), "active_work_orders": active, "critical_work_orders": critical, "synthetic_data": True}

@app.get("/api/work-orders", response_model=list[WorkOrder])
def list_orders(_: None = Depends(authenticate)):
    with LOCK:
        return list(ORDERS.values())

@app.post("/api/work-orders", response_model=WorkOrder, status_code=status.HTTP_201_CREATED)
def create_order(payload: WorkOrderInput, _: None = Depends(authenticate)):
    aircraft_exists(payload.aircraft_id)
    order = WorkOrder(**payload.model_dump(), id=str(uuid.uuid4()), created_at=datetime.now(timezone.utc))
    with LOCK:
        ORDERS[order.id] = order
    return order

@app.patch("/api/work-orders/{order_id}", response_model=WorkOrder)
def update_order(order_id: str, payload: StatusUpdate, _: None = Depends(authenticate)):
    with LOCK:
        if order_id not in ORDERS:
            raise HTTPException(status_code=404, detail="Work order not found")
        ORDERS[order_id] = ORDERS[order_id].model_copy(update={"status": payload.status})
        return ORDERS[order_id]

@app.delete("/api/work-orders/{order_id}", status_code=204)
def delete_order(order_id: str, _: None = Depends(authenticate)):
    with LOCK:
        if ORDERS.pop(order_id, None) is None:
            raise HTTPException(status_code=404, detail="Work order not found")
    return Response(status_code=204)
