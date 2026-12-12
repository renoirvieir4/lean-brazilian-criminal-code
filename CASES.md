# Criminal cases in Lean

Run these commands from this repository with the pinned Lean toolchain.

```sh
lake build
lake env lean examples/Cases.lean
lake exe cases
lake exe cases '{"balance":{"imposedDays":360,"servedDays":340}}'
lake test
```

[Cases.lean](examples/Cases.lean) is editable Lean with `#eval` examples and theorem signatures.
The executable prints one JSON object per example. Copy an `input` object as the only argument,
or use `lake exe cases -` to read a single object from standard input. Include the fields shown
in the example. Supply `null` for an unknown optional fact. A judgment is `"affirmed"`,
`"denied"` or `"pending"`. Invalid requests exit with a nonzero status.

## What runs

| Query | Inputs and scope | Checked property |
|---|---|---|
| [agreement](BrPenal/Cases/Agreement.lean) | CPP 28-A, caput and §§ 1–2. Supply the minimum after case-specific adjustments. | `propose_iff` characterizes permission to propose. `history_iff` isolates the exception for insignificant prior offenses. `recent_benefit_blocks` covers any other inputs. |
| [substitution](BrPenal/Cases/Substitution.lean) | CP 44 I–III and §§ 2–3. Supply the actual imposed term and the relevant assessments. | `offense_iff`, `history_iff` and `fine_alone_iff` describe the available forms under this article in isolation. |
| [balance](BrPenal/Cases/Substitution.lean) | CP 44 § 4. Assume an established unjustified breach and conversion. | `credit_floor_iff` characterizes the 30-day floor. `credit_monotone` proves that serving more time never increases the balance. |
| [prescription](BrPenal/Cases/Prescription.lean) | CP 109, 114 and 115. Select a penalty by instrument, article and unit. Output is in months. | `selected` uses each chosen range's maximum. `half_iff` characterizes reduction. `months_options` excludes double reductions. |

Under the [Code of Criminal Procedure](https://www.planalto.gov.br/ccivil_03/decreto-lei/del3689.htm)
reading, `transactionAvailable` means a legally available transação penal. The § 2 II exception
qualifies both recidivism and the specified conduct pattern. `priorBenefitWithinFiveYears`
covers the three benefits in III, and `domesticOrGenderBar` covers both categories in IV.
The result covers the proposal stage. Necessity and sufficiency require a supplied judgment.

The [Criminal Code](https://www.planalto.gov.br/ccivil_03/decreto-lei/del2848compilado.htm)
models use the repository's comparison convention of 30 days per month and 360 per year.
For prescription, use `rangeIndex: null` for a single range or fine alone. Six entries have
multiple ranges and require a zero-based index. CP 304 needs a referenced penalty. The
caller handles the art. 110 § 1 exception and any special regime. Computing a calendar deadline
requires further facts. The substitution model leaves the different limits in arts. 54 and 60 § 2
and judicial discretion unresolved.

These are bounded readings of the repository's pinned text. The caller supplies evidence,
dates already reduced to the stated units, legal classifications and any required judgments.
Lean checks the cited words and proves consequences of the definitions. A result does not
establish the facts, choose between contested interpretations or resolve the entire case.

## Reading the result

| Result | Meaning |
|---|---|
| `ok` | A value, an active modality or a passed screen. A permission leaves the choice open. |
| `blocked` | A premise failed or an exception applied. The named rule gives no conclusion. |
| `missing` | A necessary fact or source is unavailable. |
| `review` | A judgment, choice of range or unresolved textual issue remains. |

For a conjunction, a known failure settles the answer even if another fact is missing.
For alternatives, one confirmed path suffices. Otherwise the first missing fact takes
priority over the first pending judgment. An undecided exception cannot silently disappear.

## Checking rules on one act

[Catalog.counts](BrPenal/Catalog.lean) certifies 133 duties, 44 permissions and 41 prohibitions in the reviewed
rules. `entries_iff` proves exact coverage of these three tags. The [catalog](BrPenal/Catalog.lean) keeps each
unit and its original wording. Other kinds, such as powers and definitions, stay in
[Rules.allItems](BrPenal/Rules.lean). The counts measure tags available for conditional
analysis. The table above describes the separately programmed fact-to-outcome models.

```sh
lake exe cases '{"catalog":{"label":"CPP:28-A","path":"p2/I"}}'
lake exe cases '{"audit":[{"label":"CPP:28-A","path":"p2/I","index":0,"trigger":"affirmed","exception":"denied"}]}'
lake exe cases '{"consistent":["permission","prohibition"]}'
```

The first command lists the unit's entries. The second activates the first entry in that list.
Use zero-based indices. Group entries only when the same actor, act, time and context are at
issue. Set `trigger` to your assessment of scope and all conditions together, including any
alternatives. Set `exception` to whether a defeater applies. Use `null` for missing evidence and
`"pending"` for a judgment you have reserved. The tool never infers those assessments from prose.

An audit returns the individual decisions and their joint consistency. A known conflict
settles the result even with other rules pending. A positive answer requires all entries
to be resolved. `conflict_persists` proves that adding more decisions cannot erase
an existing conflict. If all are blocked, consistency holds vacuously. The third command tests
two hypothetical modalities directly and returns `false`.

## What Lean proves

The [Lean Law Map](https://lszoszk.github.io/lean-law-map/) supplies the route names.
This table describes the local code. The atlas maintains its own classifications.

| Route | Verification |
|---|---|
| A · Structural references | The existing [kernel](BrPenal/Kernel/) checks the source structure. The case models reuse the pinned texts and checked quantities. |
| B · Executable rules | [Typed functions](BrPenal/Cases/) compute bounded outcomes. Their named theorems quantify over inputs. [Regression cases](BrPenal/Cases/Tests.lean) check examples and boundaries. |
| C · Reasoning | [Reasoning.lean](BrPenal/Reasoning.lean) implements conditions, alternatives and exceptions. `blocked_dominates`, `Catalog.evaluate_iff`, `audit_ok` and `audit_conflict` specify the decision procedure. |
| D · Logic metatheory | [Deontic.lean](BrPenal/Deontic.lean) proves distribution (K), characterizes seriality by axiom D and gives a two-world counterexample to permission implying duty. |

In the semantics, duty requires an act in every ideal alternative, permission in at least
one, and prohibition in none. Seriality means each world has at least one ideal alternative.
`consistent_iff` proves that the Boolean test accepts exactly the finite lists on one act
that have a model on a serial frame. This theorem is independent of the statute.

The reasoning modules live under the project's own namespace so each repository builds
with its existing dependencies. Run `lake env lean tools/axioms.lean` to inspect proof
dependencies. The existing fault reports retain their original evidence labels.
