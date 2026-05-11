import { Component, EventEmitter, Input, Output } from '@angular/core';

@Component({
  selector: 'app-top-nav',
  standalone: true,
  templateUrl: './top-nav.component.html',
})
export class TopNavComponent {
  private readonly darkModeStorageKey = 'genbo_dark_mode';

  @Input() profileName = 'Profile';
  @Output() toggleSidebar = new EventEmitter<void>();
  @Output() logout = new EventEmitter<void>();
  @Output() editProfile = new EventEmitter<void>();

  isDarkMode = false;
  isProfileMenuOpen = false;

  constructor() {
    const savedPreference = localStorage.getItem(this.darkModeStorageKey);
    this.isDarkMode = savedPreference === 'true';

    if (this.isDarkMode) {
      document.documentElement.classList.add('dark');
    }
  }

  onToggleDarkMode(): void {
    this.isDarkMode = !this.isDarkMode;
    document.documentElement.classList.toggle('dark', this.isDarkMode);
    localStorage.setItem(this.darkModeStorageKey, String(this.isDarkMode));
  }

  onLogout(): void {
    this.isProfileMenuOpen = false;
    this.logout.emit();
  }

  onToggleSidebar(): void {
    this.toggleSidebar.emit();
  }

  onToggleProfileMenu(): void {
    this.isProfileMenuOpen = !this.isProfileMenuOpen;
  }

  onEditProfile(): void {
    this.isProfileMenuOpen = false;
    this.editProfile.emit();
  }
}
