import http from '@ohos.net.http';
import { ScenicApiResponse, TicketApiResponse, OrderApiResponse, CreateOrderRequest, RegisterRequest, UserInfo, LoginResponse, LoginChallengeResponse, ApiResponse } from '../types/ModelTypes';

interface RequestHeader {
  'Content-Type': string;
}

interface ExtendedRequestOptions extends http.HttpRequestOptions {
  extraData?: string;
}

export class ApiService {
  private static instance: ApiService;
  private baseUrl: string = 'http://10.181.92.111:8000/api'; // 后端API基础URL

  private constructor() {}

  static getInstance(): ApiService {
    if (!ApiService.instance) {
      ApiService.instance = new ApiService();
    }
    return ApiService.instance;
  }

  private async makeRequest<T>(url: string, method: string = 'GET', body?: string): Promise<T | null> {
    return new Promise((resolve, reject) => {
      const httpRequest = http.createHttp();
      const requestHeader: RequestHeader = {
        'Content-Type': 'application/json'
      };
      const requestOptions: ExtendedRequestOptions = {
        method: method === 'POST' ? http.RequestMethod.POST : http.RequestMethod.GET,
        header: requestHeader
      };
      if (body && method === 'POST') {
        requestOptions.extraData = body;
      }
      httpRequest.request(url, requestOptions, (err, data) => {
        if (err) {
          console.error('HTTP请求失败:', err);
          resolve(null);
          return;
        }
        try {
          if (data.result) {
            const result = JSON.parse(data.result as string) as T;
            resolve(result);
          } else {
            resolve(null);
          }
        } catch (parseErr) {
          console.error('解析响应失败:', parseErr);
          resolve(null);
        }
        httpRequest.destroy();
      });
    });
  }

  // 景点相关API
  async getScenicList(): Promise<ScenicApiResponse[]> {
    const result = await this.makeRequest<ScenicApiResponse[]>(`${this.baseUrl}/scenics/`);
    return result || [];
  }

  async getScenicDetail(scenicId: number): Promise<ScenicApiResponse | null> {
    const result = await this.makeRequest<ScenicApiResponse>(`${this.baseUrl}/scenics/${scenicId}/`);
    return result;
  }

  async getScenicsByCategory(category: string): Promise<ScenicApiResponse[]> {
    const result = await this.makeRequest<ScenicApiResponse[]>(`${this.baseUrl}/scenics/select_from_category/`, 'POST', JSON.stringify({ category }));
    return result || [];
  }

  async updateScenicRating(scenicId: number, rate: number): Promise<boolean> {
    const result = await this.makeRequest<ApiResponse>(`${this.baseUrl}/scenics/renew_rating/`, 'POST', JSON.stringify({ scenic_id: scenicId, rate }));
    return result !== null;
  }

  // 票务相关API
  async getTickets(scenicName: string, date: string): Promise<TicketApiResponse[]> {
    const result = await this.makeRequest<TicketApiResponse[]>(`${this.baseUrl}/tickets/`, 'POST', JSON.stringify({ scenic_name: scenicName, date }));
    return result || [];
  }

  // 订单相关API
  async getUserOrders(userId: number): Promise<OrderApiResponse[]> {
    const result = await this.makeRequest<OrderApiResponse[]>(`${this.baseUrl}/orders/list/`, 'POST', JSON.stringify({ user_id: userId }));
    return result || [];
  }

  async createOrder(orderData: CreateOrderRequest): Promise<OrderApiResponse | null> {
    const result = await this.makeRequest<OrderApiResponse>(`${this.baseUrl}/orders/create/`, 'POST', JSON.stringify(orderData));
    return result;
  }

  async payOrder(orderId: number): Promise<ApiResponse | null> {
    const result = await this.makeRequest<ApiResponse>(`${this.baseUrl}/orders/pay/`, 'POST', JSON.stringify({ order_id: orderId }));
    return result;
  }

  async cancelOrder(orderId: number): Promise<ApiResponse | null> {
    const result = await this.makeRequest<ApiResponse>(`${this.baseUrl}/orders/cancel/`, 'POST', JSON.stringify({ order_id: orderId }));
    return result;
  }

  // 用户相关API
  async sendVerificationCode(email: string): Promise<ApiResponse | null> {
    const result = await this.makeRequest<ApiResponse>(`${this.baseUrl}/users/send_verification_code/`, 'POST', JSON.stringify({ email }));
    return result;
  }

  async register(userData: RegisterRequest): Promise<LoginResponse | null> {
    const result = await this.makeRequest<LoginResponse>(`${this.baseUrl}/users/register/`, 'POST', JSON.stringify(userData));
    return result;
  }

  async loginChallenge(username: string): Promise<LoginChallengeResponse | null> {
    const result = await this.makeRequest<LoginChallengeResponse>(`${this.baseUrl}/users/login_challenge/?username=${encodeURIComponent(username)}`);
    return result;
  }

  async login(username: string, password: string, signature: string = 'dummy_signature'): Promise<LoginResponse | null> {
    const result = await this.makeRequest<LoginResponse>(`${this.baseUrl}/users/login/`, 'POST', JSON.stringify({ username, password, signature }));
    return result;
  }
}