export interface TaskList {
  id: string;
  name: string;
  tasks?: Task[];
  inserted_at: string;
  updated_at: string;
}

export interface Task {
  id: string;
  task_list_id: string;
  title: string;
  completed: boolean;
  archived: boolean;
  inserted_at: string;
  updated_at: string;
}

export type CommandType =
  | 'CreateTaskList'
  | 'CreateTask'
  | 'CompleteTask'
  | 'UncompleteTask'
  | 'ArchiveTask';

export interface Command<T = unknown> {
  command_id: string;
  type: CommandType;
  timestamp: string;
  payload: T;
}

export interface CreateTaskListPayload {
  task_list_id: string;
  name: string;
}

export interface CreateTaskPayload {
  task_list_id: string;
  task_id: string;
  title: string;
}

export interface TaskActionPayload {
  task_list_id: string;
  task_id: string;
}

export interface CommandResponse {
  status: string;
  command_id: string;
  message?: string;
}

export interface QueryResponse<T> {
  data: T;
}

export interface ErrorResponse {
  error: string;
}
