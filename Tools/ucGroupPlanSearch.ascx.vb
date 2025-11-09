'================================================================================================================
' Purpose : To retrieve the Group&Plan details based on group 
''
''===============================================================================================================
'    Who               When                     What
''--------           -------------        ----------------------
'' Shahithya           15-APR-2015              Initial
''
'' Shahithya           21-SEP-2015              RadComboBox Changes (Added Filter="Startswith" Property)
''
'' Shahithya           29-Oct-2015             Model Name = SetupPlanModel
''
'' Saravanan Thangaraj 28-Oct-2016             Telerik 2016 has changed the column visbility property, for that changed visiblity Property.
''
'' Anandhi             09-May-2016             To change condition in Javascript
''
''Vijayalakshmi        16-Sep-2016             Added Group name filter condition.
''
''Freeda.S.N           24-Nov-16               To check the No Record condition for GetCpyListSuccess and changed the caption for plan Type as code.
''
'' Malathy             14-Mar-2017              Added Group Name filter
''
'' Malathy             11-May-2017              Fixed Enter key problem for setup plan abstract page
''
'' Kavitha N           26-Apr-2019             Added SecInsFlag for differentiating secondary insurance plan from primary insurance plan.  
''==============================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucGroupPlanSearch
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))
        edsPlnTypes.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanModel")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
