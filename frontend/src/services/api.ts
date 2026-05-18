import axios from "axios";

export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL,
  headers: {
    "Content-Type": "application/json",
  },
});

apiClient.interceptors.request.use(
  (config) => {
    const token = sessionStorage.getItem("token");
    if (token) {
      config.headers["Authorization"] = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  },
);

export default {
  get(url: string, params?: Record<string, any>) {
    return apiClient.get(url, { params });
  },
  post<T>(url: string, data: T) {
    return apiClient.post(url, data);
  },
  put<T>(url: string, data: T) {
    return apiClient.put(url, data);
  },
  delete(url: string) {
    return apiClient.delete(url);
  },
};
