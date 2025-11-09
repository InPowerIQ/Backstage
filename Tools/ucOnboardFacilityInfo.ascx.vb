'' -----------------------------------------------
'' Purpose : To Add Facility,EFT information for onboarding
''------------------------------------------------
'' Who                          When            What
'' -----------------------------------------------------
'' Vijaya Vaishnavi.J.M       05-Oct-2018      Initial
'' Vijaya Vaishnavi.J.M       22-Oct-2018      Payer grid saving part completed and alignment changes
'' Vijaya Vaishnavi.J.M       25-Oct-2018      Alignment changes and saving changes
'' Vijaya Vaishnavi.J.M       26-Oct-2018      Added alert message in rgFacilityPayerInfo_OnCommand
'' Vijaya Vaishnavi.J.M       29-Oct-2018      During cancel no need to close the radwindow, instead called the bind function.
'' Vijaya Vaishnavi.J.M       31-Oct-2018      Added Onclientshow function for radwindow
'' Vijaya Vaishnavi.J.M       05-Nov-2018      If DBA Name is empty, hc_name will be shown from health_centers table.
'' Vijaya Vaishnavi.J.M       07-Nov-2018      Added queries in wsOnboarding
'' , Anuranjana A
'' Vijaya Vaishnavi.J.M       21-Nov-2018      Removed Behaviors as Move in rwFacilityInfo property.
'' Vijaya Vaishnavi.J.M       27-Nov-2018      Added facilityControlsReadonlyFalse() function in rwFacilityInfo_OnClientShow
'' Vijaya Vaishnavi.J.M       06-Dec-2018      Added required field for Facility combobox
'' Vijaya Vaishnavi.J.M       17-Dec-2018      Added hfHCCredInfoId for getting latest inserted or updated HCCredInfoId

Imports Telerik.Web.UI

Partial Class Tools_ucOnboardFacilityInfo
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsOnboarding.asmx"))
        If Not IsPostBack Then
            rdpAuthorizedDate.MaxDate = Date.Today
            rdpClaimsAppliedDate.MaxDate = Date.Today
            rdpClaimsAuthorizedDate.MaxDate = Date.Today
            rdpDeniedDate.MaxDate = Date.Today
            rdpEFTAppDate.MaxDate = Date.Today
            rdpEFTAuthDate.MaxDate = Date.Today
            rdpRemAppDate.MaxDate = Date.Today
        End If
    End Sub
End Class
