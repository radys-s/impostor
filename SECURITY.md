# Security policy

impostor is a party game; the only server part is a Cloudflare Worker that
generates word lists with Workers AI. It accepts requests only from the app's
origins, caps body size, strips control characters from topics before they
reach the prompt, validates model output, and rate-limits per install, per
network client and globally per day. Ways to bypass those limits, inject
instructions into the prompt that change other players' games, or make the
worker return unvalidated model output count as vulnerabilities.

## Reporting a vulnerability

Please report privately through this repository's **Security → Report a
vulnerability** tab (GitHub private vulnerability reporting), not a public issue.
I aim to acknowledge within a few days and to fix or explain within 90 days.
