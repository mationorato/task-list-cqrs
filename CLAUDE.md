# Claude Development Guide

This document explains how to add new features to the Task List app following the CQRS/Event Sourcing patterns.

## Architecture Overview

This app uses **CQRS** (Command Query Responsibility Segregation): writes and reads follow completely separate paths.

### Write Path (Commands)

When the user performs an action (create, update, delete):

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ FRONTEND                                                                    │
│                                                                             │
│   User Action ──▶ Component ──▶ Hook ──▶ API call                          │
│                                              │                              │
└──────────────────────────────────────────────┼──────────────────────────────┘
                                               │ POST /api/commands
                                               ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ BACKEND                                                                     │
│                                                                             │
│   CommandController ──▶ Router ──▶ Aggregate ──▶ Projector                 │
│        │                             │    │          │                      │
│        │                             │    │          │ update               │
│        ▼                             │    ▼          ▼                      │
│   validate JSON               validate   emit    ┌───────┐                  │
│   build struct                business   events  │ Read  │                  │
│                               rules              │ Model │                  │
└──────────────────────────────────┼───────────────┴───┬───┴──────────────────┘
                                   │ append            │
                                   ▼                   ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ DATABASES                                                                   │
│                                                                             │
│   ┌─────────────┐                              ┌─────────────┐              │
│   │ EventStore  │  (immutable event log)       │  Postgres   │ (queryable) │
│   │ (Postgres)  │                              │  ReadModel  │              │
│   └─────────────┘                              └─────────────┘              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Read Path (Queries)

When the user loads data:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ FRONTEND                                                                    │
│                                                                             │
│   Component ◀── Hook ◀── API call                                          │
│   (render)      (state)      │                                              │
└──────────────────────────────┼──────────────────────────────────────────────┘
                               │ GET /api/queries
                               ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ BACKEND                                                                     │
│                                                                             │
│   QueryController ──▶ Repo.all() ──────────────────────┐                   │
│                                                         │ SELECT            │
└─────────────────────────────────────────────────────────┼───────────────────┘
                                                          ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ DATABASES                                                                   │
│                                                                             │
│                                                ┌─────────────┐              │
│                                                │  Postgres   │ (queryable) │
│                                                │  ReadModel  │              │
│                                                └─────────────┘              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Key Concepts

| Concept | Purpose |
|---------|---------|
| **Command** | Intent - what the user wants to do (imperative: `CreateTask`) |
| **Event** | Fact - what happened (past tense: `TaskCreated`) |
| **Aggregate** | Business logic - validates commands, emits events |
| **EventStore** | Immutable log of all events (source of truth) |
| **Projector** | Listens to events, updates read model |
| **ReadModel** | Denormalized tables optimized for queries |

## Adding a New Feature (Full Stack)

Example: Adding "RenameTask" functionality.

### Step 1: Define the Command (Backend)

Create `lib/task_list/task_lists/commands/rename_task.ex`:

```elixir
defmodule TaskList.TaskLists.Commands.RenameTask do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id, :new_title]
end
```

**Rules**:
- Commands are imperative (RenameTask, not TaskRenamed)
- Include aggregate ID (`task_list_id`) for routing
- Include all data needed to perform the action

### Step 2: Define the Event (Backend)

Create `lib/task_list/task_lists/events/task_renamed.ex`:

```elixir
defmodule TaskList.TaskLists.Events.TaskRenamed do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id, :new_title]
end
```

**Rules**:
- Events are past tense (TaskRenamed, not RenameTask)
- Events are immutable facts - never change their structure once in production
- Include all data needed to reconstruct state

### Step 3: Handle in Aggregate (Backend)

Edit `lib/task_list/task_lists/aggregates/task_list.ex`:

