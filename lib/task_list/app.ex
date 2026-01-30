defmodule TaskList.App do
  use Commanded.Application,
    otp_app: :task_list,
    event_store: [
      adapter: Commanded.EventStore.Adapters.EventStore,
      event_store: TaskList.EventStore
    ]

  router(TaskList.TaskLists.Router)
end
