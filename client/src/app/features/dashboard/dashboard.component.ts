import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { AuthService } from '../../core/services/auth.service';
import { AuthUser } from '../../core/models/auth.model';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './dashboard.component.html',
})
export class DashboardComponent {
  user: AuthUser | null = null;

  constructor(private readonly authService: AuthService) {
    this.authService.currentUser$.subscribe((user) => {
      this.user = user;
    });
  }
}
