WITH updated_role AS (
    UPDATE users.user_role
    SET role = $2
    WHERE user_id = $1
    RETURNING user_id
)
INSERT INTO users.user_role (user_id, role)
SELECT $1, $2
WHERE NOT EXISTS (SELECT 1 FROM updated_role);
