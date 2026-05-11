export type ApiMeta = {
  timestamp: string;
  api_version: string;
  pagination?: {
    current_page: number;
    last_page: number;
    per_page: number;
    total: number;
    from: number | null;
    to: number | null;
    has_more_pages: boolean;
  };
};

export type ApiResponse<TData> = {
  success: boolean;
  message: string;
  data: TData | null;
  errors: Record<string, string[]> | null;
  meta: ApiMeta;
};
