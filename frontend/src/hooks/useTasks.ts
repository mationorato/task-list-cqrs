import { useState, useEffect, useCallback } from 'react';
import type { TaskList, Task } from '../types';
import { fetchTaskList, fetchArchivedTasks } from '../api/queries';
import { createTask, completeTask, uncompleteTask, archiveTask } from '../api/commands';

export function useTasks(taskListId: string | null) {
  const [taskList, setTaskList] = useState<TaskList | null>(null);
  const [archivedTasks, setArchivedTasks] = useState<Task[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [showArchived, setShowArchived] = useState(false);

  const refresh = useCallback(async () => {
    if (!taskListId) {
      setTaskList(null);
      setArchivedTasks([]);
      return;
    }

    try {
      setLoading(true);
      setError(null);
      const list = await fetchTaskList(taskListId);
      setTaskList(list);
      if (showArchived) {
        const archived = await fetchArchivedTasks(taskListId);
        setArchivedTasks(archived);
      }
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to load tasks');
    } finally {
      setLoading(false);
    }
  }, [taskListId, showArchived]);

  useEffect(() => {
    refresh();
  }, [refresh]);

  const loadArchived = useCallback(async () => {
    if (!taskListId) return;
    try {
      setShowArchived(true);
      const archived = await fetchArchivedTasks(taskListId);
      setArchivedTasks(archived);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to load archived tasks');
    }
  }, [taskListId]);

  const hideArchived = useCallback(() => {
    setShowArchived(false);
    setArchivedTasks([]);
  }, []);

  const create = useCallback(async (title: string) => {
    if (!taskListId) throw new Error('No task list selected');
    try {
      setError(null);
      await createTask(taskListId, title);
      await refresh();
    } catch (e) {
      const message = e instanceof Error ? e.message : 'Failed to create task';
      setError(message);
      throw e;
    }
  }, [taskListId, refresh]);

  const complete = useCallback(async (taskId: string) => {
    if (!taskListId) throw new Error('No task list selected');
    try {
      setError(null);
      await completeTask(taskListId, taskId);
      await refresh();
    } catch (e) {
      const message = e instanceof Error ? e.message : 'Failed to complete task';
      setError(message);
      throw e;
    }
  }, [taskListId, refresh]);

  const uncomplete = useCallback(async (taskId: string) => {
    if (!taskListId) throw new Error('No task list selected');
    try {
      setError(null);
      await uncompleteTask(taskListId, taskId);
      await refresh();
    } catch (e) {
      const message = e instanceof Error ? e.message : 'Failed to uncomplete task';
      setError(message);
      throw e;
    }
  }, [taskListId, refresh]);

  const archive = useCallback(async (taskId: string) => {
    if (!taskListId) throw new Error('No task list selected');
    try {
      setError(null);
      await archiveTask(taskListId, taskId);
      await refresh();
    } catch (e) {
      const message = e instanceof Error ? e.message : 'Failed to archive task';
      setError(message);
      throw e;
    }
  }, [taskListId, refresh]);

  return {
    taskList,
    tasks: taskList?.tasks || [],
    archivedTasks,
    loading,
    error,
    showArchived,
    refresh,
    create,
    complete,
    uncomplete,
    archive,
    loadArchived,
    hideArchived,
  };
}
