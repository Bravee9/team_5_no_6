<template>
  <section class="card form-narrow" aria-labelledby="loginTitle">
    <h2 id="loginTitle" class="card-title">ĐĂNG NHẬP HỆ THỐNG</h2>

    <div v-if="serverError" class="alert alert-danger" role="alert" aria-live="polite">
      {{ serverError }}
    </div>

    <form @submit.prevent="handleSubmit" novalidate>
      <div class="form-group">
        <label class="form-label" for="loginIdInput">
          Người dùng (Email hoặc Login ID)<span class="required-mark" aria-hidden="true">*</span>
        </label>
        <input
          ref="loginInputRef"
          id="loginIdInput"
          name="login_id"
          type="text"
          class="form-control"
          :class="{ 'is-invalid': fieldErrors.login_id }"
          :aria-invalid="fieldErrors.login_id ? 'true' : 'false'"
          :aria-describedby="fieldErrors.login_id ? 'login-id-err' : undefined"
          v-model="loginId"
          autocomplete="username"
          placeholder="Nhập email (user) hoặc login_id (admin)"
          @input="fieldErrors.login_id = ''"
        />
        <div v-if="fieldErrors.login_id" id="login-id-err" class="field-error">
          {{ fieldErrors.login_id }}
        </div>
      </div>

      <div class="form-group">
        <label class="form-label" for="passwordInput">
          Mật khẩu<span class="required-mark" aria-hidden="true">*</span>
        </label>
        <input
          ref="passwordInputRef"
          id="passwordInput"
          name="password"
          type="password"
          class="form-control"
          :class="{ 'is-invalid': fieldErrors.password }"
          :aria-invalid="fieldErrors.password ? 'true' : 'false'"
          :aria-describedby="fieldErrors.password ? 'password-err' : undefined"
          v-model="password"
          autocomplete="current-password"
          placeholder="Nhập mật khẩu (tối thiểu 6 ký tự)"
          @input="fieldErrors.password = ''"
        />
        <div v-if="fieldErrors.password" id="password-err" class="field-error">
          {{ fieldErrors.password }}
        </div>
      </div>

      <div class="btn-row">
        <button type="submit" class="btn btn-primary" :disabled="submitting">
          {{ submitting ? 'Đang đăng nhập...' : 'Đăng nhập' }}
        </button>
      </div>
    </form>

    <div class="demo-box">
      <strong>Tài khoản mẫu kiểm thử Checkpoint T2:</strong>
      <ul>
        <li>Admin: <code>admin001</code> / <code>admin123</code></li>
        <li>User (hoạt động): <code>user01@example.com</code> / <code>admin123</code></li>
        <li>User (bị khóa): <code>locked@example.com</code> / <code>admin123</code></li>
        <li>User (chưa kích hoạt): <code>newuser@example.com</code> / <code>admin123</code></li>
      </ul>
    </div>
  </section>
</template>

<script setup>
import { nextTick, reactive, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { loginAccount } from '../../stores/auth';

const router = useRouter();
const route = useRoute();

const loginId = ref('');
const password = ref('');
const submitting = ref(false);
const serverError = ref('');
const fieldErrors = reactive({
  login_id: '',
  password: '',
});

const loginInputRef = ref(null);
const passwordInputRef = ref(null);

function validateClient() {
  fieldErrors.login_id = '';
  fieldErrors.password = '';

  const trimmedLogin = loginId.value.trim();
  if (!trimmedLogin) {
    fieldErrors.login_id = 'Hãy nhập login id';
  } else if (trimmedLogin.length < 4) {
    fieldErrors.login_id = 'Hãy nhập login id tối thiểu 4 ký tự';
  }

  if (!password.value) {
    fieldErrors.password = 'Hãy nhập password';
  } else if (password.value.length < 6) {
    fieldErrors.password = 'Hãy nhập mật khẩu tối thiểu 6 ký tự';
  }

  if (fieldErrors.login_id) {
    nextTick(() => loginInputRef.value?.focus());
    return false;
  }
  if (fieldErrors.password) {
    nextTick(() => passwordInputRef.value?.focus());
    return false;
  }
  return true;
}

async function handleSubmit() {
  serverError.value = '';
  if (!validateClient()) {
    return;
  }

  submitting.value = true;
  try {
    const result = await loginAccount(loginId.value.trim(), password.value);
    const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : '';

    if (result.role === 'admin') {
      const target = redirect.startsWith('/admin') ? redirect : '/admin';
      router.push(target);
    } else {
      const target = redirect.startsWith('/user') || redirect.startsWith('/shop') ? redirect : '/user';
      router.push(target);
    }
  } catch (err) {
    // Keep login_id value, clear password per No1 specification
    password.value = '';
    if (err.errors && Object.keys(err.errors).length > 0) {
      fieldErrors.login_id = err.errors.login_id || '';
      fieldErrors.password = err.errors.password || '';
    }
    serverError.value = err.message || 'Đăng nhập thất bại.';
  } finally {
    submitting.value = false;
  }
}
</script>
