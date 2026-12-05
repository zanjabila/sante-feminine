-- Restrict privileged helpers to the roles that actually need them.
-- Patient signup continues to use resolve_medecin_code as anon.

revoke all on function public.current_role() from public, anon;
grant execute on function public.current_role() to authenticated;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

revoke all on function public.delete_my_patient_account() from public, anon;
grant execute on function public.delete_my_patient_account() to authenticated;

revoke all on function public.my_medecin_profile() from public, anon;
grant execute on function public.my_medecin_profile() to authenticated;

-- Trigger-only guard; callers must not invoke this privileged function as RPC.
revoke all on function public.protect_medecin_billing_fields() from public, anon, authenticated;

-- Legacy duplicate lookup: no frontend reference remains.
revoke all on function public.verifier_code_medecin(text) from public, anon;
