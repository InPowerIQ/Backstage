'================================================================================================================================
' Purpose : Report for Premium Commission.

'   Who             When           What
'' --------        -------        -------
''  Karthik        21-Dec-15       Intial 
''
'' Nandhinidevi    22-sep-2016     Revisit and Added a Ajax Loading Panel.
''
'' Thamarai Selvi.E 11-Feb-2019    Rdf to trdx conversion and changed Report calling path via new webservice.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Account_PremiumCommission
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Dim l_conn_str As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbLocation As RadComboBox = TryCast(ucLocationForGrid.FindControl("rcbLocation"), RadComboBox)
        rcbLocation.OnClientSelectedIndexChanged = "rcbLocation_OnClientSelectedIndexChanged"
        rcbLocation.OnClientBlur = "rcbLocation_OnClientBlur"
        rcbLocation.Width = 150
        rcbLocation.TabIndex = 4
        Dim rcbGroup As RadComboBox = TryCast(ucEarnGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 3
        Dim rcbCashGroup As RadComboBox = TryCast(ucCashGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbCashGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbCashGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbCashGroup.TabIndex = 19
        sdsPartyType.ConnectionString = l_conn_str.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rntbBillMonth.Value = Date.Today.Month
            rntbBillYear.Value = Date.Today.Year
            cbAdd.Checked = True
            cbLife.Checked = True
            cbLtd.Checked = True
            cbStd.Checked = True
            rntbBillYear.Focus()
            rbGenReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            rbCashedGenRep.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        If hfEarnGrpID.Value = "" Then
            rcbLocation.Enabled = False
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlanTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString
        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.pln_typ_code like '{0}' OR p.description LIKE '{0}')", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " p.pln_typ_id " &
                             " , p.pln_typ_code " &
                             " , p.description " &
                    " FROM " &
                             " plan_types p " &
                    " WHERE " &
                             EnterKeyCond &
                    " ORDER BY " &
                             " p.pln_typ_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanTypes As New OracleDataAdapter(cmd)
            Dim dtPlanTypes As New DataTable()

            Try
                con.Open()
                daPlanTypes.Fill(dtPlanTypes)

                For Each dtRow As DataRow In dtPlanTypes.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_typ_code").ToString()
                    itemData.Value = dtRow("pln_typ_id").ToString()
                    itemData.Attributes("desc") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlanTypes.Dispose()
                daPlanTypes.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFeeTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( ft.fee_code like '{0}' OR ft.description LIKE '{0}')", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " ft.fee_code " &
                             " , ft.description " &
                             " , pft.collect_clm_rsv_flag " &
                             " ,pft.pln_fee_id " &
                    " FROM " &
                             " plan_fee_types pft " &
                             " JOIN fee_types ft ON (ft.fee_typ_id=pft.fee_typ_id) " &
                    " WHERE " &
                             EnterKeyCond &
                    " ORDER BY " &
                             " ft.fee_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanFeeTypes As New OracleDataAdapter(cmd)
            Dim dtPlanFeeTypes As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daPlanFeeTypes.Fill(dtPlanFeeTypes)

                If endOffset > dtPlanFeeTypes.Rows.Count Then
                    endOffset = dtPlanFeeTypes.Rows.Count
                End If

                If endOffset = dtPlanFeeTypes.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtPlanFeeTypes.Rows(DataItem)("fee_code").ToString()
                    itemData.Value = dtPlanFeeTypes.Rows(DataItem)("pln_fee_id").ToString()
                    itemData.Attributes("desc") = dtPlanFeeTypes.Rows(DataItem)("description").ToString()
                    itemData.Attributes("flag") = dtPlanFeeTypes.Rows(DataItem)("collect_clm_rsv_flag").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlanFeeTypes.Dispose()
                daPlanFeeTypes.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim whereCond As String
        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.pty_num like '{0}' OR p.name LIKE '{0}' OR p.first_name LIKE '{0}' )", matchStr)
        If context("from") = "CASH" Then
            whereCond = " pty_id IN " &
                            " (SELECT " &
                                " pu.pty_id " &
                            " FROM " &
                                " party_usages pu " &
                                " ,party_types pt " &
                            " WHERE " &
                                " pu.pty_typ_id = pt.pty_typ_id " &
                                " AND pt.pty_typ_code IN ('AGN','BRO') " &
                                " AND pt.pty_typ_id =" + IIf(context("pty_typ_id").ToString <> "", context("pty_typ_id"), "pt.pty_typ_id") + ")" &
                            " ORDER BY " &
                                " p.pty_num "
        Else
            whereCond = " p.name LIKE '%COMMISSION%' " &
                        " ORDER BY " &
                            " p.name "

        End If
        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " p.pty_num " &
                             " , p.name " &
                             " , p.pty_id " &
                             " , p.first_name " &
                    " FROM " &
                             " parties p " &
                    " WHERE " &
                             EnterKeyCond & " AND " &
                             whereCond

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParties As New OracleDataAdapter(cmd)
            Dim dtParties As New DataTable()

            Try
                con.Open()
                daParties.Fill(dtParties)

                For Each dtRow As DataRow In dtParties.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParties.Dispose()
                daParties.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPartyList(ByVal sortExpression As String, ByVal filterCond As String, ByVal pty_typ_id As String, ByVal context As String) As Generic.List(Of Parties)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim PartiesList As New System.Collections.Generic.List(Of Parties)
        Dim daParties As New OracleDataAdapter
        Dim dtParties As New DataTable
        Dim l_parties As New Parties
        Dim whereCond As String
        If HttpContext.Current.Session("username") Is Nothing Then
            l_parties = New Parties
            l_parties.ErrMsg = "Session Expired"
            PartiesList.Add(l_parties)
            Return PartiesList
        End If

        If sortExpression = "" Then
            If context = "CASH" Then
                sortExpression = " p.pty_num "
            Else
                sortExpression = " p.name "
            End If
        End If
        If context = "CASH" Then
            whereCond = " pty_id IN " &
                            " (SELECT " &
                                " pu.pty_id " &
                            " FROM " &
                                " party_usages pu " &
                                " ,party_types pt " &
                            " WHERE " &
                                " pu.pty_typ_id = pt.pty_typ_id " &
                                " AND pt.pty_typ_code IN ('AGN','BRO') " &
                                " AND pt.pty_typ_id =" + IIf(pty_typ_id <> "", pty_typ_id, "pt.pty_typ_id") + ")"
        Else
            whereCond = " p.name LIKE '%COMMISSION%' "
        End If
        Try
            query = " SELECT " &
                             " p.pty_num " &
                             " , p.name " &
                             " , p.pty_id " &
                             " , p.first_name " &
                    " FROM " &
                             " parties p " &
                    " WHERE " &
                            whereCond & filterCond.ToUpper &
                    " ORDER BY " &
                            sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daParties.SelectCommand = cmd
            daParties.Fill(dtParties)
            For Each drParties As DataRow In dtParties.Rows
                l_parties = New Parties
                l_parties.pty_id = drParties("pty_id").ToString
                l_parties.pty_num = drParties("pty_num").ToString
                l_parties.first_name = drParties("first_name").ToString
                l_parties.name = drParties("name").ToString
                l_parties.ErrMsg = "SUCCESS"
                PartiesList.Add(l_parties)
            Next
        Catch ex As Exception
            l_parties = New Parties
            l_parties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PartiesList.Add(l_parties)
        Finally
            con.Close()
            cmd.Dispose()
            daParties.Dispose()
            dtParties.Dispose()
        End Try
        Return PartiesList
    End Function

    Public Class Parties
        Private _pty_id As String
        Private _pty_num As String
        Private _name As String
        Private _first_name As String
        Private _ErrMsg As String

        Public Property pty_id As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property pty_num As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return _first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFeeTypesList(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of FeeTypes)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim FeeTypesList As New System.Collections.Generic.List(Of FeeTypes)
        Dim daFeeTypes As New OracleDataAdapter
        Dim dtFeeTypes As New DataTable
        Dim l_fee_types As New FeeTypes
        If HttpContext.Current.Session("username") Is Nothing Then
            l_fee_types = New FeeTypes
            l_fee_types.ErrMsg = "Session Expired"
            FeeTypesList.Add(l_fee_types)
            Return FeeTypesList
        End If

        If sortExpression = "" Then
            sortExpression = " ft.fee_code "
        End If
        Try
            query = " SELECT " &
                            " ft.fee_code " &
                            " , ft.description " &
                            " , pft.collect_clm_rsv_flag " &
                            " ,pft.pln_fee_id " &
                   " FROM " &
                            " plan_fee_types pft " &
                            " JOIN fee_types ft ON (ft.fee_typ_id=pft.fee_typ_id) " &
                   " WHERE " &
                            filterCond &
                   " ORDER BY " &
                            " ft.fee_code "

            con.Open()
            cmd = New OracleCommand(query, con)
            daFeeTypes.SelectCommand = cmd
            daFeeTypes.Fill(dtFeeTypes)
            For Each drFeeTypes As DataRow In dtFeeTypes.Rows
                l_fee_types = New FeeTypes
                l_fee_types.fee_code = drFeeTypes("fee_code").ToString
                l_fee_types.desc = drFeeTypes("description").ToString
                l_fee_types.clm_flag = drFeeTypes("collect_clm_rsv_flag").ToString
                l_fee_types.pln_fee_id = drFeeTypes("pln_fee_id").ToString
                l_fee_types.ErrMsg = "SUCCESS"
                FeeTypesList.Add(l_fee_types)
            Next
        Catch ex As Exception
            l_fee_types = New FeeTypes
            l_fee_types.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FeeTypesList.Add(l_fee_types)
        Finally
            con.Close()
            cmd.Dispose()
            daFeeTypes.Dispose()
            dtFeeTypes.Dispose()
        End Try
        Return FeeTypesList
    End Function

    Public Class FeeTypes
        Private _fee_code As String
        Private _desc As String
        Private _clm_flag As String
        Private _pln_fee_id As String
        Private _ErrMsg As String

        Public Property fee_code As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property desc As String
            Get
                Return Me._desc
            End Get
            Set(ByVal value As String)
                If Me._desc <> value Then
                    Me._desc = value
                End If
            End Set
        End Property

        Public Property clm_flag As String
            Get
                Return _clm_flag
            End Get
            Set(ByVal value As String)
                If Me._clm_flag <> value Then
                    Me._clm_flag = value
                End If
            End Set
        End Property

        Public Property pln_fee_id As String
            Get
                Return _pln_fee_id
            End Get
            Set(ByVal value As String)
                If Me._pln_fee_id <> value Then
                    Me._pln_fee_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    'Protected Sub rbGenReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenReport.Click, rbCashedGenRep.Click
    '    Dim result, reportname, paramlist As String
    '    Dim p_bill_date As String = Format(DateTime.Parse(rntbBillMonth.Value.ToString + "-01-" + rntbBillYear.Value.ToString), "dd-MMM-yyyy")
    '    Dim p_rec_from_date As String = Format(rdpRecFromDate.SelectedDate, "MM-dd-yyyy")
    '    Dim p_rec_to_date As String = Format(rdpRecDateTo.SelectedDate, "MM-dd-yyyy")
    '    Dim p_ernd_from_date As String = Format(rdpErndDateFrom.SelectedDate, "MM-dd-yyyy")
    '    Dim p_ernd_to_date As String = Format(rdpErndToDate.SelectedDate, "MM-dd-yyyy")

    '    If sender.id.ToString.Contains("rbGenReport") Then
    '        reportname = "prem_commission_rep"
    '        paramlist = "+p_bill_date=" + p_bill_date + "+P_grp_id=" + hfEarnGrpID.Value + "+p_rep_loc_id=" + hfRepLocId.Value + "+p_pty_id=" + hfEarnPtyId.Value +
    '                    "+p_pty_num=" + rcbParties.Text + "+p_pln_typ_id=" + rcbPlanType.SelectedValue + "+p_fee_typ_id=" + hfPlnFeeID.Value
    '        result = wsBackStage.RunReport(reportname, "PDF", paramlist)
    '    Else
    '        reportname = "prem_referral_comm_rep"
    '        paramlist = "+P_grp_id=" + hfCashGrpID.Value + "+p_from_rec_date=" + p_rec_from_date + "+p_to_rec_date=" + p_rec_to_date + "+p_pty_id=" + hfCashPtyId.Value +
    '                    "+p_pty_typ_id=" + rcbPartyType.SelectedValue + "+p_pty_num=" + rcbParty.Text + "+p_from_earned_date=" + p_ernd_from_date + "+p_to_earned_date=" + p_ernd_to_date +
    '                    "+p_unum_add_flag=" + IIf(cbAdd.Checked, "Y", "N") + "+p_unum_life_flag=" + IIf(cbLife.Checked, "Y", "N") + "+p_unum_ltd_flag=" + IIf(cbLtd.Checked, "Y", "N") +
    '                    "+p_unum_ltd_std=" + IIf(cbStd.Checked, "Y", "N")
    '        result = wsBackStage.RunReport(reportname, "PDF", paramlist)
    '    End If

    '    If result.ToUpper <> "SUCCESS" Then
    '        hfExceptionMess.Value = result
    '        ScriptManager.RegisterStartupScript(Me, [GetType](), "displayalertmessage", "Showalert();", True)
    '    End If
    'End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Added by Thamarai Selvi.E on 11-Feb-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPremiumCommissionReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PremCommissionRep", ParamList, "pdf")
        Return OutFileName
    End Function
End Class