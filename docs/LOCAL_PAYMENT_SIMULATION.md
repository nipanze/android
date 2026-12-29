# Local category payment simulation

Category activation simulation is disabled by default in the database. After
starting the local Supabase stack, enable it only in that local database:

```sql
ALTER DATABASE postgres SET app.payment_simulation_enabled = 'true';
```

Restart the local database after changing the setting. The migration does not
enable simulation on deployed databases. The Flutter interface also exposes
the simulator only in debug builds.
