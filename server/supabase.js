import { createClient } from '@supabase/supabase-js';

const url = process.env.SUPABASE_URL;
const publishableKey = process.env.SUPABASE_PUBLISHABLE_KEY || process.env.SUPABASE_ANON_KEY;

export const supabaseAdminless = url && publishableKey
  ? createClient(url, publishableKey, { auth: { persistSession: false, autoRefreshToken: false } })
  : null;

export function databaseConfigured() {
  return Boolean(supabaseAdminless);
}

export async function readPublicSettlements() {
  if (!supabaseAdminless) return null;
  const { data, error } = await supabaseAdminless.from('settlements').select('*').order('risk', { ascending: false }).limit(1000);
  if (error) throw error;
  return data?.length ? data : null;
}

export async function databaseClientForRequest(req) {
  if (!supabaseAdminless) return { error: 'Supabase is not configured on the API server.' };
  const header = req.get('authorization') || '';
  const token = header.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!token) return { error: 'Sign in is required to save records.' };
  const { data, error } = await supabaseAdminless.auth.getUser(token);
  if (error || !data.user) return { error: 'Your sign-in session is invalid or expired.' };
  return {
    user: data.user,
    client: createClient(url, publishableKey, {
      auth: { persistSession: false, autoRefreshToken: false },
      global: { headers: { Authorization: `Bearer ${token}` } }
    })
  };
}
