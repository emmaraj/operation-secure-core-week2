## Why is DATABASE_URL kept in .env instead of hardcoded in application code?
The DATABASE_URL and other senstive configurations are saved in the .env file because of security. If I publish a repo to likes of Github, it means thoe sensitive information will be viewed by all. But a .env is used, it can be left on the local computer (via .gitignore) while the rest of the code is pushed to cloud. Also, it makes it easy to changes to configuration without affecting code.

## What happens if someone pushes .env to a public GitHub repo?
This has happend to me where i published a repo that had senstive information, a got an email from Github notifying me of such. Secondly, the danger is that the information that was pushed to github will be recorded in the history so even if it is later removed in subsequent commits, it has already been compromised. 

## What would you do in the first 30 minutes if you discovered a leaked secret?

### 0–5 Minutes — Contain

- Stop further exposure if possible.
- Revoke or disable the leaked credential immediately.
- If it's a database credential, change the database password.
- If it's an API key, revoke the key.

### 5–10 Minutes — Assess

- Determine exactly what was leaked.
- Identify which system/service the credential can access.
- Check whether the secret was actually exposed publicly and for how long.

### 10–20 Minutes — Investigate

- Review authentication, database, cloud, or API logs for suspicious activity.
- Look for unusual connections, failed login attempts, data access, or configuration changes.
- Check Git history to determine where the secret appeared.

### 20–30 Minutes — Remediate

- Generate a new credential.
- Update the application/environment with the new secret.
- Remove the secret from the repository and Git history where appropriate.
- Add `.env` and other secret files to `.gitignore`.
- Notify the appropriate security/team lead if this is a real production incident.
- Document what happened and what actions were taken.