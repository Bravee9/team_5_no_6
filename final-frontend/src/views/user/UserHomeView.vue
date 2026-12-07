<template>
  <div>
    <div class="page-header">
      <div>
        <h2 class="page-title">TRANG CHỦ (USER)</h2>
        <p class="page-subtitle">
          Xin chào <strong>{{ authState.account?.name }}</strong> ({{ authState.account?.email }}).
        </p>
      </div>
    </div>

    <section class="card">
      <h3 class="card-title">Danh mục chức năng khách hàng</h3>
      <div class="menu-grid">
        <div class="menu-group">
          <h4>Tài khoản — Vai trò A (Chiến)</h4>
          <ul class="menu-list">
            <li><span class="menu-upcoming">No1. Đăng nhập / Phân quyền / Khung trang chủ (Đã xong T2)</span></li>
            <li><span class="menu-upcoming">No14. Hồ sơ cá nhân &amp; Đổi mật khẩu (Mốc T5)</span></li>
          </ul>
        </div>

        <div class="menu-group">
          <h4>Mua hàng &amp; Đơn hàng — Vai trò C (Hưng)</h4>
          <ul class="menu-list">
            <li><span class="menu-upcoming">No15. Mua hàng &gt; Tìm kiếm sản phẩm (T2 — chờ nhánh C)</span></li>
            <li><span class="menu-upcoming">No16. Giỏ hàng (Mốc T4)</span></li>
            <li><span class="menu-upcoming">No17. Đặt hàng (Mốc T4)</span></li>
            <li><span class="menu-upcoming">No18. Đơn hàng của tôi (Mốc T5)</span></li>
          </ul>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup>
import { authState } from '../../stores/auth';
</script>
