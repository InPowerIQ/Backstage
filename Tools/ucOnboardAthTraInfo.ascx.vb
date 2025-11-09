'' -----------------------------------------------
'' Purpose : To Add Trainer information for onboarding
''------------------------------------------------
'' Who                          When            What
'' -----------------------------------------------------
'' Vijaya Vaishnavi.J.M       05-Oct-2018      Initial
'' Vijaya Vaishnavi.J.M       30-Oct-2018      To add TabIndex and alert for save or cancel changes
'' Vijaya Vaishnavi.J.M       31-Oct-2018      Added attribute for DateAdded and checked in alert condition
'' Vijaya Vaishnavi.J.M       01-Nov-2018      Changes done for wsOnboarding
'' Vijaya Vaishnavi.J.M       21-Nov-2018      Removed Behaviors as Move in rwAthTraInfo property.
'' Vijaya Vaishnavi.J.M       30-Nov-2018      Checked ath_tra_id in rbSave_OnClientClicking and cleared ath_tra_id in SaveAthTrainfoSuccess function
'' Anuranjana A               29-Nov-2018      Added Notes Icon
'' Vijaya Vaishnavi.J.M       06-Dec-2018      Added School and Faciliy Context
'' Anuranjana A               10-Dec-2018      Added Facility Context for uccredNotes.
'' Vijaya Vaishnavi.J.M       17-Dec-2018      Added hfAthTraCredInfoId hiddenfield to get latest inserted or updated AthTraCredInfoId.
'' Anuranjana A               14-Jan-2019      Added Licence Number and Expiry Date.
'' Anuranjana A               28-Jan-2019      Added Network detalis in trainer.
'' Anuranjana A               06-Feb-2019      Added ath_notes_cnt DataKeyName in rgTrainerNetwork for atheletic notes count.
'' Anuranjana A,              14-Feb-2019      Added a hidden field hfathBilFlag for atheletic_billing_flag.
'' Karthika R                                  Added new column for CAQH Info.
'' Vijaya Vaishnavi J.M       01-Mar-2019      Added BindEmptyTrainerCarrier() in GetTrainerInfoSuccess function, Modified if condition in rbSave_OnClientClicking.
'' Anuranjana A               12-Mar-2019      Set null for RadDatePicker in GetTrainerInfoSuccess function.
'' Vijaya Vaishnavi J.M       12-Mar-2019      Checked null conditions for datepicker results in GetTrainerInfoSuccess function.
'' Vijaya Vaishnavi J.M       13-Mar-2019      Added alert message in rwAthTraInfo_OnClientBeforeClose function.
'' Vijaya Vaishnavi J.M       13-Mar-2019      Commented lines in rwAthTraInfo_OnClientBeforeClose function.
'' Vijaya Vaishnavi J.M       14-Mar-2019      Removed commented lines in rwAthTraInfo_OnClientBeforeClose function.
'' Anuranjana A               22-Mar-2019      Replaced the label softcare Detail Report to Softcare TIN Extension.
'' Anuranjana A               10-Jul-2019      Added term_date column.
'' Azhagu Subramaniyan K R    22-Aug-2019      Added trainer type column in rcbTrainer combobox
'' Anuranjana A               25-Oct-2019      Added active_flag as a global variable.
'' Azhagu Subramaniyan K R    04-Nov-2019      Added Notes column for trainer.



Imports Telerik.Web.UI

Partial Class Tools_ucOnboardAthTraInfo
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsOnboarding.asmx"))
        rdpDateAdded.MaxDate = Date.Today
    End Sub
End Class
