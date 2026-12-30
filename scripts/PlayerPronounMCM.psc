Scriptname PlayerPronounMCM extends SKI_ConfigBase

GlobalVariable Property _PlayerMultigenderSet auto ; deprecated - use flexible weight vars
GlobalVariable Property _HoursUntilMultigenderRandomization auto
GlobalVariable Property _PlayerUseMaleFallbackPronouns auto
GlobalVariable Property _PlayerUseFemaleFallbackPronouns auto

GlobalVariable Property _PronounsMultiHeWeight auto
GlobalVariable Property _PronounsMultiSheWeight auto
GlobalVariable Property _PronounsMultiTheyWeight auto

string[] pronounsOptions
string[] fallbackOptions
string[] multigenderOptions
float optionsListsVersion

int preferredPronounsHandle
int fallbackPronounsHandle
int multigenderTypeHandle
int multigenderRandomizationRateHandle
int activePronounsDisplayHandle
int activeOverrideDisplayHandle
int clearOverrideButtonHandle
int repickFromSetButtonHandle

int multiHeHandle
int multiSheHandle
int multiTheyHandle
int multiTypeIndex


Event OnInit()
	parent.OnInit()

	InitOptionsLists()	
EndEvent

Function InitOptionsLists()   
   pronounsOptions = new string[5]
   pronounsOptions[0] = "He/Him "
   pronounsOptions[1] = "She/Her "
   pronounsOptions[2] = "They/Them "
   pronounsOptions[3] = "Multiple "
   pronounsOptions[4] = "Default "

   fallbackOptions = new string[4]
   fallbackOptions[0] = "Not Set/Don't Use"
   fallbackOptions[1] = "He/Him "
   fallbackOptions[2] = "She/Her "
   fallbackOptions[3] = "He/Him, She/Her"

   multigenderOptions = new string[3]
   multigenderOptions[0] = "Picking At Interval"
   multigenderOptions[1] = "Using Simultaneously"
   multigenderOptions[2] = "Picking Manually"
	
	optionsListsVersion = 1.1
EndFunction

Event OnPageReset(string page)

   If(optionsListsVersion != 1.1)
		InitOptionsLists()
   EndIf

   int activeIndex = PlayerPronouns.GetActivePronouns()
   int preferredIndex = PlayerPronouns.GetPreferredPronouns()

   SetCursorFillMode(TOP_TO_BOTTOM)

   AddHeaderOption("Pronoun Selection")
   preferredPronounsHandle = AddMenuOption("Preferred Pronouns", pronounsOptions[preferredIndex])
   fallbackPronounsHandle = AddMenuOption("They/Them Fallback", fallbackOptions[GetFallbackIndex()])   
   
   SetCursorPosition(8)

   AddHeaderOption("Multi-Pronoun Configuration")
   multiHeHandle = AddSliderOption("He/Him Weight", _PronounsMultiHeWeight.GetValue() * 100, "{0}%")
   multiSheHandle = AddSliderOption("She/Her Weight", _PronounsMultiSheWeight.GetValue() * 100, "{0}%")
   multiTheyHandle = AddSliderOption("They/Them Weight", _PronounsMultiTheyWeight.GetValue() * 100, "{0}%")

   SetCursorPosition(18)

   int multiRateFlag = OPTION_FLAG_NONE
   If (multiTypeIndex != 0)
      multiRateFlag = OPTION_FLAG_DISABLED
   EndIf

   multigenderTypeHandle = AddMenuOption("Manage By", multigenderOptions[multiTypeIndex])
   multigenderRandomizationRateHandle = AddSliderOption("Pick Pronouns", _HoursUntilMultigenderRandomization.GetValue(), "Every {2} Hour(s)", multiRateFlag)
   repickFromSetButtonHandle = AddTextOption("Pick Pronouns Manually", "")

   SetCursorPosition(1)

   AddHeaderOption("Debug")
   activePronounsDisplayHandle = AddTextOption("Active Pronouns", pronounsOptions[activeIndex], OPTION_FLAG_DISABLED)
   activeOverrideDisplayHandle = AddToggleOption("Pronoun Override Active", PlayerPronouns.GetPronounOverrideActive(), OPTION_FLAG_DISABLED)
   clearOverrideButtonHandle = AddTextOption("Clear Pronoun Override", "")

EndEvent

