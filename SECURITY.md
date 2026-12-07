# Security checklist before using MyVault with real documents

- [ ] Supabase SQL setup completed successfully.
- [ ] `vault-files` bucket is private.
- [ ] RLS is enabled on `public.categories` and `public.documents`.
- [ ] Storage policies restrict every operation to the authenticated user's UUID folder.
- [ ] No `service_role` or secret key exists in frontend files or repository history.
- [ ] Supabase Auth Site URL and Redirect URLs contain the exact HTTPS deployment URL.
- [ ] Public sign-up is disabled after the owner's account is created, if this is a single-user vault.
- [ ] Two-account isolation test passed (account A cannot access account B's records or files, and vice versa).
- [ ] Backup/retention plan is configured and an independent encrypted backup has been tested.
- [ ] Strong unique passwords and MFA are enabled where available.

This project is not formally security-audited. A successful checklist is not a certification or guarantee against every vulnerability.
