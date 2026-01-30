import type { TaskList } from '../types';
import { CreateListForm } from './CreateListForm';

interface TaskListSidebarProps {
  taskLists: TaskList[];
  selectedId: string | null;
  onSelect: (id: string) => void;
  onCreate: (name: string) => Promise<{ id: string }>;
  loading?: boolean;
}

export function TaskListSidebar({ taskLists, selectedId, onSelect, onCreate, loading }: TaskListSidebarProps) {
  return (
    <div className="w-64 bg-gray-50 border-r border-gray-200 flex flex-col h-full">
      <div className="p-4 border-b border-gray-200">
        <h1 className="text-xl font-bold text-gray-800">Task Lists</h1>
      </div>

      <div className="flex-1 overflow-y-auto">
        {loading ? (
          <div className="p-4 text-gray-500">Loading...</div>
        ) : taskLists.length === 0 ? (
          <div className="p-4 text-gray-500 text-sm">No task lists yet. Create one below.</div>
        ) : (
          <ul className="py-2">
            {taskLists.map((list) => (
              <li key={list.id}>
                <button
                  onClick={() => onSelect(list.id)}
                  className={`w-full text-left px-4 py-2 hover:bg-gray-100 transition-colors ${
                    selectedId === list.id ? 'bg-blue-50 text-blue-700 border-r-2 border-blue-500' : 'text-gray-700'
                  }`}
                >
                  {list.name}
                </button>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="border-t border-gray-200">
        <CreateListForm
          onSubmit={onCreate}
          onCreated={onSelect}
        />
      </div>
    </div>
  );
}
