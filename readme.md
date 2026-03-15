# Resumen Del Proyecto

## Vision General

Este proyecto es un simulador de Hunger Games dividido en dos partes:

- Backend en Python con FastAPI y un motor de simulacion apoyado por IA.
- Frontend en Flutter conectado por HTTP a la API del backend.

El objetivo final fue transformar una version inicial de consola en una aplicacion completa con:

- API REST para exponer la simulacion.
- Interfaz visual en Flutter.
- Soporte para tributos personalizados.
- Soporte para imagenes.
- Flujo completo de simulacion hasta ganador final.

---

## Backend

### Que habia al inicio

La base original era un simulador por consola en Python que manejaba:

- tributos
- eventos
- periodos de simulacion
- interaccion con IA para generar narrativa

La logica principal estaba pensada para ejecutarse sin frontend ni API HTTP.

### Que se hizo en el backend

Se agrego una capa API con FastAPI para que el frontend pudiera comunicarse con la simulacion.

Tambien se reorganizo el backend por carpetas para separar responsabilidades:

- [backend/admin/agent_admin.py](backend/admin/agent_admin.py): manejo del agente de IA y generacion de eventos.
- [backend/admin/event_admin.py](backend/admin/event_admin.py): administracion de eventos.
- [backend/admin/tribute_admin.py](backend/admin/tribute_admin.py): administracion de tributos.
- [backend/admin/prompts.py](backend/admin/prompts.py): prompts usados para la IA.
- [backend/core/simulator.py](backend/core/simulator.py): orquestacion de la simulacion.
- [backend/models/classes.py](backend/models/classes.py): modelos de datos.
- [backend/console/console_manager.py](backend/console/console_manager.py): interfaz de consola original.
- [backend/api.py](backend/api.py): API REST para el frontend.

### Dependencias del backend

Las dependencias quedaron definidas en [backend/requirements.txt](backend/requirements.txt):

```txt
langchain==1.2.10
langchain_openai==1.1.10
pydantic==2.12.5
python-dotenv==1.2.1
fastapi==0.115.12
uvicorn[standard]==0.34.0
```

### Variable de entorno

Se creo el archivo [backend/.env](backend/.env) para guardar la clave de la IA.

Su estructura esperada es:

```env
GROQ_API_KEY=tu_clave_aqui
```

La clave no debe compartirse ni subirse a git.

### Como corre el backend

El backend se levanta con Uvicorn y expone la API en el puerto 8000.

Comando habitual:

```powershell
python -m uvicorn api:app --app-dir "c:\Users\tomas\Downloads\APP\backend" --host 0.0.0.0 --port 8000
```

---

## API REST

La API principal esta en [backend/api.py](backend/api.py).

### Configuracion general

- FastAPI como framework.
- CORS habilitado con `allow_origins=["*"]` para permitir conexion desde el frontend.
- Estado global del simulador guardado en memoria mediante `_simulator`.

### Modelos de entrada y salida

Los modelos HTTP expuestos incluyen:

- `TributeInput`
- `SimulationConfig`
- `TributeOut`
- `EventOut`
- `PeriodResult`
- `WinnerOut`

### Endpoints disponibles

#### `POST /simulation`

Crea una nueva simulacion.

Body esperado:

```json
{
  "tributes": [
    {"name": "Katniss Everdeen", "gender": "F", "district": 12},
    {"name": "Peeta Mellark", "gender": "M", "district": 12}
  ],
  "language": "English"
}
```

Respuesta:

- lista de tributos registrados con estado inicial.

#### `POST /simulation/period`

Avanza un periodo de simulacion.

Respuesta:

```json
{
  "events": [],
  "winner": null,
  "alive_count": 0
}
```

#### `POST /simulation/run`

Ejecuta toda la simulacion hasta terminar.

Respuesta:

```json
{
  "winner": {...},
  "simulation_over": true
}
```

#### `GET /simulation/tributes`

Devuelve todos los tributos.

Admite query opcional:

```txt
/simulation/tributes?only_alive=true
```

#### `GET /simulation/events`

Devuelve todos los eventos acumulados.

#### `GET /simulation/winner`

Devuelve el ganador si ya existe y si la simulacion termino.

#### `GET /simulation/status`

Devuelve estado general de la simulacion:

- periodo actual
- tipo de evento actual
- cantidad de vivos
- si ya termino
- idioma usado

### Como se comunica el frontend con la API

El frontend consume esta API desde [frontend/lib/api_service.dart](frontend/lib/api_service.dart).

La base URL se resuelve asi:

- Web: usa el `host` actual del navegador y apunta al puerto 8000.
- Android emulator: usa `10.0.2.2:8000`.
- Escritorio/local: usa `localhost:8000`.

Eso permite que Flutter en Chrome, Android o escritorio apunte correctamente al backend sin reescribir el codigo cada vez.

---

## Frontend

### Objetivo del frontend

Se construyo una interfaz completa en Flutter para reemplazar la experiencia de consola y permitir:

