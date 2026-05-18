const TOKEN_KEY = "token";

export function useSession() {
  const setToken = (token: string) => {
    sessionStorage.setItem(TOKEN_KEY, token);
  };

  const clearToken = () => {
    sessionStorage.removeItem(TOKEN_KEY);
  };

  const getToken = (): string | null => {
    return sessionStorage.getItem(TOKEN_KEY);
  };

  return { setToken, clearToken, getToken };
}
