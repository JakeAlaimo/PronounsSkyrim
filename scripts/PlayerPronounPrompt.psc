Scriptname PlayerPronounPrompt extends ReferenceAlias

Message Property _PronounMessage Auto

Event OnInit()
   RegisterForMenu("RaceSex Menu")
EndEvent

Event OnPlayerLoadGame()
   RegisterForMenu("RaceSex Menu")
EndEvent

Event OnMenuClose(String MenuName)

   If (PlayerPronouns.GetPreferredPronouns() != 4) ; 4 == default pronouns, aka "No Pronouns Explicitly Selected Yet"
      return ; If pronouns previously explicitly selected, skip showing the prompt
   EndIf

   int selectedPronounState = _PronounMessage.Show()
   PlayerPronouns.SetPreferredPronouns(selectedPronounState)
EndEvent
