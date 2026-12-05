-- Fix the doctor signup trigger: medecins.code is NOT NULL and has no default.
-- Keep code and invitation code aligned; do not expose this trigger as an RPC.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $function$
declare
  requested_role text := new.raw_user_meta_data ->> 'role';
  doctor_id uuid;
  generated_code text;
begin
  if requested_role = 'patiente' then
    select m.id into doctor_id
    from public.medecins m
    where upper(m.code_acces) = upper(trim(new.raw_user_meta_data ->> 'invitation_code'))
    limit 1;

    if doctor_id is null then
      raise exception 'Invalid invitation code';
    end if;

    insert into public.patientes (id, email, prenom, nom, medecin_id)
    values (
      new.id,
      new.email,
      new.raw_user_meta_data ->> 'prenom',
      new.raw_user_meta_data ->> 'nom',
      doctor_id
    );
  elsif requested_role = 'medecin' then
    generated_code := 'DOC-' || upper(substr(md5(new.id::text), 1, 5));

    insert into public.medecins (
      id, code, email, prenom, nom, specialite, inami, code_acces,
      trial_ends_at, subscription_status
    )
    values (
      new.id,
      generated_code,
      new.email,
      new.raw_user_meta_data ->> 'prenom',
      new.raw_user_meta_data ->> 'nom',
      new.raw_user_meta_data ->> 'specialite',
      nullif(new.raw_user_meta_data ->> 'inami', ''),
      generated_code,
      now() + interval '14 days',
      'trial'
    );
  end if;

  return new;
end;
$function$;

revoke all on function public.handle_new_user() from public, anon, authenticated;
grant execute on function public.handle_new_user() to service_role;