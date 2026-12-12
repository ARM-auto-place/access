SELECT role
FROM users.user_role
WHERE user_id = $1;
