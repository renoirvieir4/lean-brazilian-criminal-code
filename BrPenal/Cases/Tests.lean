import BrPenal.Cases

/-! Boundary examples and negative controls checked by `lake test`. -/

namespace BrPenal.Cases.Tests

open Reasoning

private def file : Agreement.Facts := {
  adjustedMinimumDays := some 1439
  shouldArchive := some false
  formalDetailedConfession := some true
  violenceOrGraveThreat := some false
  necessaryAndSufficient := .affirmed
  transactionAvailable := some false
  recidivist := some false
  habitualRepeatedOrProfessional := .denied
  priorBenefitWithinFiveYears := some false
  domesticOrGenderBar := some false
}

example : Agreement.propose file = .ok .permission := by decide
example : Agreement.propose { file with adjustedMinimumDays := some 1440 } = .blocked .minimum := by decide
example : Agreement.propose { file with necessaryAndSufficient := .pending } = .review .sufficiency := by decide
example : Agreement.propose { file with formalDetailedConfession := none } = .missing .confession := by decide
example : Agreement.propose { file with recidivist := some true } = .review .insignificance := by decide
example : Agreement.propose { file with recidivist := some true, insignificantPriorOffenses := .affirmed } =
    .ok .permission := by decide
example : Agreement.propose { file with recidivist := some true, insignificantPriorOffenses := .denied } =
    .blocked .recidivism := by decide
example : Agreement.propose { priorBenefitWithinFiveYears := some true } = .blocked .recentBenefit := by decide
example : Agreement.propose { file with domesticOrGenderBar := some true } = .blocked .protectedContext := by decide
example : Agreement.propose { file with transactionAvailable := some true } = .blocked .transaction := by decide

private def sentence : Substitution.Facts :=
  ⟨360, some false, some false, some .noIntentionalRecidivism, .affirmed, .pending⟩

example : Substitution.forms sentence = .ok .fineOrOneRestriction := by decide
example : Substitution.forms { sentence with imposedDays := 361 } =
    .ok .restrictionAndFineOrTwoRestrictions := by decide
example : Substitution.forms { sentence with imposedDays := 1441 } = .blocked .term := by decide
example : Substitution.forms { sentence with imposedDays := 1441, negligent := some true } =
    .ok .restrictionAndFineOrTwoRestrictions := by decide
example : Substitution.forms { sentence with record := some .sameIntentional } = .blocked .sameOffense := by decide
example : Substitution.forms { sentence with record := some .differentIntentional } =
    .review .socialAssessment := by decide
example : Substitution.balance 360 331 = 30 ∧ Substitution.balance 360 329 = 31 := by decide

example : Prescription.months 3 ⟨some 20, some true, some false⟩ = .ok 18 := by decide
example : Prescription.months 3 ⟨some 21, some false, none⟩ = .ok 36 := by decide
example : Prescription.months 3 ⟨some 20, none, none⟩ = .missing .exception115 := by decide
example : Prescription.months 3 ⟨none, none, some true⟩ = .ok 36 := by decide
example : Prescription.period { label := "L9613:1" } ⟨some 20, none, some false⟩ = .ok 96 := by decide +kernel
example : Prescription.lookup { label := "CP:251", path := "p3" } = .review .selectRange := by decide +kernel
example : Prescription.lookup ⟨"CP:251", "p3", some 2⟩ = .blocked .rangeIndex := by decide +kernel
example : Prescription.lookup { label := "CP:304" } = .missing .penaltyByReference := by decide +kernel

-- An actual catalog citation and controls on one hypothetical act.
private def cited : Catalog.Application := ⟨"CPP:28-A", "p2/I", 0, some .affirmed, some .denied⟩

set_option maxRecDepth 100000 in
example : Catalog.evaluate cited = .ok .prohibition := by decide +kernel

example : Catalog.gate { cited with exception := none } = .missing .exception := by decide
example : Catalog.gate { cited with trigger := none, exception := some .affirmed } =
    .blocked .exception := by decide
example : audit (ρ := String) [.ok .duty, .ok .permission] = .ok true := by decide
example : audit (ρ := String) [.ok .duty, .ok .prohibition] = .ok false := by decide
example : audit [.missing "scope", .ok .permission, .ok .prohibition] = .ok false := by decide
example : audit [.review "scope", .ok .permission] = .review "scope" := by decide
example : audit [.blocked "exception", .ok .prohibition] = .ok true := by decide

end BrPenal.Cases.Tests
