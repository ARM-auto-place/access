package postgres

import (
	_ "embed"
)

//go:embed sql/select_role.sql
var sqlSelectRole string

//go:embed sql/select_roles.sql
var sqlSelectRoles string

const sqlLockUserRole = `SELECT pg_advisory_xact_lock(hashtextextended('users.user_role:' || $1::uuid::text, 0));`

//go:embed sql/upsert_role.sql
var sqlUpsertRole string
