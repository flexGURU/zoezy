<template>
  <div class="flex items-center justify-center min-h-screen bg-gray-100 px-4">
    <div class="bg-white rounded-xl shadow-md w-full max-w-md p-8">
      <div class="text-center mb-8">
        <h1 class="text-3xl font-semibold text-gray-900 mb-1">Zoezy</h1>
        <span class="text-gray-500 text-sm">Sign in to continue</span>
      </div>

      <form @submit.prevent="handleLogin" class="flex flex-col gap-5">
        <div class="flex flex-col gap-1">
          <label for="email" class="text-sm font-medium text-gray-800"
            >Email</label
          >
          <InputText
            id="email"
            v-model="form.email"
            type="email"
            placeholder="Email address"
            class="w-full"
            :invalid="!!errors.email"
          />
          <small v-if="errors.email" class="text-red-500 text-xs">{{
            errors.email
          }}</small>
        </div>

        <div class="flex flex-col gap-1">
          <label for="password" class="text-sm font-medium text-gray-800"
            >Password</label
          >
          <Password
            id="password"
            v-model="form.password"
            placeholder="Password"
            :feedback="false"
            toggleMask
            fluid
            :invalid="!!errors.password"
          />
          <small v-if="errors.password" class="text-red-500 text-xs">{{
            errors.password
          }}</small>
        </div>

        <div class="flex items-center justify-between">
          <router-link
            to="/forgot-password"
            class="text-sm font-medium text-blue-500 no-underline hover:underline"
          >
            Forgot password?
          </router-link>
        </div>

        <Button
          type="submit"
          label="Sign In"
          icon="pi pi-sign-in"
          class="w-full"
          :loading="loading"
        />

        <div class="text-center text-sm text-gray-500">
          Don't have an account?
          <router-link
            to="/register"
            class="font-medium text-blue-500 no-underline hover:underline ml-1"
          >
            Create one
          </router-link>
        </div>
      </form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { Button, InputText, Checkbox, Password } from "primevue";
import { ref, reactive } from "vue";
import { useRouter } from "vue-router";
import { authStore } from "../strores/auth";

const router = useRouter();
const { login } = authStore();
const loading = ref(false);

const form = reactive({
  email: "",
  password: "",
  rememberMe: false,
});

const errors = reactive({
  email: "",
  password: "",
});

const validate = () => {
  let isValid = true;
  errors.email = "";
  errors.password = "";

  if (!form.email) {
    errors.email = "Email is required.";
    isValid = false;
  } else if (!/\S+@\S+\.\S+/.test(form.email)) {
    errors.email = "Enter a valid email address.";
    isValid = false;
  }

  if (!form.password) {
    errors.password = "Password is required.";
    isValid = false;
  } else if (form.password.length < 6) {
    errors.password = "Password must be at least 6 characters.";
    isValid = false;
  }

  return isValid;
};

const handleLogin = () => {
  if (!validate()) return;
  loading.value = true;
  login(form.email, form.password)
    .then(() => {
      router.push("/dashboard");
    })
    .catch((err) => {
      console.error("Login failed:", err);
    })
    .finally(() => {
      loading.value = false;
    });
};
</script>
