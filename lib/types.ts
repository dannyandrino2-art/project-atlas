export type Role = 'customer' | 'washer' | 'admin';
export type BookingStatus = 'pending_match' | 'offered' | 'accepted' | 'en_route' | 'awaiting_otp' | 'in_progress' | 'completed' | 'cancelled' | 'refunded';
export interface Washer { id: string; name: string; avatar: string; distance: number; rating: number; completedJobs: number; eta: string; price: number; }
export interface Booking { id: string; service: string; washer: string; scheduledFor: string; amount: number; status: BookingStatus; }
