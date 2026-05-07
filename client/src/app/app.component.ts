import { Component } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { environment } from '../environments/environment';

type HealthResponse = {
  status: string;
  service: string;
  timestamp: string;
};

@Component({
  selector: 'app-root',
  standalone: true,
  template: `
    <h1>Hello World from Angular Client</h1>
    <p>API health: {{ healthText }}</p>
  `,
  styleUrl: './app.component.scss',
})
export class AppComponent {
  healthText = 'Loading...';

  constructor(private readonly http: HttpClient) {
    this.http
      .get<HealthResponse>(`${environment.apiBaseUrl}/api/health`)
      .subscribe({
        next: (response) => {
          this.healthText = `${response.status} (${response.service})`;
        },
        error: () => {
          this.healthText = 'Unavailable';
        },
      });
  }
}
