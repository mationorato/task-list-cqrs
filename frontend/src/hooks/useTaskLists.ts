import { useState, useEffect, useCallback } from 'react';
import type { TaskList } from '../types';
import { fetchTaskLists } from '../api/queries';
import { createTaskList } from '../api/commands';

export function useTaskLists() {
  const [taskLists, setTaskLists] = useState<TaskList[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const refresh = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const lists = await fetchTaskLists();
      setTaskLists(lists);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to load task lists');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    refresh();
  }, [refresh]);

  const create = useCallback(async (name: string) => {
    try {
      setError(null);
      const result = await createTaskList(name);
      await refresh();
      return result;
    } catch (e) {
      const message = e instanceof Error ? e.message : 'Failed to create task list';
      setError(message);
      throw e;
    }
  }, [refresh]);

  return {
    taskLists,
    loading,
    error,
    refresh,
    create,
  };
}
