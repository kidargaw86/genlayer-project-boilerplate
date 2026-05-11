import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { BehaviorSubject, Observable, tap } from 'rxjs';
import { environment } from '../../../environments/environment';
import { ApiResponse } from '../models/api-response.model';
import { AuthUser, LoginData } from '../models/auth.model';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly tokenStorageKey = 'genbo_access_token';
  private readonly userStorageKey = 'genbo_user';
  private readonly authState$ = new BehaviorSubject<boolean>(this.hasToken());
  private readonly userState$ = new BehaviorSubject<AuthUser | null>(
    this.getStoredUser()
  );

  constructor(private readonly http: HttpClient) {}

  get isAuthenticated$(): Observable<boolean> {
    return this.authState$.asObservable();
  }

  get currentUser$(): Observable<AuthUser | null> {
    return this.userState$.asObservable();
  }

  get token(): string | null {
    return localStorage.getItem(this.tokenStorageKey);
  }

  login(email: string, password: string): Observable<ApiResponse<LoginData>> {
    return this.http
      .post<ApiResponse<LoginData>>(`${environment.apiBaseUrl}/api/auth/login`, {
        email,
        password,
      })
      .pipe(
        tap((response) => {
          if (response.success && response.data) {
            this.setSession(response.data);
          }
        })
      );
  }

  logout(): Observable<ApiResponse<{ message: string }>> {
    return this.http
      .post<ApiResponse<{ message: string }>>(
        `${environment.apiBaseUrl}/api/auth/logout`,
        {}
      )
      .pipe(tap(() => this.clearSession()));
  }

  fetchMe(): Observable<ApiResponse<AuthUser>> {
    return this.http
      .get<ApiResponse<AuthUser>>(`${environment.apiBaseUrl}/api/auth/me`)
      .pipe(tap((response) => this.syncUserFromResponse(response)));
  }

  updateProfile(payload: {
    name: string;
    email: string;
  }): Observable<ApiResponse<AuthUser>> {
    return this.http
      .put<ApiResponse<AuthUser>>(
        `${environment.apiBaseUrl}/api/auth/profile`,
        payload
      )
      .pipe(tap((response) => this.syncUserFromResponse(response)));
  }

  isAuthenticated(): boolean {
    return this.authState$.value;
  }

  clearSession(): void {
    localStorage.removeItem(this.tokenStorageKey);
    localStorage.removeItem(this.userStorageKey);
    this.authState$.next(false);
    this.userState$.next(null);
  }

  private setSession(data: LoginData): void {
    localStorage.setItem(this.tokenStorageKey, data.token);
    this.storeUser(data.user);
    this.authState$.next(true);
    this.userState$.next(data.user);
  }

  private hasToken(): boolean {
    return Boolean(localStorage.getItem(this.tokenStorageKey));
  }

  private storeUser(user: AuthUser): void {
    localStorage.setItem(this.userStorageKey, JSON.stringify(user));
  }

  private syncUserFromResponse(response: ApiResponse<AuthUser>): void {
    if (response.success && response.data) {
      this.storeUser(response.data);
      this.userState$.next(response.data);
    }
  }

  private getStoredUser(): AuthUser | null {
    const raw = localStorage.getItem(this.userStorageKey);
    if (!raw) {
      return null;
    }

    try {
      return JSON.parse(raw) as AuthUser;
    } catch {
      return null;
    }
  }
}
