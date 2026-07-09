# ADR-AUTH-001: Password Hashing Strategy

## Status
Accepted

## Context
We need to select a hashing strategy to store user credentials securely. Multi-tenant security requires strong isolation and brute-force resistance.

## Alternatives Considered

1. **Custom BCrypt/Argon2 Implementation via NuGet Libraries**
   - *Pros*: Argon2id is the current state-of-the-art key derivation function.
   - *Cons*: Introduces external dependencies that require manual tuning of memory/parallelism parameters. Harder to maintain standard alignment across teams.

2. **Microsoft ASP.NET Core PasswordHasher<TUser>**
   - *Pros*: Pre-packaged, standard industry standard (PBKDF2 with HMAC-SHA256), regularly updated by the .NET Security team, automatic backwards compatibility, handles rotation/rehashing out of the box.
   - *Cons*: PBKDF2 is slightly less memory-hard than Argon2, but still meets security requirements when iteration counts are high.

## Decision
We decided to use option 2: ASP.NET Core's default `PasswordHasher<TUser>`.

## Reasoning
- **Reliability**: Leverages Microsoft's native implementation, reducing the chance of local cryptographic implementation bugs.
- **Upgrades**: Built-in support for format detection means when Microsoft updates the standard default iterations or algorithm (e.g. from PBKDF2 to Argon2 in future .NET versions), the system can detect and rehash old hashes on successful logins automatically.
- **Lightweight**: By referencing `Microsoft.Extensions.Identity.Core`, we pull in just the hashing cryptography without adding database schemas or controllers.

## Security Implications
- Passwords are never stored in plaintext.
- The iteration count is high (100,000+ iterations), which provides solid protection against brute-force attacks on leaked databases.
- The use of dynamic salting makes rainbow table attacks infeasible.
