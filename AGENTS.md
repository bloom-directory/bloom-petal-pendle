# pendle operating contract

Pendle V2 on every chain in `Chain::ALL`: the 13 chains where Pendle has
deployed its router and a market factory. SDK and tooling are pinned to Petal
release `v0.2.0`, commit `f06f82cb1bd64e9e7764b2c76dc6fb6499ca30ae`.
Move every copy of the pin together: the rev in `route/Cargo.toml` (then
`cargo update --manifest-path route/Cargo.toml -p bloom-petal-sdk`), the commit
in `.github/workflows/release.yml`, `SDK_REV` in `route/src/lib.rs`, the
report in `scripts/triad-acceptance.py`, the development skill below, and the
README. CI fails if the lock, `release.yml`, `SDK_REV` or the acceptance report
disagree. `scripts/petal.sh` runs the petal CLI of the commit `route/Cargo.lock`
records, so the build scripts and CI name no CLI of their own.

All account routes use adjacent `[wallet]/[index]` captures and
`petal::wallet_account(ctx)`. There is no account-zero fallback or body-supplied
sender/receiver. Keep route composition in `route/files/` and reusable ABI,
HTTP, persistence and transaction logic in focused `route/src/` modules.

Every route under `[chain]` resolves it with `route_chain` or `selected`, so an
unsupported chain is refused even by static listings. The exception is the
`[wallet]/$index.rs` listings, which stay `petal::account_listing!()` because
Bloom lists the accounts itself. Every chain read, stage, confirm, inspect,
Pendle URL and store key takes that `Chain`.
`Chain::id()` is the trust anchor: a live `eth_chainId` read only confirms it.
To add a chain:
- add a `Chain` variant with Bloom's chain name and its id, to `Chain::ALL`
  too. Use Bloom's name where Bloom ships the chain; otherwise pick the name
  an operator adds to `config.toml`;
- pin its factories in `evm::factories`: whichever of `marketFactory` and
  `marketFactoryV3` onwards Pendle's `deployments/<chain id>-core.json` has, in
  that order, and check the router address there. A chain with no router or
  market factory (Ink and Katana today) has nothing to trade;
- allow its `/core/v1/<id>/markets/*` and `/core/v3/sdk/<id>/convert` paths in
  `petal.toml`, and name it in the consent summary;
- record a market and quote fixture from the public API, add it to `recorded`
  in `route/tests/operations.rs`, and pin the chain's id and factories in the
  tests;
- add it to the README's Chains table, with its config entry if Bloom does not
  ship it, and add an entry to `CHAINS` in `scripts/triad-acceptance.py`.

Decode actual calldata, enforce exact inputs and minimum outputs, and refuse
unknown selectors, aggregator callbacks, embedded limit orders and native-token
routes. All signing and broadcasting belong to Bloom's transaction outbox.
Never add a local private key or direct Broker/Signer client.

Anyone can create a market through Pendle's factory, so `info.json`, drafts
and every confirm refuse a market that is not on Pendle's curated list
(`api::curated`, or `api::uncurated` where the refusal needs more advice).
That includes sells and redemptions: Pendle's router trusts the amount the
SY reports, so `min_output` does not protect an exit through a compromised
SY. A step Bloom may already have sent stays Bloom's to settle, since a
Petal cannot read receipts to tell whether it landed. Never rely on the
factory check alone, or on the market endpoint's 404 for an uncurated
market, which Pendle does not document.

The quote's five minutes are one clock for the whole operation, set when the
draft is written and never extended by a confirm. Only a transaction approval
asked for through the Petal lets an unsent step outlive them. Never tell an
agent to send a Petal step through Bloom's outbox instead, since that skips
the Petal's rechecks. `plan.md` gives these rules with the operation's own
numbers, and the README's "Steps, owner approvals and the deadline" is their
only other full copy. The README's Transaction lifecycle section and the
confirm refusals repeat parts of them: keep all of these and the
`confirm.json` read bodies agreeing, and link to that section rather than
repeating more of it.

An accepted write, API quote or successful simulation is not execution proof.
Unknown staging/submission outcomes require reconciliation. Never generate a
new outbox entry to work around an ambiguous existing one.

Run `scripts/check.sh`. Integration uses a disposable local fork and software
ceremonies; these do not establish physical-passkey or production acceptance.
Never broadcast on mainnet or use real funds without explicit authorization.

## Development skill

Petals are authored against the `bloom-petal-development` skill. This Petal
carries it at `.agents/skills/bloom-petal-development/SKILL.md`, byte for byte
from the contract crate at the pinned Petal commit: the same file `petal new`
writes into a new scaffold. It is available offline and matches the pinned
tooling. Its directory carries the skill's name, as the Agent Skills format
requires. Load it into your agent before extending this Petal.

When the pin moves, replace it with the new commit's copy, from a Petal
checkout: `git show <rev>:skills/bloom-petal-development/SKILL.md`. It is part
of the Petal package, so editing or refreshing it changes the package hash;
Bloom does not serve it under `/petals/pendle/`.

