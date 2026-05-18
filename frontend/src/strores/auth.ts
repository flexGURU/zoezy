import { defineStore } from "pinia";
import { ref } from "vue";
import { authService } from "../services/authService";
import type { User } from "../types/user";

const { loginService } = authService();

export const authStore = defineStore("auth", () => {
  const user = ref<User | null>(null);
  const isLoggedin = ref(false);
  const loading = ref(false);
  const error = ref(null);

  const login = async (email: string, password: string) => {
    const response = await loginService(email, password);
    user.value = response.user;
    isLoggedin.value = true;
  };

  return { user, isLoggedin, loading, error, login };
});
