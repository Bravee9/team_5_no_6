<template>
  <div>
    <div class="page-header">
      <div>
        <h2 class="page-title">TRANG CHỦ (ADMIN)</h2>
        <p class="page-subtitle">
          Xin chào quản trị viên <strong>{{ authState.account?.login_id }}</strong>.
        </p>
      </div>
    </div>

    <section class="card">
      <h3 class="card-title">Danh mục chức năng quản trị</h3>
      <div class="menu-grid">
        <div class="menu-group">
          <h4>Tài khoản &amp; Báo cáo — Vai trò A (Chiến)</h4>
          <ul class="menu-list">
            <li><span class="menu-upcoming">No1. Đăng nhập / Phân quyền / Khung trang chủ (Đã xong T2)</span></li>
            <li><span class="menu-upcoming">No11. Quản lý user (Mốc T4)</span></li>
            <li><span class="menu-upcoming">No10. Báo cáo bán hàng (Mốc T5)</span></li>
          </ul>
        </div>

        <div class="menu-group">
          <h4>Danh mục &amp; Sản phẩm — Vai trò B (Dũng)</h4>
          <ul class="menu-list">
            <li><span class="menu-upcoming">No2. Danh mục &gt; Tìm kiếm (T2 — chờ nhánh B)</span></li>
            <li><span class="menu-upcoming">No3. Danh mục &gt; Đăng ký (T2 — chờ nhánh B)</span></li>
            <li><span class="menu-upcoming">No4–No7. Sửa danh mục &amp; CRUD sản phẩm (Mốc T4)</span></li>
          </ul>
        </div>

        <div class="menu-group">
          <h4>Đơn hàng — Vai trò B &amp; C (Dũng &amp; Hưng)</h4>
          <ul class="menu-list">
            <li><span class="menu-upcoming">No8. Đơn hàng &gt; Tìm kiếm (T4 — Vai trò B)</span></li>
            <li><span class="menu-upcoming">No9. Đơn hàng &gt; Chi tiết &amp; xử lý (T4 — Vai trò C)</span></li>
          </ul>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup>
import { authState } from '../../stores/auth';
</script>
