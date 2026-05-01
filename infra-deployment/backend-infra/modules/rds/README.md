# rds module

This module provisions a single RDS instance (Postgres) intended for example/demo purposes. For production use prefer RDS cluster (Multi-AZ) and improved backup/monitoring settings.

Inputs (example)
- `subnet_ids` — list(string)
- `db_username` — string
- `db_password` — string (sensitive)

Outputs
- `endpoint` — DB endpoint
