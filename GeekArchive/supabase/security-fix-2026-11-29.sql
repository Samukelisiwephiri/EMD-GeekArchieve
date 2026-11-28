-- Security fix (2026-11-29): signed-out visitors could run the admin functions.
-- get_current_profile_role() returned NULL for them, and "NULL <> 'admin'" is not true,
-- so the "Only admins can ..." checks were skipped. Run once in the Supabase SQL editor
-- (or with psql). Safe to run again. The same changes are in schema.sql.

create or replace function public.get_current_profile_role()
returns text
language sql
stable
security definer
set search_path = public, auth, pg_temp
as $$
  select coalesce((select role from public.profiles where id = auth.uid()), 'none');
$$;

create or replace function public.save_account_details(
  p_full_name text,
  p_phone text,
  p_account_type text,
  p_institution text default null,
  p_organization_name text default null,
  p_registration_number text default null
)
returns void
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  my_role text := public.get_current_profile_role();
  is_org boolean := p_account_type in ('smme', 'ngo');
begin
  if auth.uid() is null or my_role = 'none' then
    raise exception 'Please sign in first';
  end if;
  if (my_role = 'organization' and not is_org) or (my_role = 'youth' and is_org) then
    raise exception 'That account type does not match your account';
  end if;

  insert into public.account_details (
    user_id, full_name, phone, account_type, institution, organization_name, registration_number
  )
  values (
    auth.uid(),
    trim(p_full_name),
    p_phone,
    p_account_type,
    nullif(trim(coalesce(p_institution, '')), ''),
    case when is_org then nullif(trim(coalesce(p_organization_name, '')), '') end,
    case when is_org then nullif(upper(trim(coalesce(p_registration_number, ''))), '') end
  )
  on conflict (user_id) do update
    set full_name = excluded.full_name,
        phone = excluded.phone,
        account_type = excluded.account_type,
        institution = excluded.institution,
        organization_name = excluded.organization_name,
        registration_number = excluded.registration_number,
        updated_at = now();

  update public.profiles
     set display_name = case when is_org then trim(p_organization_name) else trim(p_full_name) end
   where id = auth.uid();
end;
$$;


grant execute on function public.save_account_details(text, text, text, text, text, text) to authenticated;

-- ---------------------------------------------------------------------------------
-- Security: only signed-in users may call the app's functions. Supabase grants EXECUTE
-- to anon (signed-out visitors) by default; take that away from every app function.
-- Trigger functions are never called directly, so nobody needs EXECUTE on them.
-- ---------------------------------------------------------------------------------
do $$
declare
  f text;
begin
  foreach f in array array[
    'get_current_profile_role()', 'is_verified(uuid)', 'is_pod_member(uuid, uuid)',
    'has_assigned_prototype(uuid, uuid)', 'is_matched_talent(uuid, uuid)',
    'request_youth_pod(text, text, uuid, text, text)', 'sign_off_youth_pod(uuid)',
    'respond_to_pod_invite(uuid, boolean)', 'review_verification(uuid, text, text)',
    'admin_list_verifications()', 'record_popia_consent(text)', 'delete_my_account()',
    'save_account_details(text, text, text, text, text, text)', 'admin_list_team()',
    'admin_invite(text)', 'admin_cancel_invite(text)', 'admin_remove(uuid)',
    'admin_list_accounts()', 'admin_confirm_email(uuid)', 'admin_verify_account(uuid)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
  foreach f in array array[
    'handle_new_auth_user()', 'stamp_prototype_owner()', 'stamp_contact_request()',
    'stamp_verification()', 'apply_admin_invite()'
  ] loop
    execute format('revoke execute on function public.%s from public, anon, authenticated', f);
  end loop;
end;
$$;
