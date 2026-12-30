Scriptname PlayerPronouns Hidden

;Important Details:
;Active Pronouns: Directly, the override that is currently being sent to the condition functions querying gender
;Preferred Pronouns: The pronouns the player character would generally like to go by, though not necessarily the way they are actively being referred to
;Pronoun Overrides: Without changing pronoun preferences, pronoun overrides allow you to force male or female pronouns to be used temporarily. Useful for things like disguise mods.
;                   Using these is distinct from setting the active pronouns alone because they prevent the active pronoun from being changed. Only one may be active at a time.


;DO NOT USE THE SKSE PLUGIN SETTER FUNCTIONS DIRECTLY. Use the exposed Papyrus controls to ensure that state is managed correctly


;SKSE Plugin Functions =========================================================================================================

;5 possible values: 0 = he/his, 1 = she/her, 2 = they/them, 3 = multigender, 4 = default
int Function GetActivePronouns() global native

;5 possible inputs : 0 = he / his, 1 = she / her, 2 = they / them, 3 = multigender, 4 = default
Function SetActivePronouns(int newActivePronounState) global native     ;DO NOT CALL THIS DIRECTLY. Use the exposed Papyrus controls to ensure that state is managed correctly

;outputs: 0 = he/his, 1 = she/her, 2 = they/them, 3 = multigender, 4 = default
int Function GetPreferredPronouns() global native

;inputs: 0 = he/his, 1 = she/her, 2 = they/them, 3 = multigender, 4 = default
Function SetPreferredPronounsDLL(int newPreferredPronounState) global native ;DO NOT CALL THIS DIRECTLY. Use the exposed Papyrus controls to ensure that state is managed correctly

;outputs: true if there is an active pronoun override, false otherwise
bool Function GetPronounOverrideActive() global native

;inputs: true = turn override on, false = turn override off
Function SetPronounOverrideActive(bool newOverrideState) global native ;DO NOT CALL THIS DIRECTLY. Use the exposed Papyrus controls to ensure that state is managed correctly

;returns whether the SKSE plugin is installed and active
bool Function IsInstalled() global native


;Papyrus Controls ========================================================================================================

;inputs: 0 = he/his, 1 = she/her, 2 = they/them, 3 = multigender, 4 = default
Function SetPreferredPronouns(int newPreferredPronounState) global

   bool _pronounsOverridden = GetPronounOverrideActive()

   If(newPreferredPronounState < 0 || newPreferredPronounState > 4)
      return
   EndIf

   SetPreferredPronounsDLL(newPreferredPronounState)
   FireEvent("preferredChanged")

   If(newPreferredPronounState == 3) ;set up special conditions for multigender characters
      FireEvent("startRandomization")
   ElseIf(_pronounsOverridden == false)
      SetActivePronouns(newPreferredPronounState)
      FireEvent("activeChanged")
      FireEvent("stopRandomization")
   Else
      FireEvent("stopRandomization")
   EndIf

EndFunction

Function AssignWeightedPronounsRandomly(float heWeight, float sheWeight, float theyWeight) global

   bool _pronounsOverridden = GetPronounOverrideActive()

   If(_pronounsOverridden == false)
      int newPronounState = -1      
      float sample = Utility.RandomFloat(0.0001, heWeight + sheWeight + theyWeight) ; inclusive, lower bound above 0 to prevent no chance options from being picked

      If(sample <= heWeight)
         newPronounState = 0
      ElseIf (sample <= heWeight + sheWeight)
         newPronounState = 1
      Else
         newPronounState = 2
      EndIf

      SetActivePronouns(newPronounState)
      FireEvent("activeChanged")
   EndIf

EndFunction

Function AssignEitherPronounsRandomly(int firstPronounState, int secondPronounState) global

   bool _pronounsOverridden = GetPronounOverrideActive()

   If(_pronounsOverridden == false)
      int newPronounState = firstPronounState      

      If(Utility.RandomInt(0, 1) == 1)
         newPronounState = secondPronounState
      EndIf

      SetActivePronouns(newPronounState)
      FireEvent("activeChanged")
   EndIf

EndFunction

Function AssignAnyPronounsRandomly() global

   bool _pronounsOverridden = GetPronounOverrideActive()

   If(_pronounsOverridden == false)
      int newPronounState = Utility.RandomInt(0, 2)
      SetActivePronouns(newPronounState)
      FireEvent("activeChanged")
   EndIf

EndFunction


;IMPORTANT: Overrides will only be applied if no other override is already active. If you set an override with this function, clear it later to allow others to set the override 
;If you fail to set an override with this function, keep track of that and don't clear the pronoun override later unless you are absolutely certain you should
;inputs: 0 = he/his, 1 = she/her, 2 = they/them. The other options should be set as preferred pronouns
;outputs: true if your override was activated, false if another override was already active first
bool Function TrySetPronounOverride(int newOverrideState) global

   bool _pronounsOverridden = GetPronounOverrideActive()

   If(_pronounsOverridden == false && newOverrideState >= 0 && newOverrideState <= 2)
      SetPronounOverrideActive(true)
      SetActivePronouns(newOverrideState)
      FireEvent("activeChanged")
   EndIf

   return !_pronounsOverridden

EndFunction

;This function will clear any active pronoun overrides, not just overrides you've set yourself. Use this liberally to clear overrides you've set, but tread carefully if clearing anything else
Function ClearPronounOverride() global
   SetPronounOverrideActive(false)
   SetPreferredPronouns(GetPreferredPronouns()) ;cheap hack to restore the default pronoun state
EndFunction


;helper function for maintaining state in PlayerPronounManager
Function FireEvent(string eventType) global

   Quest PronounsManagerQuest = Game.GetFormFromFile(0x00000D62, "Pronouns.esp") as Quest
   PlayerPronounManager Manager = PronounsManagerQuest.GetAliasByName("player") as PlayerPronounManager

   If(eventType == "activeChanged")
      Manager.ActivePronounsChanged(GetActivePronouns())
   ElseIf(eventType == "preferredChanged")
      Manager.PreferredPronounsChanged(GetPreferredPronouns())
   ElseIf(eventType == "startRandomization")
      Manager.StartPeriodicRandomization()
   ElseIf(eventType == "stopRandomization")
      Manager.StopPeriodicRandomization()
   EndIf
EndFunction