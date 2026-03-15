from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from models.classes import Tribute, EventType
from core.simulator import Simulator

app = FastAPI(title="Hunger Games Simulator API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

_simulator: Simulator | None = None


# -------------------------
# Request / Response Models
# -------------------------

class TributeInput(BaseModel):
    name: str
    gender: str
    district: int

class SimulationConfig(BaseModel):
    tributes: list[TributeInput]
    language: str = "English"

class TributeOut(BaseModel):
    id: int | None
    name: str
    gender: str
    district: int
    is_alive: bool
    kills: int
    items: list[str]
    state_notes: list[str]

class EventOut(BaseModel):
    event_type: str
    period_number: int
    narrative: str
    related_tributes: list[str]
    killed_tribute_id: list[str] | None
    killer_tribute_id: list[str] | None

class PeriodResult(BaseModel):
    events: list[EventOut]
    winner: TributeOut | None
    alive_count: int

class WinnerOut(BaseModel):
    winner: TributeOut | None
    simulation_over: bool


# -------------------------
# Helpers
# -------------------------

def _tribute_to_out(t: Tribute) -> TributeOut:
    return TributeOut(
        id=t.id,
        name=t.name,
        gender=t.gender,
        district=t.district,
        is_alive=t.is_alive,
        kills=t.kills,
        items=[i.name for i in t.items],
        state_notes=t.state_notes,
    )

def _require_simulator() -> Simulator:
    if _simulator is None:
        raise HTTPException(status_code=400, detail="No active simulation. POST /simulation first.")
    return _simulator


# -------------------------
# Endpoints
# -------------------------

@app.post("/simulation", response_model=list[TributeOut], status_code=201)
def create_simulation(config: SimulationConfig):
    global _simulator
    if len(config.tributes) < 2:
        raise HTTPException(status_code=422, detail="At least 2 tributes are required.")
    tributes = [
        Tribute(name=t.name, gender=t.gender, district=t.district, is_alive=True, kills=0)
        for t in config.tributes
    ]
    _simulator = Simulator(tributes=tributes, language=config.language)
    return [_tribute_to_out(t) for t in _simulator._tribute_admin.get_all_tributes()]


@app.post("/simulation/period", response_model=PeriodResult)
def advance_period():
    sim = _require_simulator()
    if sim._is_simulation_over():
        raise HTTPException(status_code=409, detail="Simulation already finished.")
    batch = sim.run_period()
    if batch is None:
        raise HTTPException(status_code=500, detail="Agent failed to generate events.")
    winner = sim.get_winner()
    events = [
        EventOut(
            event_type=e.event_type.value,
            period_number=e.period_number,
            narrative=e.narrative,
            related_tributes=e.related_tributes,
            killed_tribute_id=e.killed_tribute_id,
            killer_tribute_id=e.killer_tribute_id,
        )
        for e in batch.events
    ]
    alive = sim._tribute_admin.get_all_tributes(only_alive=True)
    return PeriodResult(
        events=events,
        winner=_tribute_to_out(winner) if winner else None,
        alive_count=len(alive),
    )


@app.post("/simulation/run", response_model=WinnerOut)
def run_full():
    sim = _require_simulator()
    if sim._is_simulation_over():
        winner = sim.get_winner()
        return WinnerOut(winner=_tribute_to_out(winner) if winner else None, simulation_over=True)
    sim.run_full_simulation()
    winner = sim.get_winner()
    return WinnerOut(winner=_tribute_to_out(winner) if winner else None, simulation_over=True)


@app.get("/simulation/tributes", response_model=list[TributeOut])
def get_tributes(only_alive: bool = False):
    sim = _require_simulator()
    return [_tribute_to_out(t) for t in sim._tribute_admin.get_all_tributes(only_alive=only_alive)]


@app.get("/simulation/events", response_model=list[EventOut])
def get_events():
    sim = _require_simulator()
    events = sim.get_event_admin().get_all_events()
    return [
        EventOut(
            event_type=e.event_type.value,
            period_number=e.period_number,
            narrative=e.narrative,
            related_tributes=e.related_tributes,
            killed_tribute_id=e.killed_tribute_id,
            killer_tribute_id=e.killer_tribute_id,
        )
        for e in events
    ]


@app.get("/simulation/winner", response_model=WinnerOut)
def get_winner():
    sim = _require_simulator()
    winner = sim.get_winner()
    return WinnerOut(
        winner=_tribute_to_out(winner) if winner else None,
        simulation_over=sim._is_simulation_over(),
    )


@app.get("/simulation/status")
def get_status():
    sim = _require_simulator()
    alive = sim._tribute_admin.get_all_tributes(only_alive=True)
    return {
        "current_period": sim._current_period,
        "current_event_type": sim._current_event_type.value,
        "alive_count": len(alive),
        "simulation_over": sim._is_simulation_over(),
        "language": sim.language,
    }