```elixir
# Add to aliases
alias TaskList.TaskLists.Commands.RenameTask
alias TaskList.TaskLists.Events.TaskRenamed

# Add execute function (command → event)
def execute(%__MODULE__{task_list_id: task_list_id, tasks: tasks}, %RenameTask{} = cmd) do
  case Map.get(tasks, cmd.task_id) do
    nil ->
      {:error, :task_not_found}

    %{archived: true} ->
      {:error, :task_archived}

    _task ->
      %TaskRenamed{
        task_list_id: task_list_id,
        task_id: cmd.task_id,
        new_title: cmd.new_title
      }
  end
end

# Add apply function (event → state change)
def apply(%__MODULE__{tasks: tasks} = state, %TaskRenamed{} = event) do
  updated_tasks = update_in(tasks, [event.task_id, :title], fn _ -> event.new_title end)
  %__MODULE__{state | tasks: updated_tasks}
end
```

**Rules**:
- `execute/2`: Validates command, returns event(s) or `{:error, reason}`
- `apply/2`: Pure function, updates aggregate state from event (no side effects, no errors)
- Order matters: pattern match from most specific to least specific

### Step 4: Register in Router (Backend)

Edit `lib/task_list/task_lists/router.ex`:

```elixir
alias TaskList.TaskLists.Commands.RenameTask

dispatch(RenameTask, to: TaskListAggregate)
```

### Step 5: Update Projector (Backend)

Edit `lib/task_list/task_lists/projectors/task_list_projector.ex`:

```elixir
alias TaskList.TaskLists.Events.TaskRenamed

project(%TaskRenamed{} = event, _metadata, fn multi ->
  Ecto.Multi.update_all(
    multi,
    :task,
    from(t in Task, where: t.id == ^event.task_id),
    set: [title: event.new_title, updated_at: DateTime.utc_now()]
  )
end)
```

