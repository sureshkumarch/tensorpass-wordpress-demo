# Troubleshooting notes

| Observed symptom | Resolution / interpretation |
|---|---|
| Bash treated a Windows path as a command | Use Windows Explorer/CMD to open an archive or use Bash-compatible paths and commands. |
| zip unavailable; pacman also unavailable | Use PowerShell Compress-Archive after validating that the six SDK assets have been copied. See installation guide. |
| HTTPS showed the default XAMPP dashboard | Configure a dedicated SSL vhost for the WordPress document root and trusted local certificate. |
| OAuth popup immediately closed on HTTP | The browser reported isSecureContext false and crypto.subtle undefined. Trusted HTTPS on tensorpass.local changed these to true and object; OAuth then succeeded. |
| sign-in.html/ gave 404 | The trailing slash was incorrect for the static file. Direct sign-in.html displayed blank; this alone is not evidence of failure because it serves as a callback. |
| OpenRouter usage-limit error | The OAuth key showed $0/$0 budget. Changing the limit to $0.10 resolved the observed error. This is a spending cap, not a deposit or a free-only restriction. |
| Browser session showed sign-in again | OpenRouter authorization in Chrome was separate from Edge. Use the already authorized session or authorize separately. |
| curl Schannel CRYPT_E_NO_REVOCATION_CHECK | In local development use curl --ssl-revoke-best-effort to tolerate missing revocation information; it retains other certificate checks. Do not use --insecure or disable system-wide checks. |
| PowerShell returned 400 and rejected -H | CMD's caret continuation was pasted into PowerShell. Run single-line CMD commands in CMD, or use the supplied PowerShell script. |
| Missing TensorPass site-key warning | The demo used OpenRouter authentication rather than a TensorPass site key. TensorPass-specific free visitor access and discovery were not tested. |

These notes document local integration obstacles, not confirmed upstream defects. No upstream source change or pull request was required for the observed resolutions.
