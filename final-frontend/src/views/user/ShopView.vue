<script setup>
import { onBeforeUnmount, onMounted, reactive, ref } from 'vue';
import { apiRequest, avatarUrl } from '../../services/api';

const filters = reactive({ q: '', category_id: '' });
let appliedFilters = { q: '', category_id: '' };
const perPage = ref(10);
const items = ref([]);
const categories = ref([]);
const pagination = ref({ page: 1, per_page: 10, total: 0, total_pages: 1 });
const loading = ref(false);
const error = ref('');
const fieldErrors = ref({});
const failedImages = ref(new Set());
const numberFormat = new Intl.NumberFormat('vi-VN');
let requestId = 0;

async function loadProducts(page = 1) {
  const currentRequest = ++requestId;
  loading.value = true;
  error.value = '';
  fieldErrors.value = {};

  try {
    const response = await apiRequest('/app/controller/shop/products.php', {
      params: { ...appliedFilters, page, per_page: perPage.value },
    });
    if (currentRequest !== requestId) return;
    items.value = response.data.items;
    categories.value = response.data.categories;
    pagination.value = response.data.pagination;
  } catch (exception) {
    if (currentRequest !== requestId) return;
    items.value = [];
    error.value = exception.message;
    fieldErrors.value = exception.errors || {};
  } finally {
    if (currentRequest === requestId) loading.value = false;
  }
}

function searchProducts() {
  appliedFilters = { q: filters.q.trim(), category_id: filters.category_id };
  loadProducts(1);
}

function resetFilters() {
  filters.q = '';
  filters.category_id = '';
  searchProducts();
}

function imageFailed(id) {
  failedImages.value = new Set([...failedImages.value, id]);
}

onMounted(() => loadProducts());
onBeforeUnmount(() => { requestId += 1; });
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <h2 class="page-title">MUA HÀNG</h2>
        <p class="page-subtitle">Tìm kiếm sản phẩm theo từ khóa và danh mục.</p>
      </div>
    </div>

    <section class="card" aria-labelledby="shop-search-title">
      <h3 id="shop-search-title" class="card-title">Tìm kiếm sản phẩm</h3>
      <form class="filter-bar" @submit.prevent="searchProducts">
        <div class="filter-field">
          <label for="shop-keyword" class="form-label">Từ khóa</label>
          <input
            id="shop-keyword" v-model="filters.q" type="search" maxlength="100"
            class="form-control" placeholder="Tên hoặc mô tả sản phẩm"
            :aria-invalid="Boolean(fieldErrors.q)" :disabled="loading"
            :aria-describedby="fieldErrors.q ? 'shop-keyword-error' : undefined"
          >
          <p v-if="fieldErrors.q" id="shop-keyword-error" class="field-error">{{ fieldErrors.q }}</p>
        </div>
        <div class="filter-field">
          <label for="shop-category" class="form-label">Danh mục</label>
          <select
            id="shop-category" v-model="filters.category_id" class="form-control"
            :aria-invalid="Boolean(fieldErrors.category_id)" :disabled="loading"
            :aria-describedby="fieldErrors.category_id ? 'shop-category-error' : undefined"
          >
            <option value="">Tất cả danh mục</option>
            <option v-for="category in categories" :key="category.id" :value="category.id">
              {{ category.name }}
            </option>
          </select>
          <p v-if="fieldErrors.category_id" id="shop-category-error" class="field-error">{{ fieldErrors.category_id }}</p>
        </div>
        <button type="submit" class="btn btn-primary" :disabled="loading">Tìm kiếm</button>
        <button type="button" class="btn" :disabled="loading" @click="resetFilters">Xóa bộ lọc</button>
      </form>
    </section>

    <div v-if="error" class="alert alert-danger" role="alert">
      {{ error }}
      <button type="button" class="btn btn-sm" :disabled="loading" @click="loadProducts(pagination.page)">Thử lại</button>
    </div>

    <section class="card" aria-labelledby="shop-results-title" :aria-busy="loading">
      <div class="toolbar-meta">
        <h3 id="shop-results-title" class="shop-results-title" aria-live="polite">
          {{ loading ? 'Đang tải sản phẩm…' : error ? 'Chưa tải được kết quả' : `Số sản phẩm tìm thấy: ${pagination.total}` }}
        </h3>
        <label for="shop-per-page">
          Số dòng mỗi trang
          <select id="shop-per-page" v-model.number="perPage" class="form-control per-page-select" :disabled="loading" @change="loadProducts(1)">
            <option :value="10">10</option>
            <option :value="20">20</option>
          </select>
        </label>
      </div>

      <div v-if="!loading && !error" class="table-wrap">
        <table class="data-table shop-table">
          <caption class="shop-caption">Sản phẩm được sắp xếp từ mới nhất.</caption>
          <thead>
            <tr><th scope="col">STT</th><th scope="col">Ảnh</th><th scope="col">Tên sản phẩm</th><th scope="col">Danh mục</th><th scope="col">Giá bán</th><th scope="col">Còn lại</th></tr>
          </thead>
          <tbody>
            <tr v-for="(product, index) in items" :key="product.id">
              <td>{{ (pagination.page - 1) * pagination.per_page + index + 1 }}</td>
              <td>
                <span class="thumb-box">
                  <img v-if="product.avatar && !failedImages.has(product.id)" :src="avatarUrl(product.avatar)" :alt="product.name" loading="lazy" @error="imageFailed(product.id)">
                  <span v-else>Chưa có ảnh</span>
                </span>
              </td>
              <td>{{ product.name }}</td>
              <td>{{ product.category_name }}</td>
              <td class="price-text">{{ numberFormat.format(product.price) }} đ</td>
              <td>
                <span v-if="product.quantity === 0" class="badge badge-danger">Hết hàng</span>
                <span v-else>{{ numberFormat.format(product.quantity) }}</span>
              </td>
            </tr>
            <tr v-if="items.length === 0"><td colspan="6" class="text-center">Không tìm thấy sản phẩm phù hợp.</td></tr>
          </tbody>
        </table>
      </div>

      <nav v-if="!loading && !error" class="pagination-bar" aria-label="Phân trang sản phẩm">
        <span>Trang {{ pagination.page }} / {{ pagination.total_pages }}</span>
        <div class="pagination-actions">
          <button type="button" class="btn btn-sm" :disabled="pagination.page <= 1" @click="loadProducts(pagination.page - 1)">Trang trước</button>
          <button type="button" class="btn btn-sm" :disabled="pagination.page >= pagination.total_pages" @click="loadProducts(pagination.page + 1)">Trang sau</button>
        </div>
      </nav>
    </section>
  </div>
</template>

<style scoped>
.shop-results-title { font-size: 14px; font-weight: 600; color: var(--text-main); }
.shop-table { min-width: 680px; }
.shop-caption { padding: 8px 12px; text-align: left; color: var(--text-muted); background: var(--bg-subtle); }
.thumb-box { width: 64px; height: 52px; text-align: center; }
.alert .btn { margin-left: 8px; }
</style>
