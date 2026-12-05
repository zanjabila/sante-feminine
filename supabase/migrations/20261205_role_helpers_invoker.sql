-- These helpers only read the caller's signed JWT and do not need elevated privileges.
alter function public.current_role() security invoker;
alter function public.is_admin() security invoker;
