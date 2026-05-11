export type AuthUser = {
  id: number;
  name: string;
  email: string;
};

export type LoginData = {
  user: AuthUser;
  token: string;
  token_type: string;
};
