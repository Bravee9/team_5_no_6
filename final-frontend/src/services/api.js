/**
 * Shared HTTP API client for final-api
 * Maintainer: Role A (Bui Quang Chien - 23001837)
 *
 * Uses same-hostname default (`localhost:8000` or `127.0.0.1:8000`) so PHP
 * SameSite=Lax session cookies always attach cleanly on credentials: 'include'.
 */

let csrfToken = '';

export function getApiBaseUrl() {
  if (import.meta.env.VITE_API_BASE_URL) {
    return import.meta.env.VITE_API_BASE_URL.replace(/\/+$/, '');
  }
  if (typeof window !== 'undefined') {
    return `${window.location.protocol}//${window.location.hostname}:8000`;
  }
  return 'http://127.0.0.1:8000';
}

export function setCsrfToken(token) {
  if (typeof token === 'string' && token.length > 0) {
    csrfToken = token;
  }
}

export class ApiError extends Error {
  constructor(status, message, errors = {}) {
    super(message || 'Đã xảy ra lỗi khi gọi máy chủ.');
    this.name = 'ApiError';
    this.status = status;
    this.errors = errors || {};
  }
}

export async function apiRequest(path, { method = 'GET', params = null, body = null } = {}) {
  const url = new URL(`${getApiBaseUrl()}${path}`);
  if (params) {
    Object.entries(params).forEach(([key, value]) => {
      if (value !== undefined && value !== null && value !== '') {
        url.searchParams.set(key, String(value));
      }
    });
  }

  const headers = { Accept: 'application/json' };
  const isMutation = ['POST', 'PUT', 'DELETE'].includes(method.toUpperCase());

  if (isMutation && csrfToken) {
    headers['X-CSRF-Token'] = csrfToken;
  }

  const options = {
    method: method.toUpperCase(),
    headers,
    credentials: 'include'
  };

  if (body !== null) {
    headers['Content-Type'] = 'application/json';
    options.body = JSON.stringify(body);
  }

  let response;
  try {
    response = await fetch(url.toString(), options);
  } catch {
    throw new ApiError(0, 'Không thể kết nối tới máy chủ API. Hãy kiểm tra PHP server đang chạy.');
  }

  let payload = null;
  try {
    payload = await response.json();
  } catch {
    throw new ApiError(response.status, 'Phản hồi từ máy chủ không phải định dạng JSON hợp lệ.');
  }

  if (payload?.data?.csrf_token) {
    setCsrfToken(payload.data.csrf_token);
  }

  if (!response.ok || !payload?.success) {
    throw new ApiError(
      payload?.code || response.status,
      payload?.message || 'Yêu cầu thất bại.',
      payload?.errors || {}
    );
  }

  return payload;
}

export function avatarUrl(fileName) {
  if (!fileName) return '';
  return `${getApiBaseUrl()}/web/avatar/${encodeURIComponent(fileName)}`;
}
