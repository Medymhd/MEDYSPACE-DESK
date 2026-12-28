# Licensing

This project uses a **dual-license structure** to balance open-source contribution with commercial sustainability.

## License map

| Path | License | Why |
|---|---|---|
| `apps/medydesk-api/` `packages/ai-runtime/` `tools/` `workers/` | **AGPL-3.0** | Desk server logic. The network clause keeps Desk open for anyone running it as a service. |
| `apps/desk/` `packages/ui/` `packages/brand/` `packages/security/` `packages/observability/` | **Apache-2.0** | PWA client and shared UI/security packages. Permissive to encourage adoption, with an explicit patent grant. |

## Contributor terms

All contributions are subject to the CLA in `CLA.md`. By submitting a PR you grant the project owners the right to include your contribution under any of the above licenses (or a future proprietary license) without restriction.

## Commercial licensing

Organizations who cannot accept AGPL-3.0 (e.g. SaaS providers, enterprise with copyleft restrictions) may purchase a commercial license for the server components. Contact the maintainers.

## Stealth layer

The stealth layer (capture exclusion, keyboard interception, window masquerade, global chords) is **source-available but proprietary**. You may read the code to understand the techniques but you may not redistribute it, use it in your own product, or create derivative works. This is the project's competitive differentiation and the core of the red-team exercise.

## Trademark

The product name (see `packages/brand`) is not covered by any open-source license. Forks must rename.
