export interface UserLoginResponse {
  token: string;
  user: User;
}
export interface User {
  email: string;
  first_name: string;
  last_name: string;
  full_name: string;
  role_type: string;
  phone: string;
  status: string;
  avatar_url: string;
  created_at: string;
  updated_at: string;
}
