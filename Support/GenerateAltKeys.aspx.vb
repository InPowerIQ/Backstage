'================================================================================================================================
' Purpose : To Print Generate Alt keys.

'   Who             When               What
'' --------        -------           -------
''  Revathy          20-Oct-15       Intial
'' 
''  Manimaran        07-Dec-15       To fix OBJECT_CLASS_LOV, OBJECT_TYPES_LOV, OBJECT_VALUE_LOV Orderby Implemented
'' 
''  Manimaran, Prem  21-Mar-16       Revisit Change Telerik report added
''
''  Divya Priya      12-Sep-16       To Add Style Sheet
''
''  Nandhinidevi     17-Aug-16       Made Changes on Button by adding Ajax Loading panel  
''
''  Poorna.K         08-Nov-16       Use GetServerCurrentDate function for Retriving CurrentDate in rbGenerateList_OnClientClicking function.
''
''  Kiruthiga S      12-Nov-18       Changed Report Calling Path via New Web Service  
''
''  Kiruthiga S      17-Jan-19       To change the Excel format to xlsx  
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Support_GenerateAltKeys
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load


        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbAltKeyType.Focus()
        sdsDestCodes.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rbGenerateList.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rcbAltKeyType_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs)
        e.Item.Attributes.Add("obj_typ_code", e.Item.DataItem("obj_typ_code"))
        e.Item.Attributes.Add("description", e.Item.DataItem("description"))
    End Sub

    'Parameter passing in rcbAltKeys combobox
    Protected Sub rcbAltKeys_OnItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs)
        LoadAltKeys(e.Context("ObjTypeId"))
    End Sub

    'Parameter passing in rcbKeyValue combobox
    Protected Sub rcbKeyValue_OnItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs)
        LoadAltKeysValue(e.Context("ObjClassId"))
    End Sub

    Protected Sub LoadAltKeys(ByVal AltKeyTypeID As String)
        Dim ds As New DataSet
        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Try
            ds.Clear()
            rcbAltkeys.Items.Clear()

            Dim cmdAltKeys As String = "SELECT " & _
                                                     " oc.obj_cls_id " & _
                                                     " , oc.Name " & _
                                         "FROM  " & _
                                                     " object_classifications oc " & _
                                         "WHERE " & _
                                                     " oc.Obj_typ_id =" & AltKeyTypeID & _
                                        " ORDER BY " & _
                                                     " oc.name "
            Dim da As New OracleDataAdapter(cmdAltKeys, con)

            da.Fill(ds)
            rcbAltkeys.DataSource = ds
            rcbAltkeys.DataBind()
            da.Dispose()
            ds.Dispose()
        Catch ex As Exception
            ramGenerateAltKeys.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            ds.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub LoadAltKeysValue(ByVal ClassID As String)

        Dim dsValue As New DataSet
        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            dsValue.Clear()
            rcbKeyValue.Items.Clear()

            Dim cmdKeyValue As String = "SELECT " & _
                                                     "ocv.Obj_Val_Id" & _
                                                     " , ocv.obj_Cls_Value " & _
                                         "FROM  " & _
                                                     " object_class_values ocv " & _
                                         "WHERE " & _
                                                     " ocv.Obj_cls_id =" & ClassID & _
                                        " ORDER BY " & _
                                                     " ocv.obj_Cls_Value "
            Dim da As New OracleDataAdapter(cmdKeyValue, con)

            da.Fill(dsValue)
            rcbKeyValue.DataSource = dsValue
            rcbKeyValue.DataBind()
            da.Dispose()
            dsValue.Dispose()
        Catch ex As Exception
            ramGenerateAltKeys.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dsValue.Dispose()
            con.Close()
        End Try
    End Sub
    '' Added By Kiruthiga S On 11-16-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGenerateAltKeysReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AltKeysList", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
