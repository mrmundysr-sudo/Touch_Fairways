# Standalone repository import

Touch Fairways was split out of the pocket_fairways project in
mrmundysr-sudo/Touch_Golf. Only Fairways and its history are imported.

| Release | Original source commit | Equivalent standalone commit |
| --- | --- | --- |
| 0.1.29 (Android build 30) | 6b23893c2041b651f42649b654e5ba860e814d34 | 819288e1abc8f4d92fc6f97d31a2cd218c9b31d0 |
| 0.1.28 (Android build 29) | bba8a69e61c5e42d74f0cbc6e6243082caf9bd28 | 32480a2a7269bc690c58d299fea191eed911e516 |

The published APKs were copied byte-for-byte, keeping the same package and
signer. Open the repository root in Godot. The iOS export configuration and
build helper are included in source; the imported releases have no signed
iOS build. Signing keys, local profile files, and tool caches are not part
of this import.
