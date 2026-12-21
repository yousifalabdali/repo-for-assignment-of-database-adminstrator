CREATE ROLE squh_doctor_role;

GRANT CREATE SESSION TO squh_doctor_role;
GRANT CREATE TABLE TO squh_doctor_role;
GRANT CREATE VIEW TO squh_doctor_role;
GRANT CREATE SEQUENCE TO squh_doctor_role;

CREATE USER dr_ahmed IDENTIFIED BY SquhDoc#2026
  DEFAULT TABLESPACE users
  TEMPORARY TABLESPACE temp
  QUOTA 10M ON users;

GRANT squh_doctor_role TO dr_ahmed;

ALTER SYSTEM SET RESOURCE_LIMIT = TRUE SCOPE=BOTH;

CREATE PROFILE squh_staff_profile LIMIT
  SESSIONS_PER_USER     2
  IDLE_TIME             15
  FAILED_LOGIN_ATTEMPTS 3
  PASSWORD_LIFE_TIME    90
  PASSWORD_LOCK_TIME    1;

ALTER USER dr_ahmed PROFILE squh_staff_profile;

SELECT username, account_status, profile
FROM dba_users
WHERE username = 'DR_AHMED';

-- 1) Lock and unlock the account
ALTER USER dr_ahmed ACCOUNT LOCK;
ALTER USER dr_ahmed ACCOUNT UNLOCK;

-- 2) Force a password change on next login
ALTER USER dr_ahmed PASSWORD EXPIRE;

-- 3) Optional: Revoke table-creation privilege (least privilege)
REVOKE CREATE TABLE FROM squh_doctor_role;
