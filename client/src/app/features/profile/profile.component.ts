import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { finalize } from 'rxjs';
import { AuthService } from '../../core/services/auth.service';
import { AuthUser } from '../../core/models/auth.model';

@Component({
  selector: 'app-profile',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  templateUrl: './profile.component.html',
})
export class ProfileComponent {
  user: AuthUser | null = null;
  isSaving = false;
  successMessage: string | null = null;
  errorMessage: string | null = null;

  readonly form = this.fb.group({
    name: ['', [Validators.required, Validators.maxLength(255)]],
    email: ['', [Validators.required, Validators.email, Validators.maxLength(255)]],
  });

  constructor(
    private readonly authService: AuthService,
    private readonly fb: FormBuilder
  ) {
    this.authService.currentUser$.subscribe((user) => {
      this.user = user;
      this.form.patchValue({
        name: user?.name ?? '',
        email: user?.email ?? '',
      });
    });
  }

  submit(): void {
    if (this.form.invalid || this.isSaving) {
      this.form.markAllAsTouched();
      return;
    }

    this.isSaving = true;
    this.successMessage = null;
    this.errorMessage = null;

    this.authService
      .updateProfile({
        name: this.form.controls.name.value ?? '',
        email: this.form.controls.email.value ?? '',
      })
      .pipe(finalize(() => (this.isSaving = false)))
      .subscribe({
        next: (response) => {
          if (!response.success) {
            this.errorMessage = response.message;
            return;
          }
          this.successMessage = response.message;
        },
        error: (error) => {
          this.errorMessage =
            error?.error?.message ?? 'Unable to update profile. Please try again.';
        },
      });
  }
}
