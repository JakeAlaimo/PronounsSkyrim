ScriptName PronounsInBio extends RaceMenuBase

GlobalVariable property HeHimWeight auto
GlobalVariable property SheHerWeight auto
GlobalVariable property TheyThemWeight auto
GlobalVariable Property UseMaleFallbackPronouns auto
GlobalVariable Property UseFemaleFallbackPronouns auto
GlobalVariable Property HoursUntilPronounRandomization auto

float HeHim
float SheHer
float TheyThem

int Version = -1

Event OnReloadSettings(Actor player, ActorBase playerBase)
    if (Version < 0)
        HeHimWeight = Game.GetFormFromFile(0x2856, "Pronouns.esp") as GlobalVariable
        SheHerWeight = Game.GetFormFromFile(0x2857, "Pronouns.esp") as GlobalVariable
        TheyThemWeight = Game.GetFormFromFile(0x2858, "Pronouns.esp") as GlobalVariable
        UseMaleFallbackPronouns = Game.GetFormFromFile(0x182B, "Pronouns.esp") as GlobalVariable
        UseFemaleFallbackPronouns = Game.GetFormFromFile(0x1D8E, "Pronouns.esp") as GlobalVariable
        HoursUntilPronounRandomization = Game.GetFormFromFile(0x12C8, "Pronouns.esp") as GlobalVariable

        Version = 0
    EndIf
EndEvent

Event On3DLoaded(ObjectReference akRef)
	OnReloadSettings(_playerActor, _playerActorBase)
EndEvent

Event OnCategoryRequest()
	;AddCategory("PronounsCategory", "$Pronouns")
EndEvent

; Use this event to reset your values to defaults as well as Add your sliders
; AddSlider(string name, int section, string callback, float min, float max, float interval, float position)
Event OnSliderRequest(Actor player, ActorBase playerBase, Race actorRace, bool isFemale)
    int PreferredPronouns = PlayerPronouns.GetPreferredPronouns()

    If (PreferredPronouns == 0) ; HeHim
        HeHimWeight.SetValue(1.0)
        SheHerWeight.SetValue(0.0)
        TheyThemWeight.SetValue(0.0)
    ElseIf (PreferredPronouns == 1) ; SheHer
        HeHimWeight.SetValue(0.0)
        SheHerWeight.SetValue(1.0)
        TheyThemWeight.SetValue(0.0)
    ElseIf (PreferredPronouns == 2) ; TheyThem
        HeHimWeight.SetValue(0.0)
        SheHerWeight.SetValue(0.0)
        TheyThemWeight.SetValue(1.0)
    EndIf

    HeHim = HeHimWeight.GetValue()
    SheHer = SheHerWeight.GetValue()
    TheyThem = TheyThemWeight.GetValue()

    AddSlider("Specify Pronouns", CATEGORY_BODY, "ChangeUseCustomPronouns", 0.0, 1.0, 1.0, (PreferredPronouns != 4) as Float)
    AddSlider("He/Him", CATEGORY_BODY, "ChangeHeHim", 0.0, 1.0, 0.01, HeHim)
    AddSlider("She/Her", CATEGORY_BODY, "ChangeSheHer", 0.0, 1.0, 0.01, SheHer)
    AddSlider("They/Them", CATEGORY_BODY, "ChangeTheyThem", 0.0, 1.0, 0.01, TheyThem)
    AddSlider("Fluidity", CATEGORY_BODY, "ChangeFluidity", 0.0, 1.0, 0.01, GetFluidity())
EndEvent

Event OnSliderChanged(string Callback, float Value)
    If (Callback == "ChangeUseCustomPronouns")
        If (PlayerPronouns.GetPreferredPronouns() == 4 && Value == 1.0)
            UpdatePronouns()
        ElseIf (Value == 0)
            PlayerPronouns.SetPreferredPronouns(4)
        EndIf
    ElseIf (Callback == "ChangeFluidity")
        AssignFluidity(Value)
        UpdatePronouns()
    ElseIf (Callback == "ChangeHeHim")
        HeHim = Value
        UpdatePronouns()
    ElseIf (Callback == "ChangeSheHer")
        SheHer = Value
        UpdatePronouns()
    ElseIf (Callback == "ChangeTheyThem")
        TheyThem = Value
        UpdatePronouns()
    EndIf
EndEvent

Function UpdatePronouns()
    int PreviousPronouns = PlayerPronouns.GetPreferredPronouns()
    float TotalWeight = HeHim + SheHer + TheyThem

    If (TotalWeight == 0 && PreviousPronouns != 4)
        PlayerPronouns.SetPreferredPronouns(4)
        SetSliderParameters("ChangeUseCustomPronouns", 0.0, 1.0, 1.0, 0.0)
        return
    EndIf

    HeHimWeight.SetValue(HeHim / TotalWeight)
    SheHerWeight.SetValue(SheHer / TotalWeight)
    TheyThemWeight.SetValue(TheyThem / TotalWeight)

    If (HeHimWeight.GetValue() == 1.0)
        PlayerPronouns.SetPreferredPronouns(0)
    ElseIf (SheHerWeight.GetValue() == 1.0)
        PlayerPronouns.SetPreferredPronouns(1)
    ElseIf (TheyThemWeight.GetValue() == 1.0)
        PlayerPronouns.SetPreferredPronouns(2)
    Else
        PlayerPronouns.SetPreferredPronouns(3)
    EndIf

    If (TheyThem > 0)
        If (HeHim > 0 && SheHer - HeHim < 0.25)
            UseMaleFallbackPronouns.SetValue(1.0)
        ElseIf (SheHer > 0)
            UseMaleFallbackPronouns.SetValue(0.0)
        EndIf

        If (SheHer > 0 && HeHim - SheHer < 0.25)
            UseFemaleFallbackPronouns.SetValue(1.0)
        ElseIf (HeHim > 0)
            UseFemaleFallbackPronouns.SetValue(0.0)
        EndIf
    EndIf

    If (PreviousPronouns == 4)
        SetSliderParameters("ChangeUseCustomPronouns", 0.0, 1.0, 1.0, 1.0)
    EndIf
EndFunction

Function AssignFluidity(float NewFluidity)
    If (NewFluidity == 0)
        HoursUntilPronounRandomization.SetValue(10000)
        return
    EndIf

    HoursUntilPronounRandomization.SetValue(168 * Math.Pow((1.0 - NewFluidity), 3.0) + 0.01)
EndFunction

float Function GetFluidity()
    If (HoursUntilPronounRandomization.GetValue() > 168)
        return 0
    EndIf

    float Fluidity = HoursUntilPronounRandomization.GetValue() - 0.01
    Fluidity /= 168.0
    Fluidity = Math.Pow(Fluidity, 0.333333)
    return 1 - Fluidity
EndFunction