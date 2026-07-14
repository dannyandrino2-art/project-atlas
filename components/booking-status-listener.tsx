'use client';
import { useEffect } from 'react'; import { createClient } from '@/lib/supabase/client';
/** Subscribes to the current booking. Render from a protected booking detail page. */
export function BookingStatusListener({bookingId,onChange}:{bookingId:string;onChange:(status:string)=>void}){useEffect(()=>{if(!process.env.NEXT_PUBLIC_SUPABASE_URL)return;const channel=createClient().channel(`booking:${bookingId}`).on('postgres_changes',{event:'UPDATE',schema:'public',table:'bookings',filter:`id=eq.${bookingId}`},payload=>onChange(payload.new.status as string)).subscribe();return()=>{channel.unsubscribe()}},[bookingId,onChange]);return null}
