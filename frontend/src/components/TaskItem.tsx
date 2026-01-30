import type { Task } from '../types';

interface TaskItemProps {
  task: Task;
  onComplete: (taskId: string) => void;
  onUncomplete: (taskId: string) => void;
  onArchive: (taskId: string) => void;
  disabled?: boolean;
}

export function TaskItem({ task, onComplete, onUncomplete, onArchive, disabled }: TaskItemProps) {
  return (
    <div className="flex items-center gap-3 p-3 bg-white rounded-lg shadow-sm border border-gray-200 group hover:border-gray-300 transition-colors">
      <button
        onClick={() => task.completed ? onUncomplete(task.id) : onComplete(task.id)}
        disabled={disabled}
        className={`w-5 h-5 rounded border-2 flex items-center justify-center transition-colors ${
          task.completed
            ? 'bg-green-500 border-green-500 text-white'
            : 'border-gray-300 hover:border-green-500'
        } ${disabled ? 'opacity-50 cursor-not-allowed' : 'cursor-pointer'}`}
      >
        {task.completed && (
          <svg className="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={3} d="M5 13l4 4L19 7" />
          </svg>
        )}
      </button>

      <span className={`flex-1 ${task.completed ? 'text-gray-400 line-through' : 'text-gray-800'}`}>
        {task.title}
      </span>

      {!task.archived && (
        <button
          onClick={() => onArchive(task.id)}
          disabled={disabled}
          className={`opacity-0 group-hover:opacity-100 text-gray-400 hover:text-red-500 transition-all ${
            disabled ? 'cursor-not-allowed' : ''
          }`}
          title="Archive task"
        >
          <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 8h14M5 8a2 2 0 110-4h14a2 2 0 110 4M5 8v10a2 2 0 002 2h10a2 2 0 002-2V8m-9 4h4" />
          </svg>
        </button>
      )}
    </div>
  );
}
