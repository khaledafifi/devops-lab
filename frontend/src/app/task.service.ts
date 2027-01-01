import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { environment } from '../environments/environment';
import { TaskItem } from './models/task-item';

@Injectable({ providedIn: 'root' })
export class TaskService {
  private readonly http = inject(HttpClient);
  private readonly baseUrl = `${environment.apiUrl}/api/tasks`;

  getAll() {
    return this.http.get<TaskItem[]>(this.baseUrl);
  }

  create(title: string) {
    return this.http.post<TaskItem>(this.baseUrl, { title });
  }

  update(task: TaskItem) {
    return this.http.put<TaskItem>(`${this.baseUrl}/${task.id}`, {
      title: task.title,
      isDone: task.isDone,
    });
  }

  delete(id: number) {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