Event OnOptionHighlight(Int Option)
   If (Option == preferredPronounsHandle)
      SetInfoText("The gender pronouns your character uses.")
   ElseIf (Option == fallbackPronounsHandle)
      SetInfoText("The pronouns to fall back to if a scenario doesn't support They/Them pronouns. Run the Pronouns Patcher to use.")
   ElseIf (Option == multiHeHandle)
      SetInfoText("The percent of the time he/him pronouns are used if using multiple preferred pronouns.")
   ElseIf (Option == multiSheHandle)
      SetInfoText("The percent of the time she/her pronouns are used if using multiple preferred pronouns.")
   ElseIf (Option == multiTheyHandle)
      SetInfoText("The percent of the time they/them pronouns are used if using multiple preferred pronouns.")
   ElseIf (Option == multigenderTypeHandle)
      SetInfoText("Specifies how pronouns should be selected from your multi-pronoun configuration.")
   ElseIf (Option == multigenderRandomizationRateHandle)
      SetInfoText("The minimum amount of in-game time before selecting and using new pronouns from your multi-pronoun configuration.")
   ElseIf (Option == activePronounsDisplayHandle)
      SetInfoText("The current pronouns the game world is treating you as having.")
   ElseIf (Option == activeOverrideDisplayHandle)
      SetInfoText("Whether the game is currently overriding your preferred pronouns, set by another mod.")
   ElseIf (Option == clearOverrideButtonHandle)
      SetInfoText("Clears any overrides another mod has set. Use with care, only if an override persists when it shouldn't.")
   ElseIf (Option == repickFromSetButtonHandle)
      SetInfoText("With 'Multiple' pronouns selected, immediately picks a new active pronoun from the multi-pronoun configuration.")
   EndIf
EndEvent


Event OnOptionMenuOpen(int option)
   If(option == preferredPronounsHandle)
		SetMenuDialogOptions(pronounsOptions)
		SetMenuDialogDefaultIndex(4)
      SetMenuDialogStartIndex(PlayerPronouns.GetPreferredPronouns())

   ElseIf(option == fallbackPronounsHandle)
		SetMenuDialogOptions(fallbackOptions)
		SetMenuDialogDefaultIndex(0)
      SetMenuDialogStartIndex(GetFallbackIndex())

   ElseIf(option == multigenderTypeHandle)
		SetMenuDialogOptions(multigenderOptions)
		SetMenuDialogDefaultIndex(0)
      SetMenuDialogStartIndex(multiTypeIndex)
   EndIf
EndEvent

Event OnOptionMenuAccept(int option, int index)

   If(option == preferredPronounsHandle)
      SetMenuOptionValue(preferredPronounsHandle, pronounsOptions[index])
      PlayerPronouns.SetPreferredPronouns(index)

      SetTextOptionValue(activePronounsDisplayHandle, pronounsOptions[PlayerPronouns.GetActivePronouns()])

   ElseIf(option == fallbackPronounsHandle)
      _PlayerUseMaleFallbackPronouns.SetValue(Math.LogicalAnd(index, 1))
      _PlayerUseFemaleFallbackPronouns.SetValue(Math.LogicalAnd(Math.RightShift(index, 1), 1))

      SetMenuOptionValue(fallbackPronounsHandle, fallbackOptions[index])

   ElseIf(option == multigenderTypeHandle)
      SetMenuOptionValue(multigenderTypeHandle, multigenderOptions[index])

      If (index == 0)
         SetOptionFlags(multigenderRandomizationRateHandle, OPTION_FLAG_NONE)

         If (multiTypeIndex == 2)
            _HoursUntilMultigenderRandomization.SetValue(3)
            SetSliderOptionValue(multigenderRandomizationRateHandle, _HoursUntilMultigenderRandomization.GetValue(), "Every {2} Hour(s)")
            PlayerPronouns.SetPreferredPronouns(PlayerPronouns.GetPreferredPronouns()) ;hack that allows multigender status to repick and every other state to do nothing
         EndIf
      ElseIf (index == 1)
         SetOptionFlags(multigenderRandomizationRateHandle, OPTION_FLAG_DISABLED)
         _HoursUntilMultigenderRandomization.SetValue(0.01)
         SetSliderOptionValue(multigenderRandomizationRateHandle, _HoursUntilMultigenderRandomization.GetValue(), "Every {2} Hour(s)")
         PlayerPronouns.SetPreferredPronouns(PlayerPronouns.GetPreferredPronouns()) ;hack that allows multigender status to repick and every other state to do nothing
      Else
         SetOptionFlags(multigenderRandomizationRateHandle, OPTION_FLAG_DISABLED)

         _HoursUntilMultigenderRandomization.SetValue(10000)
         SetSliderOptionValue(multigenderRandomizationRateHandle, _HoursUntilMultigenderRandomization.GetValue(), "Every {2} Hour(s)")
         PlayerPronouns.SetPreferredPronouns(PlayerPronouns.GetPreferredPronouns()) ;hack that allows multigender status to repick and every other state to do nothing
      EndIf

      multiTypeIndex = index
   EndIf

EndEvent

