from pydantic import BaseModel
from models.classes import Event, EventType


class EventAdmin(BaseModel):
    events: list[Event] = []

    def add_event(self, event: Event) -> bool:
        try:
            self.events.append(event)
            return True
        except Exception:
            return False

    def get_events_by_type(self, event_type: EventType) -> list[Event]:
        return [e for e in self.events if e.event_type == event_type]

    def get_events_by_period(self, period_number: int, event_type: EventType) -> list[Event]:
        return [e for e in self.events if e.period_number == period_number and e.event_type == event_type]

    def get_all_events(self) -> list[Event]:
        return self.events

    def get_events_by_tribute(self, tribute_id: str) -> list[Event]:
        return [e for e in self.events if tribute_id in e.related_tributes]

    def get_kill_events(self) -> list[Event]:
        return [e for e in self.events if e.killed_tribute_id]

    def get_recent_events(self, batches_back: int = 2) -> list[Event]:
        if not self.events:
            return []

        max_period = max(e.period_number for e in self.events)
        collected = []
        period = max_period
        batches_found = 0

        while period >= 0 and batches_found < batches_back:
            for event_type in [EventType.NIGHT, EventType.DAY, EventType.BLOODBATH]:
                period_events = self.get_events_by_period(period, event_type)
                if period_events:
                    collected = period_events + collected
                    batches_found += 1
                    break
            period -= 1

        return collected
