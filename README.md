# Task List App

A task management application built with CQRS/Event Sourcing architecture.

## Tech Stack

- **Backend**: Phoenix/Elixir with [Commanded](https://github.com/commanded/commanded) (CQRS/ES)
- **Frontend**: React + TypeScript + Tailwind CSS
- **Database**: PostgreSQL (event store + read models)
- **Dev Setup**: Vite dev server on `:3000`, Phoenix API on `:4000`

## Quick Start

### Prerequisites

- Elixir 1.14+
- PostgreSQL running locally
- Node.js 18+

### Setup & Run

```bash
# Install dependencies and setup databases
make setup

# Terminal 1: Start the backend
make backend

# Terminal 2: Start the frontend
make frontend
```

Open http://localhost:3000 in your browser.

## Architecture

### CQRS/Event Sourcing

This app uses Command Query Responsibility Segregation (CQRS) with Event Sourcing (ES):

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   Frontend  │────▶│   Commands   │────▶│  Aggregate  │
│   (React)   │     │   (Write)    │     │  (Domain)   │
└─────────────┘     └──────────────┘     └──────┬──────┘
       │                                        │
       │                                        ▼
       │                                 ┌─────────────┐
       │                                 │   Events    │
       │                                 │   (Store)   │
       │                                 └──────┬──────┘
       │                                        │
       │                                        ▼
       │            ┌──────────────┐     ┌─────────────┐
       └───────────▶│   Queries    │◀────│  Projector  │
                    │   (Read)     │     │  (Updates)  │
                    └──────────────┘     └─────────────┘
```

**Write Side (Commands)**:
1. Frontend sends a command (e.g., `CreateTask`)
2. Command is dispatched to the aggregate
3. Aggregate validates and emits events
4. Events are persisted to the event store

**Read Side (Queries)**:
1. Projector subscribes to events
2. Events update the read model (PostgreSQL tables)
3. Frontend queries the read model for display

### Why CQRS/ES?

- **Audit Trail**: Every change is stored as an immutable event
- **Temporal Queries**: Can reconstruct state at any point in time
- **Offline Support Ready**: Commands can be queued and replayed
- **Scalability**: Read and write sides can scale independently

## Project Structure

```
task_list/
├── lib/
│   ├── task_list/
│   │   ├── app.ex                    # Commanded application
│   │   ├── event_store.ex            # EventStore configuration
│   │   └── task_lists/               # Domain context
│   │       ├── aggregates/
│   │       │   └── task_list.ex      # Core domain logic
│   │       ├── commands/             # Command structs
│   │       ├── events/               # Event structs
│   │       ├── projections/          # Ecto schemas (read models)
│   │       ├── projectors/           # Event handlers
│   │       ├── queries/              # Query functions
│   │       └── router.ex             # Command routing
│   └── task_list_web/
│       └── controllers/
│           ├── command_controller.ex # POST /api/commands
│           └── query_controller.ex   # GET /api/queries/*
├── frontend/
│   └── src/
│       ├── api/                      # API client
│       ├── components/               # React components
│       ├── hooks/                    # Custom hooks
│       └── types/                    # TypeScript types
└── Makefile
```

## API

### Commands (Write)

Single endpoint for all commands:

```bash
POST /api/commands
Content-Type: application/json

{
  "command_id": "uuid",        # Idempotency key
  "type": "CreateTaskList",    # Command type
  "timestamp": "ISO8601",      # Client timestamp
  "payload": { ... }           # Command data
}
```

| Command | Payload |
|---------|---------|
| `CreateTaskList` | `{ task_list_id, name }` |
| `CreateTask` | `{ task_list_id, task_id, title }` |
| `CompleteTask` | `{ task_list_id, task_id }` |
| `UncompleteTask` | `{ task_list_id, task_id }` |
| `ArchiveTask` | `{ task_list_id, task_id }` |

### Queries (Read)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/queries/task-lists` | List all task lists |
| GET | `/api/queries/task-lists/:id` | Get list with active tasks |
| GET | `/api/queries/task-lists/:id/archived` | Get archived tasks |

## Example Usage

```bash
# Create a task list
curl -X POST http://localhost:4000/api/commands \
  -H "Content-Type: application/json" \
  -d '{
    "command_id": "cmd-001",
    "type": "CreateTaskList",
    "timestamp": "2024-01-15T10:00:00Z",
    "payload": {
      "task_list_id": "list-001",
      "name": "Shopping"
    }
  }'

# Add a task
curl -X POST http://localhost:4000/api/commands \
  -H "Content-Type: application/json" \
  -d '{
    "command_id": "cmd-002",
    "type": "CreateTask",
    "timestamp": "2024-01-15T10:01:00Z",
    "payload": {
      "task_list_id": "list-001",
      "task_id": "task-001",
      "title": "Buy milk"
    }
  }'

# Query the list
curl http://localhost:4000/api/queries/task-lists/list-001
```

## Development

```bash
# Run backend tests
mix test

# Type check frontend
cd frontend && npx tsc --noEmit

# Build frontend for production
cd frontend && npm run build

# Reset all data
make clean && make setup
```
