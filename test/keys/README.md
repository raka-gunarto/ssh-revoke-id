# Test keys

Constant test data for the `ssh-revoke-id` tests.

**`old` is a private key that anyone can read. Never authorize any of these keys on a real host.**

`bin/reset_vm` installs all of the public keys into the test user's `authorized_keys` on the VM.

| File | Installed as | Used for |
|---|---|---|
| `old.pub` | plain key | The key that most tests revoke |
| `old` | not installed | Private half of `old.pub`, for testing a private key as input |
| `other.pub` | with the `restrict` option | Revoked by the test for key files with options |
| `deploy.pub` | with the `restrict` option | Must never be removed. Shows whether revoking `other` also removes other keys with the same option. |

`other` and `deploy` have no private keys here because the tests never need them.

The tests identify keys on the VM by their comments (`old`, `other`, `deploy`), so keep the comments if you replace a key.

The keys used to log in to the VM are not here. `bin/setup_vm` generates those into `vm/`, which Git ignores.
