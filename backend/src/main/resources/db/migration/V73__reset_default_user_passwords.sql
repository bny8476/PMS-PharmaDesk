-- Reset default user passwords to 'password'
-- BCrypt hash for 'password' (cost factor 10)
UPDATE users SET password_hash = '$2a$10$ET3y.v8L3Gu2FhJPNk0pn.s4UI8LpNKDjEPlm6PvvZah1IZHZ8qee'
WHERE username IN ('admin', 'admin_user', 'pharma_user', 'billing_user');