**Rules**:
- Use `on_conflict: :nothing` for inserts (idempotency)
- Use `update_all` for updates (works even if row doesn't exist yet during replay)
- Always update `updated_at` timestamp

### Step 6: Add to Command Controller (Backend)

Edit `lib/task_list_web/controllers/command_controller.ex`:

```elixir
alias TaskList.TaskLists.Commands.RenameTask

defp build_command("RenameTask", %{"task_list_id" => list_id, "task_id" => task_id, "new_title" => new_title}) do
  {:ok, %RenameTask{task_list_id: list_id, task_id: task_id, new_title: new_title}}
end
```

### Step 7: Add Error Handler (Backend, if needed)

Edit `lib/task_list_web/controllers/fallback_controller.ex`:

```elixir
def call(conn, {:error, :task_archived}) do
  conn
  |> put_status(:unprocessable_entity)
  |> put_view(json: TaskListWeb.ErrorJSON)
  |> render(:error, message: "Cannot rename archived task")
end
```

### Step 8: Add TypeScript Types (Frontend)

Edit `frontend/src/types/index.ts`:

```typescript
// Add to CommandType union
export type CommandType =
  | 'CreateTaskList'
  | 'CreateTask'
  | 'CompleteTask'
  | 'UncompleteTask'
  | 'ArchiveTask'
  | 'RenameTask';  // Add this

// Add payload type
export interface RenameTaskPayload {
  task_list_id: string;
  task_id: string;
  new_title: string;
}
```

### Step 9: Add Command Function (Frontend)

Edit `frontend/src/api/commands.ts`:

```typescript
export async function renameTask(taskListId: string, taskId: string, newTitle: string): Promise<void> {
  const payload = {
    task_list_id: taskListId,
    task_id: taskId,
    new_title: newTitle,
  };
  await dispatchCommand('RenameTask', payload);
}
```

### Step 10: Add to Hook (Frontend)

Edit `frontend/src/hooks/useTasks.ts`:

```typescript
import { renameTask } from '../api/commands';

// Inside the hook, add:
const rename = useCallback(async (taskId: string, newTitle: string) => {
  if (!taskListId) throw new Error('No task list selected');
  try {
    setError(null);
    await renameTask(taskListId, taskId, newTitle);
    await refresh();
  } catch (e) {
    const message = e instanceof Error ? e.message : 'Failed to rename task';
    setError(message);
    throw e;
  }
}, [taskListId, refresh]);

// Add to return object
return {
  // ... existing
  rename,
};
```

### Step 11: Use in Component (Frontend)

Edit component to use the new function from the hook.

## File Naming Conventions

| Type | Location | Naming |
|------|----------|--------|
| Command | `lib/task_list/task_lists/commands/` | `snake_case.ex`, module `PascalCase` |
| Event | `lib/task_list/task_lists/events/` | `snake_case.ex`, module `PascalCase` |
| Projection | `lib/task_list/task_lists/projections/` | Ecto schema, singular |
| Component | `frontend/src/components/` | `PascalCase.tsx` |
| Hook | `frontend/src/hooks/` | `useCamelCase.ts` |
| API | `frontend/src/api/` | `camelCase.ts` |

## Common Patterns

### Optimistic Updates (Frontend)

For better UX, update UI before server confirms:

```typescript
const complete = useCallback(async (taskId: string) => {
  // Optimistic update
  setTasks(prev => prev.map(t =>
    t.id === taskId ? { ...t, completed: true } : t
  ));

  try {
    await completeTask(taskListId, taskId);
  } catch (e) {
    // Rollback on error
    await refresh();
    throw e;
  }
}, [taskListId, refresh]);
```

### Multi-Event Commands

An aggregate can return multiple events:

```elixir
def execute(%__MODULE__{}, %CompleteAllTasks{} = cmd) do
  # Return a list of events
  Enum.map(active_task_ids, fn task_id ->
    %TaskCompleted{task_list_id: cmd.task_list_id, task_id: task_id}
  end)
end
```

### Idempotency Keys

Frontend generates `command_id` for each command. Same `command_id` = same command, won't execute twice:

```typescript
// In commands.ts - already implemented
const command: Command<T> = {
  command_id: crypto.randomUUID(),  // Unique per command instance
  // ...
};
```

### Process Managers (Sagas)

For workflows spanning multiple aggregates, use Commanded process managers:

```elixir
defmodule TaskList.ProcessManagers.TaskListWorkflow do
  use Commanded.ProcessManagers.ProcessManager,
    application: TaskList.App,
    name: __MODULE__

  # React to events, dispatch new commands
end
```

## Testing

### Aggregate Tests

```elixir
defmodule TaskList.TaskLists.Aggregates.TaskListTest do
  use ExUnit.Case

  alias TaskList.TaskLists.Aggregates.TaskList
  alias TaskList.TaskLists.Commands.CreateTaskList
  alias TaskList.TaskLists.Events.TaskListCreated

  test "creates a task list" do
    cmd = %CreateTaskList{task_list_id: "123", name: "Test"}

    assert %TaskListCreated{task_list_id: "123", name: "Test"} =
      TaskList.execute(%TaskList{}, cmd)
  end
end
```

### API Tests

```elixir
defmodule TaskListWeb.CommandControllerTest do
  use TaskListWeb.ConnCase

  test "accepts valid command", %{conn: conn} do
    conn = post(conn, "/api/commands", %{
      command_id: "test-123",
      type: "CreateTaskList",
      timestamp: DateTime.utc_now() |> DateTime.to_iso8601(),
      payload: %{task_list_id: "list-123", name: "Test"}
    })

    assert %{"status" => "accepted"} = json_response(conn, 202)
  end
end
```

## Debugging

### View Event Store

```elixir
# In IEx
TaskList.EventStore.stream_all_forward() |> Enum.to_list()
```

### View Aggregate State

```elixir
# In IEx
TaskList.App.aggregate_state(TaskList.TaskLists.Aggregates.TaskList, "list-id")
```

### Reset Projection

```elixir
# Delete projection tracking, will re-process all events
TaskList.Repo.delete_all(from p in "projection_versions", where: p.projection_name == "TaskList.TaskLists.Projectors.TaskListProjector")
```

## Checklist for New Features

- [ ] Command struct created
- [ ] Event struct created
- [ ] Aggregate `execute/2` handles command
- [ ] Aggregate `apply/2` handles event
- [ ] Router dispatches command
- [ ] Projector handles event
- [ ] Controller builds command from JSON
- [ ] Fallback controller handles errors
- [ ] TypeScript types added
- [ ] API command function added
- [ ] Hook function added
- [ ] Component uses hook
- [ ] Tests written