Event OnOptionSelect(int option)
	If (option == clearOverrideButtonHandle)
      PlayerPronouns.ClearPronounOverride()
      SetToggleOptionValue(activeOverrideDisplayHandle, false)
      SetTextOptionValue(activePronounsDisplayHandle, pronounsOptions[PlayerPronouns.GetActivePronouns()])

   ElseIf (option == repickFromSetButtonHandle)
      PlayerPronouns.SetPreferredPronouns(PlayerPronouns.GetPreferredPronouns()) ;hack that allows multigender status to repick and every other state to do nothing
      SetTextOptionValue(activePronounsDisplayHandle, pronounsOptions[PlayerPronouns.GetActivePronouns()])
   EndIf
EndEvent

Event OnOptionSliderOpen(Int Option)
	If (option == multigenderRandomizationRateHandle)
			SetSliderDialogStartValue(_HoursUntilMultigenderRandomization.GetValue())
			SetSliderDialogDefaultValue(3)
			SetSliderDialogRange(0.01, 168)
         SetSliderDialogInterval(0.01)
   Else
      SetSliderDialogDefaultValue(33.3333)
      SetSliderDialogRange(0, 100)
      SetSliderDialogInterval(1)

      If (option == multiHeHandle)
			SetSliderDialogStartValue(_PronounsMultiHeWeight.GetValue() * 100)
      ElseIf (option == multiSheHandle)
			SetSliderDialogStartValue(_PronounsMultiSheWeight.GetValue() * 100)
      Else
			SetSliderDialogStartValue(_PronounsMultiTheyWeight.GetValue() * 100)
      EndIf
	EndIf
EndEvent

Event OnOptionSliderAccept(Int Option, Float Value)
   If (option == multigenderRandomizationRateHandle)
      _HoursUntilMultigenderRandomization.SetValue(Value)
      SetSliderOptionValue(multigenderRandomizationRateHandle, value, "Every {2} Hour(s)")
      PlayerPronouns.SetPreferredPronouns(PlayerPronouns.GetPreferredPronouns()) ;hack that allows multigender status to repick and every other state to do nothing
   ElseIf (option == multiHeHandle)
      float previousValue = _PronounsMultiHeWeight.GetValue()
      float difference = (Value / 100) - previousValue
      DistributePronounWeightDifferenceInverse(difference, _PronounsMultiSheWeight, multiSheHandle, _PronounsMultiTheyWeight, multiTheyHandle)
      _PronounsMultiHeWeight.SetValue(Value / 100)
      SetSliderOptionValue(multiHeHandle, value, "{0}%")
   ElseIf (option == multiSheHandle)
      float previousValue = _PronounsMultiSheWeight.GetValue()
      float difference = (Value / 100) - previousValue
      DistributePronounWeightDifferenceInverse(difference, _PronounsMultiHeWeight, multiHeHandle, _PronounsMultiTheyWeight, multiTheyHandle)
      _PronounsMultiSheWeight.SetValue(Value / 100)
      SetSliderOptionValue(multiSheHandle, value, "{0}%")
   Else
      float previousValue = _PronounsMultiTheyWeight.GetValue()
      float difference = (Value / 100) - previousValue
      DistributePronounWeightDifferenceInverse(difference, _PronounsMultiSheWeight, multiSheHandle, _PronounsMultiHeWeight, multiHeHandle)
      _PronounsMultiTheyWeight.SetValue(Value / 100)
      SetSliderOptionValue(multiTheyHandle, value, "{0}%")
   EndIf
EndEvent

int Function GetFallbackIndex()
   int index = Math.LogicalAnd(_PlayerUseMaleFallbackPronouns.GetValueInt(), 1)
   index += Math.LogicalAnd(_PlayerUseFemaleFallbackPronouns.GetValueInt(), 1) * 2
   return index
EndFunction

Function DistributePronounWeightDifferenceInverse(float difference, GlobalVariable unmodified1, int handle1, GlobalVariable unmodified2, int handle2)
   float value1 = unmodified1.GetValue()
   float value2 = unmodified2.GetValue()

   float ratio
   If(value1 || value2)
      ratio = value1 / (value1 + value2)
   Else
      ratio = 1
   EndIf

   float attemptedDistribution1 = ratio * -difference
   float newValue1 = Clamp01(value1 + attemptedDistribution1)
   float actualDistribution1 = newValue1 - value1

   float remainingDistribution = (-difference) - actualDistribution1
   float newValue2 = Clamp01(value2 + remainingDistribution)

   unmodified1.SetValue(newValue1)
   SetSliderOptionValue(handle1, newValue1 * 100, "{0}%")

   unmodified2.SetValue(newValue2)
   SetSliderOptionValue(handle2, newValue2 * 100, "{0}%")
EndFunction

float Function Clamp01(float value)
   If(value < 0)
      return 0;
   ElseIf (value > 1)
      return 1
   Else
      return value
   Endif
EndFunction