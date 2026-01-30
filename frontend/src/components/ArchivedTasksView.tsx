import type { Task } from '../types';

interface ArchivedTasksViewProps {
  tasks: Task[];
  onClose: () => void;
}

export function ArchivedTasksView({ tasks, onClose }: ArchivedTasksViewProps) {
  return (
    <div className="mt-6 border-t border-gray-200 pt-6">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-gray-700">Archived Tasks</h3>
        <button
          onClick={onClose}
          className="text-sm text-gray-500 hover:text-gray-700"
        >
          Hide
        </button>
      </div>

      {tasks.length === 0 ? (
        <p className="text-gray-500 text-sm">No archived tasks.</p>
      ) : (
        <div className="space-y-2">
          {tasks.map((task) => (
            <div
              key={task.id}
              className="flex items-center gap-3 p-3 bg-gray-50 rounded-lg border border-gray-200"
            >
              <span className={`flex-1 text-gray-500 ${task.completed ? 'line-through' : ''}`}>
                {task.title}
              </span>
              <span className="text-xs text-gray-400">Archived</span>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
