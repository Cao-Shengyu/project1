export interface ScenicInfo {
  id: number;
  name: string;
  description: string;
  location: string;
  img: string;
  category: string;
  rating: number;
  visitor_count: number;
}

export interface ScenicApiResponse {
  id: number;
  name: string;
  description: string;
  location: string;
  image_url: string;
  category: string;
  rating: number;
  visitor_count: number;
}

export interface TicketApiResponse {
  ticket_id: number;
  scenic_name: string;
  date: string;
  price: number;
  stock: number;
}

export interface OrderApiResponse {
  id: number;
  user_id: number;
  ticket_id: number;
  ticket_type: string;
  quantity: number;
  total_price: number;
  order_date: string;
  ticket_date: string;
  status: string;
  img_url: string;
  scenic_name: string;
}

export interface TicketInfo {
  ticket_id: number;
  scenic_name: string;
  date: string;
  price: number;
  stock: number;
  id: number;
  scenicId: number;
  type: string;
}

export interface OrderInfo {
  id: number;
  user_id: number;
  ticket_id: number;
  ticket_type: string;
  quantity: number;
  total_price: number;
  order_date: string;
  ticket_date: string;
  status: string;
  img: string;
  scenic_name: string;
  totalAmount: number;
}

export interface UserInfo {
  id: number;
  username: string;
  email: string;
  real_name: string;
  password?: string;
  signature?: string;
  avatar?: string;
}

export interface CreateOrderRequest {
  user_id: number;
  ticket_id: number;
  quantity: number;
  ticket_date: string;
}

export interface RegisterRequest {
  username: string;
  email: string;
  password: string;
  real_name: string;
  signature?: string;
}

export interface LoginResponse {
  message: string;
  error?: string;
  user?: UserInfo;
}

export interface LoginChallengeResponse {
  challenge: string;
  salt?: string;
}

export interface ApiResponse {
  success: boolean;
  message: string;
  data?: object;
}