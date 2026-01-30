import { useTasks } from '../hooks/useTasks';
import { TaskItem } from './TaskItem';
import { CreateTaskForm } from './CreateTaskForm';
import { ArchivedTasksView } from './ArchivedTasksView';

interface TaskListViewProps {
  taskListId: string | null;
}

export function TaskListView({ taskListId }: TaskListViewProps) {
  const {
    taskList,
    tasks,
    archivedTasks,
    loading,
    error,
    showArchived,
    create,
    complete,
    uncomplete,
    archive,
    loadArchived,
    hideArchived,
  } = useTasks(taskListId);

  if (!taskListId) {
    return (
      <div className="flex-1 flex items-center justify-center bg-white">
        <p className="text-gray-500">Select a task list to get started</p>
      </div>
    );
  }

  if (loading && !taskList) {
    return (
      <div className="flex-1 flex items-center justify-center bg-white">
        <p className="text-gray-500">Loading...</p>
      </div>
    );
  }

  if (!taskList) {
    return (
      <div className="flex-1 flex items-center justify-center bg-white">
        <p className="text-gray-500">Task list not found</p>
      </div>
    );
  }

  return (
    <div className="flex-1 bg-white p-6 overflow-y-auto">
      <div className="max-w-2xl mx-auto">
        <h2 className="text-2xl font-bold text-gray-800 mb-6">{taskList.name}</h2>

        {error && (
          <div className="mb-4 p-3 bg-red-50 border border-red-200 rounded-lg text-red-700 text-sm">
            {error}
          </div>
        )}

        <div className="mb-6">
          <CreateTaskForm onSubmit={create} disabled={loading} />
        </div>

        {tasks.length === 0 ? (
          <p className="text-gray-500 text-center py-8">No tasks yet. Add one above!</p>
        ) : (
          <div className="space-y-2">
            {tasks.map((task) => (
              <TaskItem
                key={task.id}
                task={task}
                onComplete={complete}
                onUncomplete={uncomplete}
                onArchive={archive}
                disabled={loading}
              />
            ))}
          </div>
        )}

        {showArchived ? (
          <ArchivedTasksView tasks={archivedTasks} onClose={hideArchived} />
        ) : (
          <div className="mt-6 text-center">
            <button
              onClick={loadArchived}
              className="text-sm text-gray-500 hover:text-gray-700"
            >
              Show archived tasks
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
