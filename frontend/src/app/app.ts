import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { environment } from '../environments/environment';
import { TaskItem } from './models/task-item';
import { TaskService } from './task.service';

@Component({
  selector: 'app-root',
  imports: [FormsModule],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App implements OnInit {
  private readonly taskService = inject(TaskService);

  protected readonly apiUrl = environment.apiUrl;
  protected readonly tasks = signal<TaskItem[]>([]);
  protected readonly loading = signal(true);
  protected readonly saving = signal(false);
  protected readonly error = signal<string | null>(null);
  protected readonly newTitle = signal('');

  ngOnInit(): void {
    this.load();
  }

  protected load(): void {
    this.loading.set(true);
    this.error.set(null);
    this.taskService.getAll().subscribe({
      next: (tasks) => {
        this.tasks.set(tasks);
        this.loading.set(false);
      },
      error: (err) => {
        console.error(err);
        this.error.set('Could not load tasks. Is the API running?');
        this.loading.set(false);
      },
    });
  }

  protected addTask(): void {
    const title = this.newTitle().trim();
    if (!title) {
      return;
    }

    this.saving.set(true);
    this.error.set(null);
    this.taskService.create(title).subscribe({
      next: (task) => {
        this.tasks.update((list) => [task, ...list]);
        this.newTitle.set('');
        this.saving.set(false);
      },
      error: (err) => {
        console.error(err);
        this.error.set('Could not add the task.');
        this.saving.set(false);
      },
    });
  }

  protected toggleDone(task: TaskItem): void {
    this.error.set(null);
    this.taskService.update({ ...task, isDone: !task.isDone }).subscribe({
      next: (saved) =>
        this.tasks.update((list) => list.map((t) => (t.id === saved.id ? saved : t))),
      error: (err) => {
        console.error(err);
        this.error.set('Could not update the task.');
      },
    });
  }

  protected deleteTask(task: TaskItem): void {
    this.error.set(null);
    this.taskService.delete(task.id).subscribe({
      next: () => this.tasks.update((list) => list.filter((t) => t.id !== task.id)),
      error: (err) => {
        console.error(err);
        this.error.set('Could not delete the task.');
      },
    });
  }

  protected remaining(): number {
    return this.tasks().filter((t) => !t.isDone).length;
  }
}
