import { Component } from '@angular/core';
import { AsyncPipe, CommonModule } from '@angular/common';
import { Router, RouterOutlet } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';
import { SidebarComponent } from './components/sidebar/sidebar.component';
import { TopNavComponent } from './components/top-nav/top-nav.component';

@Component({
  selector: 'app-layout',
  standalone: true,
  imports: [
    CommonModule,
    AsyncPipe,
    RouterOutlet,
    SidebarComponent,
    TopNavComponent,
  ],
  templateUrl: './app-layout.component.html',
})
export class AppLayoutComponent {
  isSidebarCollapsed = false;

  constructor(
    readonly authService: AuthService,
    private readonly router: Router
  ) {
    this.authService.fetchMe().subscribe({
      error: () => {
        this.authService.clearSession();
        void this.router.navigate(['/login']);
      },
    });
  }

  logout(): void {
    this.authService.logout().subscribe({
      next: () => {
        void this.router.navigate(['/login']);
      },
      error: () => {
        this.authService.clearSession();
        void this.router.navigate(['/login']);
      },
    });
  }

  toggleSidebar(): void {
    this.isSidebarCollapsed = !this.isSidebarCollapsed;
  }

  onEditProfile(): void {
    void this.router.navigate(['/profile']);
  }
}
