import { createRouter, createWebHistory } from 'vue-router';
import { authState, fetchMe } from '../stores/auth';

import LoginView from '../views/auth/LoginView.vue';
import AdminHomeView from '../views/admin/AdminHomeView.vue';
import UserHomeView from '../views/user/UserHomeView.vue';
import ShopView from '../views/user/ShopView.vue';

const routes = [
  { path: '/', redirect: '/login' },
  { path: '/login', name: 'login', component: LoginView, meta: { guestOnly: true } },

  // Role A (Bui Quang Chien) — No1 Admin & User Home shells
  { path: '/admin', name: 'admin-home', component: AdminHomeView, meta: { requiresRole: 'admin' } },
  { path: '/user', name: 'user-home', component: UserHomeView, meta: { requiresRole: 'user' } },

  // Role B (Le Kha Dung) — Add /admin/categories, /admin/categories/create (T2), etc. on Role B branch
  // Role C (Pham Hung) — No15 public catalog (T2)
  { path: '/shop', name: 'shop', component: ShopView },

  { path: '/:pathMatch(.*)*', redirect: '/login' },
];

const router = createRouter({
  history: createWebHistory(),
  routes,
});

router.beforeEach(async (to) => {
  await fetchMe();

  if (to.meta.guestOnly && authState.authenticated) {
    return authState.role === 'admin' ? '/admin' : '/user';
  }

  if (to.meta.requiresRole) {
    if (!authState.authenticated || authState.role !== to.meta.requiresRole) {
      return { path: '/login', query: { redirect: to.fullPath } };
    }
  }

  return true;
});

export default router;
