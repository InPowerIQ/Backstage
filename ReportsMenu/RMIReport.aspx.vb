'================================================================================================================================
' Purpose : To Print RMI Report.

'   Who                 When            What
'' --------             ----------      ---------
'' Prem.K               06/20/2016      Intial
'' Vignesh              09/20/2016      To Add Ajax Loading Panel.
'' Azhagu Subramaniyan  08/16/2019      Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Imports System.Web.Services

Partial Class ReportsMenu_RMI_Report
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "9"
        rcbrmiStatus.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimProduc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper.Replace("'", "''")
            EnterKeyCond = String.Format(" (org.username LIKE '{0}%' OR org.first_Name LIKE '{0}%' OR org.Last_Name LIKE '{0}%' )", matchStr)

            query = "SELECT " & _
                           " org.org_usr_id" & _
                           " ,org.userName " & _
                           " ,org.Last_Name " & _
                           " ,org.First_Name" & _
                           " , org.last_name || decode(org.first_name,null, '  ', ',  ') || org.first_name    FullName " & _
                    " FROM " & _
                           " organization_users org " & _
                   " WHERE " & _
                            " " & EnterKeyCond & " " & _
                  " ORDER BY " & _
                             " org.username "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGetClaimProductivity As New OracleDataAdapter(cmd)
            Dim dtGetClaimProductivity As New DataTable()

            Try

                con.Open()
                daGetClaimProductivity.Fill(dtGetClaimProductivity)

                For Each dtRow As DataRow In dtGetClaimProductivity.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("username") = dtRow("username").ToString()
                    itemData.Attributes("First_Name") = dtRow("First_Name").ToString()
                    itemData.Attributes("Last_Name") = dtRow("Last_Name").ToString()
                    itemData.Attributes("FullName") = dtRow("FullName").ToString()

                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGetClaimProductivity.Dispose()
                daGetClaimProductivity.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRMICODE(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper.Replace("'", "''")

            EnterKeyCond = String.Format("rmi.rmi_code LIKE '{0}%'", matchStr)

            query = "SELECT " & _
                           " rmi.rmi_id" & _
                           " ,rmi.rmi_code" & _
                   " FROM " & _
                           " request_more_info_codes rmi " & _
                    " WHERE " & _
                           " " & EnterKeyCond & " " & _
                   " ORDER BY " & _
                             " rmi.rmi_code ASC"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGetrmicode As New OracleDataAdapter(cmd)
            Dim dtGetrmicode As New DataTable()

            Try

                con.Open()
                daGetrmicode.Fill(dtGetrmicode)

                For Each dtRow As DataRow In dtGetrmicode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("rmi_id").ToString()
                    itemData.Text = dtRow("rmi_code").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGetrmicode.Dispose()
                daGetrmicode.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_sqlconnstr As New ConnString
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            whereCond = String.Format(" WHERE p.fid_ssn LIKE '{0}' ", matchStr)
        Else
            whereCond = ""
        End If

        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                             " * " & _
                    " FROM " & _
                            " ( " & _
                                " SELECT " & _
                                        "   SUBSTR(pty_pkg.Get_Pty_Name(p.pty_id), 1, 30)     PartyName " & _
                                        " , p.fid_ssn " & _
                                        " , p.name  " & _
                                        " , p.first_name   " & _
                                        " , p.gender " & _
                                        " , TO_CHAR(p.birth_date,'MM-dd-yyyy')  birth_date " & _
                                        " , p.marital_status   " & _
                                        " , p.pty_id   " & _
                                " FROM  " & _
                                        " parties                  p  " & _
                                        whereCond & _
                                        " ORDER BY " & _
                                                " p.fid_ssn ASC,  p.birth_date ASC " & _
                            " ) " & _
                    " WHERE " & _
                                " rownum <= 50 "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                daParty.Fill(dtParty)
                For Each dtRow As DataRow In dtParty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("PartyName") = dtRow("PartyName").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("marital_status") = dtRow("marital_status").ToString()

                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunRMIReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "RMIReport", param, "pdf")
        Return OutFileName
    End Function
End Class


