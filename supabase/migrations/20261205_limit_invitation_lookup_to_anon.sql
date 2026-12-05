-- Invitation-code lookup is used before patient authentication only.
revoke execute on function public.resolve_medecin_code(text) from authenticated;