- crear simulaciones visualmente
- elegir idioma
- agregar tributos personalizados
- subir imagenes
- ver eventos en tiempo real
- ver el ganador final

### Archivos principales del frontend

- [frontend/lib/main.dart](frontend/lib/main.dart): tema global de la app.
- [frontend/lib/api_service.dart](frontend/lib/api_service.dart): cliente HTTP y modelos usados por Flutter.
- [frontend/lib/screens/setup_screen.dart](frontend/lib/screens/setup_screen.dart): configuracion inicial.
- [frontend/lib/screens/simulation_screen.dart](frontend/lib/screens/simulation_screen.dart): pantalla principal de simulacion.
- [frontend/lib/screens/winner_screen.dart](frontend/lib/screens/winner_screen.dart): pantalla final del ganador.
- [frontend/lib/widgets/tribute_card.dart](frontend/lib/widgets/tribute_card.dart): tarjeta visual de tributo.
- [frontend/lib/widgets/event_card.dart](frontend/lib/widgets/event_card.dart): tarjeta visual de evento.

### Que se hizo en el frontend

#### 1. Tema visual

Se construyo una interfaz oscura con ambientacion mas cinematografica:

- fondos oscuros
- tarjetas oscuras con bordes sutiles
- acentos dorados y verde azulado
- tipografia mas cuidada para que se vea mejor

#### 2. Pantalla inicial

La pantalla de setup ahora permite:

- usar tributos predeterminados
- usar tributos personalizados
- seleccionar idioma
- agregar imagenes

Ademas:

- se elimino Japanese del selector de idioma
- el modo default ahora incluye 20 tributos
- esos tributos tienen imagenes por defecto generadas por URL

#### 3. Simulacion en vivo

La pantalla de simulacion muestra:

- resumen superior con vivos, fase e idioma
- pestaña de eventos
- pestaña de participantes
- boton para avanzar periodo
- boton para completar la simulacion

Tambien se reforzo la logica para encontrar el ganador incluso si el backend no lo devuelve directamente en cierto payload.

#### 4. Pantalla final

La pantalla final muestra:

- ganador
- imagen o avatar
- distrito
- genero
- eliminaciones
- items
- estado final

### Imagenes por defecto

Para los tributos predeterminados se agrego un mapa de imagenes por defecto en [frontend/lib/screens/setup_screen.dart](frontend/lib/screens/setup_screen.dart).

Se generan usando una URL remota basada en el nombre del personaje.

Luego el render de imagenes fue adaptado en:

- [frontend/lib/widgets/tribute_card.dart](frontend/lib/widgets/tribute_card.dart)
- [frontend/lib/screens/winner_screen.dart](frontend/lib/screens/winner_screen.dart)

para soportar:

- archivos locales
- URLs remotas

---

## Cliente HTTP Del Frontend

El archivo [frontend/lib/api_service.dart](frontend/lib/api_service.dart) centraliza la comunicacion con la API.

### Modelos usados en Flutter

- `TributeInput`
- `TributeModel`
- `EventModel`
- `PeriodResult`
- `ApiException`

### Operaciones principales

- `createSimulation(...)`
- `advancePeriod()`
- `runFull()`
- `getWinner()`
- `getTributes(...)`

### Manejo de errores

Se agrego una excepcion tipada:

- `ApiException`

Esto permite:

- detectar errores HTTP por codigo
- mostrar mensajes mas claros en el frontend
- manejar el caso de simulacion ya terminada

---

## Flujo Completo De La Aplicacion

1. El usuario entra al frontend.
2. Elige idioma y tipo de participantes.
3. El frontend llama a `POST /simulation`.
4. El backend crea el simulador en memoria.
5. El usuario avanza periodos con `POST /simulation/period` o completa todo con `POST /simulation/run`.
6. El frontend consulta tributos, eventos y ganador segun el estado.
7. Al terminar, se muestra la pantalla final con el ganador.

---

## Estado Final Del Proyecto

### Backend

- simulador original conservado
- API FastAPI agregada
- estructura modular ordenada
- `.env` configurado
- CORS habilitado para frontend

### Frontend

- app Flutter completa
- UI oscura mejorada
- setup de simulacion
- tributos custom y default
- 20 tributos por defecto
- imagenes locales y default remotas
- pantalla final de ganador

### Integracion

- frontend conectado por HTTP al backend
- base URL dinamica segun plataforma
- manejo de errores de red y simulacion
- resolucion mas robusta del ganador

---

## Nota Importante

El backend guarda el simulador en memoria del proceso. Eso significa que:

- si se reinicia el servidor, la simulacion activa se pierde
- primero hay que crear la simulacion con `POST /simulation`
- despues recien se pueden usar los endpoints de avance, status, tributos, eventos o winner

---

## Comandos Utiles

### Backend

```powershell
cd backend
pip install -r requirements.txt
python -m uvicorn api:app --app-dir "directorio del backend" --host 0.0.0.0 --port 8000
```

### Frontend

```powershell
cd frontend
flutter pub get
flutter analyze lib/
flutter run -d chrome
```
