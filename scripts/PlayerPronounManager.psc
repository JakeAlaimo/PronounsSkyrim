Scriptname PlayerPronounManager extends ReferenceAlias

GlobalVariable Property _PlayerActivePronouns auto
GlobalVariable Property _PlayerPreferredPronouns auto
GlobalVariable Property _PlayerMultigenderSet auto ; deprecated - use configurable ranges instead
GlobalVariable Property _HoursUntilMultigenderRandomization auto

GlobalVariable Property _PronounsMultiHeWeight auto
GlobalVariable Property _PronounsMultiSheWeight auto
GlobalVariable Property _PronounsMultiTheyWeight auto

bool multigenderRandomizationEnabled = false

Event OnPlayerLoadGame()
   If (_PlayerMultigenderSet.GetValueInt() != -1)
      ConvertPronounSetIntoProbabilities()
      _PlayerMultigenderSet.SetValueInt(-1)
   EndIf
EndEvent

Event OnUpdateGameTime()
   If(multigenderRandomizationEnabled)
      RandomizePronouns()
      RegisterForSingleUpdateGameTime(_HoursUntilMultigenderRandomization.GetValue())
   EndIf
EndEvent


Function RandomizePronouns()
   float heWeight = _PronounsMultiHeWeight.GetValue()
   float sheWeight = _PronounsMultiSheWeight.GetValue()
   float theyWeight = _PronounsMultiTheyWeight.GetValue()

   PlayerPronouns.AssignWeightedPronounsRandomly(heWeight, sheWeight, theyWeight)
EndFunction

Function ConvertPronounSetIntoProbabilities()
   int set = _PlayerMultigenderSet.GetValueInt()

   If(set == 0)
      _PronounsMultiHeWeight.SetValue(0.5)
      _PronounsMultiSheWeight.SetValue(0.5)
      _PronounsMultiTheyWeight.SetValue(0.0)
   ElseIf(set == 1)
      _PronounsMultiHeWeight.SetValue(0.5)
      _PronounsMultiSheWeight.SetValue(0.0)
      _PronounsMultiTheyWeight.SetValue(0.5)
   ElseIf(set == 2)
      _PronounsMultiHeWeight.SetValue(0.0)
      _PronounsMultiSheWeight.SetValue(0.5)
      _PronounsMultiTheyWeight.SetValue(0.5)
   Else
      _PronounsMultiHeWeight.SetValue(0.33333)
      _PronounsMultiSheWeight.SetValue(0.33333)
      _PronounsMultiTheyWeight.SetValue(0.33333)
   EndIf

EndFunction

;callbacks ==============================================================

;5 possible inputs : 0 = he / his, 1 = she / her, 2 = they / them, 3 = multigender, 4 = default
Function ActivePronounsChanged(int newPronounState)
   _PlayerActivePronouns.SetValue(newPronounState)
EndFunction

;5 possible inputs : 0 = he / his, 1 = she / her, 2 = they / them, 3 = multigender, 4 = default
Function PreferredPronounsChanged(int newPronounState)
   _PlayerPreferredPronouns.SetValue(newPronounState)
EndFunction

Function StartPeriodicRandomization()
   RandomizePronouns()
   RegisterForSingleUpdateGameTime(_HoursUntilMultigenderRandomization.GetValue())
   multigenderRandomizationEnabled = true
EndFunction

Function StopPeriodicRandomization()
   multigenderRandomizationEnabled = false
 EndFunction