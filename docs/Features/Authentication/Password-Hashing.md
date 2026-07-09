# Password Hashing Infrastructure

This document describes the design, configuration, policy, and integration patterns for password hashing in Classivo.

## Cryptographic Strategy & Approach

Classivo uses standard, production-grade cryptography to secure user passwords. We leverage ASP.NET Core's default `PasswordHasher<TUser>` class to perform one-way salted password hashing.

### Under-the-hood Cryptography (V3 Format)
- **Algorithm**: PBKDF2 (Password-Based Key Derivation Function 2)
- **Hash function**: HMAC-SHA256
- **Salt size**: 128 bits (16 bytes), generated cryptographically for each password
- **Key size**: 256 bits (32 bytes)
- **Iterations**: 100,000 iterations (conforms to modern security standards, upgradeable)
- **Structure**: The resulting hash is stored as a base64 encoded string format:
  `[1-byte format marker] [4-byte key derivation iteration count] [4-byte salt size] [salt] [subkey]`

### Security Rationale
1. **No Custom Cryptography**: Prevents implementation vulnerabilities by using Microsoft's highly scrutinized implementation.
2. **Dynamic Salting**: Prevents rainbow table attacks; each user gets a unique salt.
3. **Adaptive Iterations**: The derivation iteration count is stored within the hash metadata, allowing us to upgrade the work factor in the future without breaking existing hashed passwords.

---

## Password Policy

To guarantee sufficient complexity and secure credentials, Classivo enforces the following password requirements.

### Password Complexity Rules
- **Minimum Length**: 8 characters
- **Uppercase**: Must contain at least one uppercase alphabetical character (`A-Z`).
- **Lowercase**: Must contain at least one lowercase alphabetical character (`a-z`).
- **Digit**: Must contain at least one numerical digit (`0-9`).
- **Special Character**: Must contain at least one non-alphanumeric special character (e.g. `!`, `@`, `#`, `$`, `%`, `^`, `&`, `*`, etc.).

### Account Lockout Considerations
- After 5 consecutive failed login attempts, the user account is locked.
- The lockout duration escalates (e.g. starts at 15 minutes).
- Failed attempts and lockout timestamps are stored on the `User` entity (`FailedLoginCount`, `LockoutEndAt`) to secure against brute-force attacks.

---

## Verification Process

Verification compares the incoming plaintext password against the stored password hash.
`PasswordHasher<TUser>.VerifyHashedPassword` returns three outcomes:
1. `Failed`: Password does not match.
2. `Success`: Password matches.
3. `SuccessRehashNeeded`: Password matches but the work factor (iteration count) or algorithm has changed since the hash was generated. The application should re-hash the plaintext password using the updated parameters and save the new hash to the database on successful authentication.

---

## Future Integrations

- **Login Flow**: Upon a login request, the user is retrieved from the database, and the plain-text password is verified against the stored `PasswordHash` using `IPasswordHasher`.
- **Password Reset**: When a reset token is validated, the new password is run through `HashPassword` and the resulting string is saved as `PasswordHash`.
- **Multi-Factor Authentication (MFA)**: MFA checks occur after password verification has succeeded. Only if password verification passes does the system prompt for the secondary MFA token.
