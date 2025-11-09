'================================================================================================================================
' Purpose : To Generate Top Provider report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       23-Jun-2016       Initial
''
''  Poorna.K        22-Sep-2016       Add Ajax Panel
''
''  Deepika G       14-Oct-2020       Rdf to Trdx Conversion and TrdxReport calling via New Webservice call and removed pie chart functions as it is not used in RDF report.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class ReportsMenu_TopProvider
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsPlanTypCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Width = 140
        rcbGroup.Focus()

        Dim rcbNetworks As RadComboBox = TryCast(ucCBNetworks.FindControl("rcbNetworks"), RadComboBox)
        rcbNetworks.Width = 130
        rcbNetworks.TabIndex = 12
        rcbNetworks.OnClientSelectedIndexChanged = "rcbNetworks_SelectedIndexChanged"
        rcbNetworks.OnClientTextChange = "rcbNetworks_OnClientTextChange"
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function FileName(ByVal cbShowPatient As String, ByVal rdpPaidDateFrom As String, ByVal rdpToDate As String, ByVal hfGrpID As String, ByVal rntbNoOfProvs As String,
                                    ByVal rtbLocation As String, ByVal rdpIncurredDateFrom As String, ByVal rdpInCurrDtTo As String, ByVal hfNetPtyId As String,
                                    ByVal rtbProviderState As String, ByVal rtbProviderZip As String, ByVal rcbPlnTypCode As String, ByVal rcbClaimType As String, ByVal rtbProviderTIN As String,
                                    ByVal rcbAccrualLevel As String) As String


        Dim l_fileName As String = ""
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        l_fileName = (HttpContext.Current.Session("username")) + "topprovider" + Format(Date.Now, "MMddyyyHmmss") + ".xls"
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand

        If cbShowPatient = "True" Then
            Try

                Con.Open()
                cmd = New OracleCommand("RPT_PKG.RUN_TOP_PROV_PAT_LST", Con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_FILENAME", OracleType.VarChar).Value = l_fileName
                cmd.Parameters.Add("P_PAID_DATE_FROM", OracleType.DateTime).Value = CDate(rdpPaidDateFrom)
                cmd.Parameters.Add("P_PAID_DATE_TO", OracleType.DateTime).Value = CDate(rdpToDate)
                If hfGrpID <> "" Then
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = hfGrpID
                Else
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = DBNull.Value
                End If
                If rntbNoOfProvs <> "" Then
                    cmd.Parameters.Add("P_NO_OF_PROVDS", OracleType.Number).Value = rntbNoOfProvs
                Else
                    cmd.Parameters.Add("P_NO_OF_PROVDS", OracleType.Number).Value = DBNull.Value
                End If

                If rtbLocation <> "" Then
                    cmd.Parameters.Add("P_REP_LOC", OracleType.VarChar).Value = rtbLocation
                Else
                    cmd.Parameters.Add("P_REP_LOC", OracleType.VarChar).Value = DBNull.Value
                End If

                If rdpIncurredDateFrom IsNot Nothing Then
                    cmd.Parameters.Add("P_INCURRED_DATE_FROM", OracleType.DateTime).Value = CDate(rdpIncurredDateFrom)
                Else
                    cmd.Parameters.Add("P_INCURRED_DATE_FROM", OracleType.DateTime).Value = DBNull.Value
                End If

                If rdpInCurrDtTo IsNot Nothing Then
                    cmd.Parameters.Add("P_INCURRED_DATE_TO", OracleType.DateTime).Value = CDate(rdpInCurrDtTo)
                Else
                    cmd.Parameters.Add("P_INCURRED_DATE_TO", OracleType.DateTime).Value = DBNull.Value
                End If

                If hfNetPtyId <> "" Then
                    cmd.Parameters.Add("P_NET_PTY_ID", OracleType.VarChar).Value = hfNetPtyId
                Else
                    cmd.Parameters.Add("P_NET_PTY_ID", OracleType.VarChar).Value = DBNull.Value
                End If

                If rtbProviderState <> "" Then
                    cmd.Parameters.Add("P_PROV_STATE", OracleType.VarChar).Value = rtbProviderState
                Else
                    cmd.Parameters.Add("P_PROV_STATE", OracleType.VarChar).Value = DBNull.Value
                End If

                If rtbProviderZip <> "" Then
                    cmd.Parameters.Add("P_PROV_ZIP", OracleType.VarChar).Value = rtbProviderZip
                Else
                    cmd.Parameters.Add("P_PROV_ZIP", OracleType.VarChar).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_EMP_PTY_ID", OracleType.VarChar).Value = DBNull.Value


                If rcbPlnTypCode <> "" Then
                    cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number).Value = rcbPlnTypCode
                Else
                    cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number).Value = DBNull.Value
                End If

                If rcbClaimType <> "" Then
                    cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number).Value = rcbClaimType
                Else
                    cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number).Value = DBNull.Value
                End If

                If rtbProviderTIN <> "" Then
                    cmd.Parameters.Add("P_PROV_TIN", OracleType.VarChar).Value = rtbProviderTIN
                Else
                    cmd.Parameters.Add("P_PROV_TIN", OracleType.VarChar).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_BEN_ID", OracleType.Number).Value = DBNull.Value

                cmd.Parameters.Add("P_INE_ID", OracleType.Number).Value = DBNull.Value

                cmd.Parameters.Add("P_POS_ID", OracleType.Number).Value = DBNull.Value

                cmd.Parameters.Add("P_DX_CODE", OracleType.Number).Value = DBNull.Value

                If rcbAccrualLevel <> "" Then
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number).Value = rcbAccrualLevel
                Else
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number).Value = DBNull.Value
                End If

                cmd.ExecuteNonQuery()

            Catch ex As Exception

                'RadAjaxManager.GetCurrent(Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                Con.Close()
            End Try

        ElseIf cbShowPatient = "False" Then
            Try
                Con.Open()
                cmd = New OracleCommand("RPT_PKG.RUN_TOP_PROVIDER_LST", Con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_FILENAME", OracleType.VarChar).Value = l_fileName
                cmd.Parameters.Add("P_PAID_DATE_FROM", OracleType.DateTime).Value = CDate(rdpPaidDateFrom)
                cmd.Parameters.Add("P_PAID_DATE_TO", OracleType.DateTime).Value = CDate(rdpToDate)
                If hfGrpID <> "" Then
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = hfGrpID
                Else
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = DBNull.Value
                End If
                If rntbNoOfProvs <> "" Then
                    cmd.Parameters.Add("P_NO_OF_PROVDS", OracleType.Number).Value = rntbNoOfProvs
                Else
                    cmd.Parameters.Add("P_NO_OF_PROVDS", OracleType.Number).Value = DBNull.Value
                End If

                If rtbLocation <> "" Then
                    cmd.Parameters.Add("P_REP_LOC", OracleType.VarChar).Value = rtbLocation
                Else
                    cmd.Parameters.Add("P_REP_LOC", OracleType.VarChar).Value = DBNull.Value
                End If

                If rdpIncurredDateFrom IsNot Nothing Then
                    cmd.Parameters.Add("P_INCURRED_DATE_FROM", OracleType.DateTime).Value = CDate(rdpIncurredDateFrom)
                Else
                    cmd.Parameters.Add("P_INCURRED_DATE_FROM", OracleType.DateTime).Value = DBNull.Value
                End If

                If rdpInCurrDtTo IsNot Nothing Then
                    cmd.Parameters.Add("P_INCURRED_DATE_TO", OracleType.DateTime).Value = CDate(rdpInCurrDtTo)
                Else
                    cmd.Parameters.Add("P_INCURRED_DATE_TO", OracleType.DateTime).Value = DBNull.Value
                End If

                If hfNetPtyId <> "" Then
                    cmd.Parameters.Add("P_NET_PTY_ID", OracleType.VarChar).Value = hfNetPtyId
                Else
                    cmd.Parameters.Add("P_NET_PTY_ID", OracleType.VarChar).Value = DBNull.Value
                End If

                If rtbProviderState <> "" Then
                    cmd.Parameters.Add("P_PROV_STATE", OracleType.VarChar).Value = rtbProviderState
                Else
                    cmd.Parameters.Add("P_PROV_STATE", OracleType.VarChar).Value = DBNull.Value
                End If

                If rtbProviderZip <> "" Then
                    cmd.Parameters.Add("P_PROV_ZIP", OracleType.VarChar).Value = rtbProviderZip
                Else
                    cmd.Parameters.Add("P_PROV_ZIP", OracleType.VarChar).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_EMP_PTY_ID", OracleType.VarChar).Value = DBNull.Value

                If rcbPlnTypCode <> "" Then
                    cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number).Value = rcbPlnTypCode
                Else
                    cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number).Value = DBNull.Value
                End If

                If rcbClaimType <> "" Then
                    cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number).Value = rcbClaimType
                Else
                    cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number).Value = DBNull.Value
                End If

                If rtbProviderTIN <> "" Then
                    cmd.Parameters.Add("P_PROV_TIN", OracleType.VarChar).Value = rtbProviderTIN
                Else
                    cmd.Parameters.Add("P_PROV_TIN", OracleType.VarChar).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_BEN_ID", OracleType.Number).Value = DBNull.Value

                cmd.Parameters.Add("P_INE_ID", OracleType.Number).Value = DBNull.Value

                cmd.Parameters.Add("P_POS_ID", OracleType.Number).Value = DBNull.Value

                cmd.Parameters.Add("P_DX_CODE", OracleType.Number).Value = DBNull.Value

                If rcbAccrualLevel <> "" Then
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number).Value = rcbAccrualLevel
                Else
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number).Value = DBNull.Value
                End If

                cmd.ExecuteNonQuery()

            Catch ex As Exception
                'RadAjaxManager.GetCurrent.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                Con.Close()
            End Try
        End If

        Return l_fileName

    End Function

    '' Deepika (10-14-2020)- RDF to Trdx Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTopProviderReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "TopProviderReport", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
