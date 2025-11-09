'' -----------------------------------------------
'' Purpose : To Add Provider,Network information for onboarding
''------------------------------------------------
'' Who                          When            What
'' -----------------------------------------------------
'' Vijaya Vaishnavi.J.M       05-Oct-2018      Initial
'' Vijaya Vaishnavi.J.M       22-Oct-2018      Provider, network saving part completed and alignment changes
'' Vijaya Vaishnavi.J.M       25-Oct-2018      Alignment Changes.
'' Vijaya Vaishnavi.J.M       26-Oct-2018      Alignment Changes.
'' Vijaya Vaishnavi.J.M       31-Oct-2018      Added attribute for raddatepicker and checked in alert message.
'' Vijaya Vaishnavi.J.M       05-Nov-2018      Added attribute for all textbox if prov_cred_info_id is empty
'' Vijaya Vaishnavi.J.M       08-Nov-2018      Added queries in wsOnboarding, Commented rdpNxtReattestation maxdate as Today in Page_Load
'' Vijaya Vaishnavi.J.M       21-Nov-2018      Removed Behaviors as Move in rwProviderInfo property.
'' Vijaya Vaishnavi.J.M       27-Nov-2018      Added providerControlsReadonlyFalse() function in rwProviderInfo_OnClientShow
'' Anuranjana A               30-Nov-2018      Addeed Notes Column.
'' Vijaya Vaishnavi.J.M       06-Dec-2018      Added School and Facility Context
'' Anuranjana A               10-Dec-2018      Added Facility Context for uccredNotes.
'' Kavitha  N                 11-Dec-2018      Added med_licence_number,med_licence_exp_dt,dea_number , dea_exp_dt,csr_licence_number ,csr_licence_exp_dt 
'' Vijaya Vaishnavi.J.M       17-Dec-2018      Added network_status value for rtbNetworkStatus in rgProviderCarrier_OnCommand, Added hfProvCredInfoId hiddenfield to get latest inserted
''                                             or updated ProvCredInfoId
'' Vijaya Vaishnavi.J.M       29-Dec-2018      Added one "" parameter in GetNetwork,SaveNetworkInfo function.
'' Anuranjana A               06-Feb-2019      Modified rgProviderCarrier_OnRowDataBound to get prov_notes_cnt as 'Y'.
'' Anuranjana A               25-Oct-2019      Added active_flag as a global variable
Imports Telerik.Web.UI

Partial Class Tools_ucOnboardProviderInfo
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsOnboarding.asmx"))
        rdpCreStartDate.MaxDate = Date.Today
        rdpDateAdded.MaxDate = Date.Today
        rdpCAQHReattesDate.MaxDate = Date.Today
        ''rdpNxtReattestation.MinDate = Date.Today        
    End Sub
End Class
