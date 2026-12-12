-- Run after lake build with lake env lean examples/Cases.lean
import BrPenal.Cases

open BrPenal BrPenal.Cases

def agreement : Agreement.Facts := {
  adjustedMinimumDays := some 1080
  shouldArchive := some false
  formalDetailedConfession := some true
  violenceOrGraveThreat := some false
  transactionAvailable := some false
  recidivist := some false
  habitualRepeatedOrProfessional := .denied
  priorBenefitWithinFiveYears := some false
  domesticOrGenderBar := some false
}

#eval Agreement.propose agreement
#eval Agreement.propose { agreement with necessaryAndSufficient := .affirmed }
#eval Agreement.propose { agreement with priorBenefitWithinFiveYears := some true }

#eval Substitution.forms ⟨361, some false, some false, some .differentIntentional, .affirmed, .pending⟩
#eval Substitution.balance 360 340
#eval Prescription.period { label := "L9613:1" } ⟨some 20, none, some false⟩
#eval Prescription.lookup ⟨"CP:251", "p3", none⟩
#eval Prescription.lookup ⟨"CP:251", "p3", some 1⟩

#check Agreement.propose_iff
#check Prescription.half_iff

-- Hypothetical rules about one actor and one act.
#eval Reasoning.audit (ρ := String) [.ok .permission, .review "exception"]
#eval Reasoning.audit (ρ := String) [.ok .duty, .ok .prohibition]
#check Deontic.consistent_iff
