import Lean.Data.Json
import BrPenal.Cases.Tests

/-! Run `lake exe cases` for samples or pass one JSON query. -/

open Lean BrPenal BrPenal.Cases BrPenal.Reasoning

deriving instance FromJson, ToJson for Judgment
deriving instance FromJson, ToJson for Deontic.Force
deriving instance ToJson for Result
deriving instance FromJson, ToJson for Catalog.Application
deriving instance ToJson for Catalog.Reason
deriving instance FromJson, ToJson for Agreement.Facts
deriving instance FromJson, ToJson for Substitution.Record
deriving instance FromJson, ToJson for Substitution.Facts
deriving instance FromJson, ToJson for Prescription.Citation
deriving instance FromJson, ToJson for Prescription.Facts
deriving instance ToJson for Agreement.Reason
deriving instance ToJson for Substitution.Reason
deriving instance ToJson for Substitution.Forms
deriving instance ToJson for Prescription.Reason

namespace BrPenal.Run

inductive Query where
  | agreement : Agreement.Facts → Query
  | substitution : Substitution.Facts → Query
  | balance (imposedDays servedDays : Nat)
  | prescription (citation : Prescription.Citation) (facts : Prescription.Facts)
  | catalog (label path : String)
  | audit : List Catalog.Application → Query
  | consistent : List Deontic.Force → Query
  deriving FromJson, ToJson

def answer : Query → Json
  | .agreement c => toJson (Agreement.propose c)
  | .substitution c => toJson (Substitution.forms c)
  | .balance n s => toJson (Substitution.balance n s)
  | .prescription src c => toJson (Prescription.period src c)
  | .catalog label path => Json.arr <| ((Catalog.atUnit label path).map fun e =>
      Json.mkObj [("force", toJson e.force), ("who", toJson e.norm.who),
        ("what", toJson e.norm.what), ("conditions", toJson e.norm.cond),
        ("exceptions", toJson e.norm.exc), ("quote", toJson e.norm.quote)]).toArray
  | .audit applications =>
    let ds := applications.map Catalog.evaluate
    Json.mkObj [("decisions", toJson ds), ("consistent", toJson (audit ds))]
  | .consistent fs => toJson (Deontic.consistent fs)

def samples : List Query :=
  [.agreement {
      adjustedMinimumDays := some 1080, shouldArchive := some false,
      formalDetailedConfession := some true, violenceOrGraveThreat := some false,
      necessaryAndSufficient := .pending, transactionAvailable := some false,
      recidivist := some false, habitualRepeatedOrProfessional := .denied,
      priorBenefitWithinFiveYears := some false, domesticOrGenderBar := some false },
   .substitution ⟨360, some false, some false, some .noIntentionalRecidivism, .affirmed, .pending⟩,
   .balance 360 340,
   .prescription { label := "L9613:1" } ⟨some 20, none, some false⟩,
   .catalog "CPP:28-A" "p2/I", .audit [⟨"CPP:28-A", "p2/I", 0, some .affirmed, some .denied⟩],
   .consistent [.permission, .prohibition]]

/-- Require the full printed shape. Reject unrecognized fields and
ambiguous requests instead of silently discarding input. -/
def run (s : String) : Except String Json := do
  let json ← Json.parse s
  let query : Query ← fromJson? json
  unless toJson query == json do throw "Unexpected fields or values"
  return answer query

def cli (args : List String) : IO UInt32 := do
  match args with
  | [] =>
    for sample in samples do
      let input := toJson sample
      match run input.compress with
      | .ok result =>
        unless result == answer sample do throw (IO.userError "Unexpected sample result")
        IO.println (Json.mkObj [("input", input), ("output", result)]).compress
      | .error msg => throw (IO.userError msg)
    return 0
  | [arg] =>
    let input ← if arg == "-" then (← IO.getStdin).readToEnd else pure arg
    match run input with
    | .ok result => IO.println result.compress; return 0
    | .error msg =>
      IO.eprintln s!"Invalid case ({msg}). Run 'lake exe cases' for sample inputs."
      return 1
  | _ =>
    IO.eprintln "Pass one JSON object or '-' to read from standard input."
    return 1

end BrPenal.Run

def main (args : List String) : IO UInt32 := BrPenal.Run.cli args
