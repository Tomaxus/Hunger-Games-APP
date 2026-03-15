from pydantic import BaseModel
from enum import Enum

class EventType(Enum):
    BLOODBATH = "bloodbath"
    DAY = "day"
    NIGHT = "night"

class Item(BaseModel):
    id: int | None = None
    name: str

class Tribute(BaseModel):
    id: int | None = None
    name: str
    gender: str
    district: int
    items: list[Item] = []
    state_notes: list[str] = []
    is_alive: bool
    kills: int

class ItemEvent(BaseModel):
    tribute_id: str
    item_name: str

class StateNote(BaseModel):
    tribute_id: str
    note: str

class Event(BaseModel):
    related_tributes: list[str]
    event_type: EventType
    period_number: int
    narrative: str
    killed_tribute_id: list[str] | None
    killer_tribute_id: list[str] | None
    items_added: list[ItemEvent]
    items_removed: list[ItemEvent]
    state_notes: list[StateNote]

class EventBatch(BaseModel):
    events: list[Event]
