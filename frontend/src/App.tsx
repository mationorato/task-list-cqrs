import { useState } from 'react';
import { useTaskLists } from './hooks/useTaskLists';
import { TaskListSidebar } from './components/TaskListSidebar';
import { TaskListView } from './components/TaskListView';

function App() {
  const { taskLists, loading, error, create } = useTaskLists();
  const [selectedListId, setSelectedListId] = useState<string | null>(null);

  return (
    <div className="flex h-screen bg-gray-100">
      <TaskListSidebar
        taskLists={taskLists}
        selectedId={selectedListId}
        onSelect={setSelectedListId}
        onCreate={create}
        loading={loading}
      />

      <div className="flex-1 flex flex-col">
        {error && (
          <div className="p-3 bg-red-50 border-b border-red-200 text-red-700 text-sm">
            {error}
          </div>
        )}
        <TaskListView taskListId={selectedListId} />
      </div>
    </div>
  );
}

export default App;
