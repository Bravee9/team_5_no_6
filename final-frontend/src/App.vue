<script setup>
import AppHeader from './components/AppHeader.vue';
</script>

<template>
  <div class="app-shell">
    <AppHeader />
    <main class="app-main">
      <router-view />
    </main>
    <footer class="app-footer">
      MAT3542 1 — Đồ án cuối kỳ: Team 5 (No6: Quản lý sản phẩm — Mini Shop) · Checkpoint T2
    </footer>
  </div>
</template>
