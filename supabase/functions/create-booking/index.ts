// Execute with service-side validation: calculate price server-side, create offer #1,
// and use a transaction/RPC to prevent double assignment.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
Deno.serve(async (req) => {
  const body = await req.json();
  const { data, error } = await supabase.rpc('create_and_offer_booking', body);
  return Response.json(error ? { error: error.message } : data, { status: error ? 400 : 200 });
});
