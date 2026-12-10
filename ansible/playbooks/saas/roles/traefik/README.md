# Role: `traefik`

## How to use this Ansible role?

1. In your `host_vars` directory, create a subdirectory with the name of your instance.
2. Inside this subdirectory, create a YAML file (e.g., `www.domain.com.yml`) and define the following variables:

```yaml
---
www.domain.com:
  software: traefik        # (string) Name of the role/software being deployed.
  email: demo@domain.com   # (string) Admin email to validate letsencrypt certificate
  size: small              # (string) Container size (small, medium, large, xl, xxl)
```

### Encoded characters in request paths

Traefik rejects encoded characters in the request path by default in this role
(hardened). The `traefik_encoded_characters` dict (role defaults) holds the seven
options `allowEncodedSlash`, `allowEncodedBackSlash`, `allowEncodedNullCharacter`,
`allowEncodedSemicolon`, `allowEncodedPercent`, `allowEncodedQuestionMark` and
`allowEncodedHash`, all `false`. They are rendered under
`[entryPoints.<name>.http.encodedCharacters]` for `http`, `https` and `metrics`.

To relax one option for a given host, set only that key in the host vars
(`traefik_encoded_characters_overrides`, merged over the defaults):

```yaml
traefik_encoded_characters_overrides:
  allowEncodedSlash: true
```

`traefik_encoded_characters_overrides` is a **top-level** host variable (in the
`host_vars` of the instance that runs Traefik). It is not a key of the `software`
dict shown in the usage example above: an override placed under `software` is
silently ignored.

These settings are global to the Traefik instance, so they apply to every service
behind it. Backends that typically need them relaxed:

- Matrix/synapse: `allowEncodedHash`, `allowEncodedSlash`.
- Nextcloud and MinIO: file or object names containing `#`, `?`, `%` or `;`
  (`allowEncodedHash`, `allowEncodedQuestionMark`, `allowEncodedPercent`,
  `allowEncodedSemicolon`).

`aliasHeadersStrategy` is set to `delete` on the three entry points.
