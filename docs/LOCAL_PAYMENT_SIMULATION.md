# Development category payment simulation

The simulator records the category payment in Supabase, then applies the chosen
outcome to that payment and its registration. It never contacts a payment
provider. The database gate is off by default.

For a dedicated Supabase development project, enable the gate in that
project's SQL Editor:

```sql
ALTER DATABASE postgres SET app.payment_simulation_enabled = 'true';
```

Close and reopen app connections after applying the setting. Disable it with:

```sql
ALTER DATABASE postgres RESET app.payment_simulation_enabled;
```

Do not enable this setting on a production or shared project. A simulated
successful outcome marks the transaction successful and can activate a
provider category. The migration leaves the setting disabled on every newly
migrated database. The local seed file enables it only for local Supabase.
The Flutter interface also exposes the simulator only in debug builds.
