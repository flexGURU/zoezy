import type { UserLoginResponse } from "../types/user";
import { apiClient } from "./api";
import { useSession } from "./session";

export function authService() {
  const { setToken } = useSession();
  const loginService = async (
    email: string,
    password: string,
  ): Promise<UserLoginResponse> => {
    try {
      const response = await apiClient.post("/users/login", {
        email,
        password,
      });
      if (response.data) {
        setToken(response.data.token);
      }
      return response.data;
    } catch (error: any) {
      console.error("Login failed:", error);
      throw new Error(error.message || "Login failed");
    }
  };

  return { loginService };
}
