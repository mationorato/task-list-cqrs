import type {
  Command,
  CommandType,
  CommandResponse,
  CreateTaskListPayload,
  CreateTaskPayload,
  TaskActionPayload,
} from '../types';

function generateUUID(): string {
  return crypto.randomUUID();
}

async function dispatchCommand<T>(type: CommandType, payload: T): Promise<CommandResponse> {
  const command: Command<T> = {
    command_id: generateUUID(),
    type,
    timestamp: new Date().toISOString(),
    payload,
  };

  const response = await fetch('/api/commands', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(command),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.error || 'Command failed');
  }

  return response.json();
}

export async function createTaskList(name: string): Promise<{ id: string }> {
  const task_list_id = generateUUID();
  const payload: CreateTaskListPayload = {
    task_list_id,
    name,
  };
  await dispatchCommand('CreateTaskList', payload);
  return { id: task_list_id };
}

export async function createTask(taskListId: string, title: string): Promise<{ id: string }> {
  const task_id = generateUUID();
  const payload: CreateTaskPayload = {
    task_list_id: taskListId,
    task_id,
    title,
  };
  await dispatchCommand('CreateTask', payload);
  return { id: task_id };
}

export async function completeTask(taskListId: string, taskId: string): Promise<void> {
  const payload: TaskActionPayload = {
    task_list_id: taskListId,
    task_id: taskId,
  };
  await dispatchCommand('CompleteTask', payload);
}

export async function uncompleteTask(taskListId: string, taskId: string): Promise<void> {
  const payload: TaskActionPayload = {
    task_list_id: taskListId,
    task_id: taskId,
  };
  await dispatchCommand('UncompleteTask', payload);
}

export async function archiveTask(taskListId: string, taskId: string): Promise<void> {
  const payload: TaskActionPayload = {
    task_list_id: taskListId,
    task_id: taskId,
  };
  await dispatchCommand('ArchiveTask', payload);
}
