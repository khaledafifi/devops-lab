import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { App } from './app';
import { environment } from '../environments/environment';

describe('App', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
      providers: [provideHttpClient(), provideHttpClientTesting()],
    }).compileComponents();
  });

  it('should create the app', () => {
    const fixture = TestBed.createComponent(App);
    expect(fixture.componentInstance).toBeTruthy();
  });

  it('should render the app title and load tasks', async () => {
    const fixture = TestBed.createComponent(App);
    fixture.detectChanges();

    const httpTesting = TestBed.inject(HttpTestingController);
    const request = httpTesting.expectOne(`${environment.apiUrl}/api/tasks`);
    request.flush([{ id: 1, title: 'Learn CI/CD', isDone: false, createdAt: '2027-01-01T00:00:00Z' }]);

    await fixture.whenStable();
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    expect(compiled.querySelector('h1')?.textContent).toContain('DevOps Lab');
    expect(compiled.querySelectorAll('.tasks li').length).toBe(1);
    expect(compiled.querySelector('.tasks li')?.textContent).toContain('Learn CI/CD');
    httpTesting.verify();
  });
});
