import type { TaskList, Task, QueryResponse } from '../types';

export async function fetchTaskLists(): Promise<TaskList[]> {
  const response = await fetch('/api/queries/task-lists');
  if (!response.ok) {
    throw new Error('Failed to fetch task lists');
  }
  const data: QueryResponse<TaskList[]> = await response.json();
  return data.data;
}

export async function fetchTaskList(id: string): Promise<TaskList | null> {
  const response = await fetch(`/api/queries/task-lists/${id}`);
  if (response.status === 404) {
    return null;
  }
  if (!response.ok) {
    throw new Error('Failed to fetch task list');
  }
  const data: QueryResponse<TaskList> = await response.json();
  return data.data;
}

export async function fetchArchivedTasks(taskListId: string): Promise<Task[]> {
  const response = await fetch(`/api/queries/task-lists/${taskListId}/archived`);
  if (!response.ok) {
    throw new Error('Failed to fetch archived tasks');
  }
  const data: QueryResponse<Task[]> = await response.json();
  return data.data;
}
