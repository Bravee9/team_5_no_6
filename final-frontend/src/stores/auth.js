import { reactive } from 'vue';
import { apiRequest } from '../services/api';

/**
 * Reactive Authentication Store (Admin / User session sync)
 * Maintainer: Role A (Bui Quang Chien - 23001837)
 */
export const authState = reactive({
  loaded: false,
  authenticated: false,
  role: null,      // 'admin' | 'user' | null
  account: null
});

export async function fetchMe(force = false) {
  if (authState.loaded && !force) {
    return authState;
  }

  try {
    const res = await apiRequest('/app/controller/auth.php', {
      method: 'GET',
      params: { action: 'me' }
    });
    authState.authenticated = Boolean(res.data?.authenticated);
    authState.role = res.data?.role || null;
    authState.account = res.data?.account || null;
  } catch {
    authState.authenticated = false;
    authState.role = null;
    authState.account = null;
  } finally {
    authState.loaded = true;
  }

  return authState;
}

export async function loginAccount(loginId, password) {
  const res = await apiRequest('/app/controller/auth.php', {
    method: 'POST',
    params: { action: 'login' },
    body: { login_id: loginId, password }
  });

  authState.loaded = true;
  authState.authenticated = true;
  authState.role = res.data?.role || null;
  authState.account = res.data?.account || null;
  return res.data;
}

export async function logoutAccount() {
  try {
    await apiRequest('/app/controller/auth.php', {
      method: 'POST',
      params: { action: 'logout' }
    });
  } finally {
    authState.authenticated = false;
    authState.role = null;
    authState.account = null;
    authState.loaded = true;
  }
}
