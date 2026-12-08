<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue';
import { useRouter } from 'vue-router';
import { authState, logoutAccount } from '../stores/auth';
import { avatarUrl } from '../services/api';

const router = useRouter();
const menuOpen = ref(false);
const menuRef = ref(null);

const homeRoute = computed(() => {
  if (authState.role === 'admin') return '/admin';
  if (authState.role === 'user') return '/user';
  return '/login';
});

const displayName = computed(() => {
  if (!authState.account) return '';
  return authState.role === 'admin'
    ? authState.account.login_id
    : authState.account.name;
});

const userAvatarSrc = computed(() => {
  if (authState.role === 'user' && authState.account?.avatar) {
    return avatarUrl(authState.account.avatar);
  }
  return '';
});

function toggleMenu() {
  menuOpen.value = !menuOpen.value;
}

function closeMenu() {
  menuOpen.value = false;
}

function handleOutsideClick(event) {
  if (menuRef.value && !menuRef.value.contains(event.target)) {
    closeMenu();
  }
}

function handleKeydown(event) {
  if (event.key === 'Escape') {
    closeMenu();
  }
}

async function handleLogout() {
  closeMenu();
  await logoutAccount();
  router.push('/login');
}

onMounted(() => {
  document.addEventListener('click', handleOutsideClick);
  document.addEventListener('keydown', handleKeydown);
});

onBeforeUnmount(() => {
  document.removeEventListener('click', handleOutsideClick);
  document.removeEventListener('keydown', handleKeydown);
});
</script>

<template>
  <header class="app-header">
    <div class="header-inner">
      <router-link :to="homeRoute" class="brand-link">
        <span class="brand-badge">No6</span>
        <span>Mini Shop — Team 5</span>
      </router-link>

      <nav class="header-nav" aria-label="Điều hướng chính">
        <router-link to="/shop" class="nav-link">Mua hàng</router-link>
        <template v-if="authState.role === 'admin'">
          <router-link to="/admin" class="nav-link" exact-active-class="router-link-active">
            Trang chủ Admin
          </router-link>
          <!-- Role B adds Category/Product/Order links here when merging -->
        </template>

        <template v-else-if="authState.role === 'user'">
          <router-link to="/user" class="nav-link" exact-active-class="router-link-active">
            Trang chủ User
          </router-link>
          <!-- Role C adds Cart/Orders links at later checkpoints -->
        </template>
      </nav>

      <div v-if="authState.authenticated" ref="menuRef" class="account-menu">
        <span class="avatar-circle" aria-hidden="true">
          <img v-if="userAvatarSrc" :src="userAvatarSrc" alt="">
          <svg v-else viewBox="0 0 24 24" width="20" height="20" fill="#64748b">
            <path d="M12 12c2.7 0 4.8-2.1 4.8-4.8S14.7 2.4 12 2.4 7.2 4.5 7.2 7.2 9.3 12 12 12zm0 2.4c-3.2 0-9.6 1.6-9.6 4.8v2.4h19.2v-2.4c0-3.2-6.4-4.8-9.6-4.8z" />
          </svg>
        </span>

        <button
          type="button"
          class="account-trigger"
          :aria-expanded="menuOpen ? 'true' : 'false'"
          aria-haspopup="menu"
          @click="toggleMenu"
        >
          <span>{{ displayName }}</span>
          <span aria-hidden="true">&#9662;</span>
        </button>

        <div v-if="menuOpen" class="account-dropdown" role="menu">
          <div class="dropdown-meta">
            <div><strong>{{ authState.role === 'admin' ? 'Quản trị viên' : 'Khách hàng' }}</strong></div>
            <div>Đăng nhập: {{ authState.account?.login_at || '—' }}</div>
          </div>
          <button type="button" class="dropdown-item danger" role="menuitem" @click="handleLogout">
            Đăng xuất
          </button>
        </div>
      </div>

      <div v-else>
        <router-link to="/login" class="btn btn-primary btn-sm">
          Đăng nhập
        </router-link>
      </div>
    </div>
  </header>
</template>
