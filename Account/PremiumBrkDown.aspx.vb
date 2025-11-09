'================================================================================================================================
' Purpose : Report for Retiree Payment Breakdown.

'   Who             When           What
'' --------        -------        -------
''  Karthik        24-Dec-15       Intial
'' 
''  Karthik        16-Sep-16       Revisit, Loading panel changes.
''
''  GnanaJothi S   15-Feb-19       Rdf to Telerik Report Conversion. Changed report calling path via new web service.
''
''  GnanaJothi S   12-Aug-19       To Assign Parameter for RDF and Trdx.
''
''  GnanaJothi S   19-Aug-19       To Add generate Excel Button for on cashed tab.
''
'' Uma Maheswari K 04-Feb-20      To remove SSN and Name in rpvOnEarned.
''                                    
'' K. Jusmitha     31-Mar-20      Cloud Migration - Changed Varchar as char with size 2000 in InsertTempTable
''
'' Abinaya B       11-Nov-2020     Calling PremiumBreakup Report from ReportsWS
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Account_PremiumBrkDown
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 11
        Dim rcbLocation As RadComboBox = TryCast(ucLocationForGrid.FindControl("rcbLocation"), RadComboBox)
        rcbLocation.OnClientSelectedIndexChanged = "rcbLocation_OnClientSelectedIndexChanged"
        rcbLocation.OnClientBlur = "rcbLocation_OnClientBlur"
        rcbLocation.Width = 150
        rcbLocation.TabIndex = 12
        If Not Page.IsPostBack Then
            rntbBillYear.Value = Date.Today.Year
            rntbBillMonth.Value = Date.Today.Month
            rntbBillYear.Focus()
            rbGenReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        If hfGrpID.Value = "" Then
            rcbLocation.Enabled = False
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertTempTable(ByVal year As String, ByVal month As String, ByVal from_group As String, ByVal to_group As String, ByVal report_format As String, ByVal calling_type As String) As String
        Dim reportname, query, filename As String
        Dim l_ConnStr As New ConnString
        Dim wsBackStage As New wsBackStage
        Dim p_rec_to_date As String = Format(DateTime.Parse(month + "-01-" + year), "dd-MMM-yyyy")
        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            query = " BEGIN " &
                        " DELETE FROM " &
                            " temp_prem_breakdown ; " &
                        " INSERT " &
                            " INTO " &
                        " temp_prem_breakdown " &
                            " (GRP_NUM, BILL_NUM, PTY_NAME, PTY_SSN, FEE_CODE, BIL_AMT_VOL, BIL_REP_LOC, PREM_AMT) " &
                            " SELECT " &
                                " g.grp_num                         grp_num      /* Group Number */ " &
                                " ,bh.bill_num                       bill_num    /* Bill Number */ " &
                                " ,pty_pkg.get_pty_name(p.pty_id)    pty_name    /* Employee(Insured) Name */ " &
                                " ,p.fid_ssn                         pty_ssn     /* Employee(Insured) SSN */ " &
                                " ,ft.fee_code||chr(10)||'PREMIUM'   fee_code    /* Fee Type */ " &
                                " ,bd.bil_amt                        bil_amt_vol /* Bill Detail Amount */ " &
                                " ,rl.rep_loc_code                   bil_rep_loc /* Billable Reporting Location */ " &
                                " ,bd.bil_amt                        prem_amt    /* Premium Amount */ " &
                            " FROM " &
                                " bill_hdrs bh " &
                                " ,reporting_locations rl " &
                                " ,groups g " &
                                " ,bill_details bd " &
                                " ,plan_participant_coverages ppc " &
                                " ,plan_participants pp " &
                                " ,group_insured gi " &
                                " ,parties p " &
                                " ,fee_types ft " &
                            " WHERE " &
                                    " /* Select Only New Approved Bills */ " &
                                " bh.bill_date ='" & p_rec_to_date & "'" &
                                " AND bh.bil_sta_id IN (15,21) " &
                                    " /* Get Group */ " &
                                " AND bh.rep_loc_id = rl.rep_loc_id " &
                                " AND rl.grp_id = g.grp_id " &
                                    " /* Get Only the groups range specified */ " &
                                " AND g.grp_num BETWEEN '" & from_group & "' AND '" & to_group & "'" &
                                    " /* Get Bill Details */ " &
                                " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                    " /* Get Plan Participant Coverage Code */ " &
                                " AND bd.prt_cvg_id = ppc.prt_cvg_id(+) " &
                                    " /* Get Employee Name, SSN, Hire Date */ " &
                                " AND ppc.pln_prt_id = pp.pln_prt_id(+) " &
                                " AND pp.grp_ins_id = gi.grp_ins_id(+) " &
                                " AND gi.pty_id = p.pty_id(+) " &
                                    " /* Get Fee Code */ " &
                                " AND bd.fee_typ_id = ft.fee_typ_id " &
                            " UNION ALL " &
                                " SELECT " &
                                    " g.grp_num                         grp_num     /* Group Number */ " &
                                    " ,bh.bill_num                       bill_num    /* Bill Number */ " &
                                    " ,pty_pkg.get_pty_name(p.pty_id)    pty_name    /* Employee(Insured) Name */ " &
                                    " ,p.fid_ssn                         pty_ssn     /* Employee(Insured) SSN */ " &
                                    " ,ft.fee_code||chr(10)||'VOLUME'   fee_code    /* Fee Type */ " &
                                    " ,bd.bil_benefit_amt               bil_amt_vol /* Bill Detail Amount */ " &
                                    " ,rl.rep_loc_code                   bil_rep_loc /* Billable Reporting Location */ " &
                                    " ,0                                 prem_amt    /* Premium Amount */ " &
                                " FROM " &
                                    " bill_hdrs bh " &
                                    " ,reporting_locations rl " &
                                    " ,groups g " &
                                    " ,bill_details bd " &
                                    " ,plan_participant_coverages ppc " &
                                    " ,plan_participants pp " &
                                    " ,group_insured gi " &
                                    " ,parties p " &
                                    " ,fee_types ft " &
                                " WHERE " &
                                        " /* Select Only New Approved Bills */ " &
                                    " bh.bill_date ='" & p_rec_to_date & "'" &
                                    " AND bh.bil_sta_id IN (15,21) " &
                                        " /* Get Group */ " &
                                    " AND bh.rep_loc_id = rl.rep_loc_id " &
                                    " AND rl.grp_id = g.grp_id " &
                                        " /* Get Only the groups range specified */ " &
                                    " AND g.grp_num BETWEEN '" & from_group & "' AND '" & to_group & "'" &
                                        " /* Get Bill Details */ " &
                                    " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                    " AND bd.bil_benefit_amt <> 0 " &
                                        " /* Get Plan Participant Coverage Code */ " &
                                    " AND bd.prt_cvg_id = ppc.prt_cvg_id(+) " &
                                        " /* Get Employee Name, SSN, Hire Date */ " &
                                    " AND ppc.pln_prt_id = pp.pln_prt_id(+) " &
                                    " AND pp.grp_ins_id = gi.grp_ins_id(+) " &
                                    " AND gi.pty_id = p.pty_id(+) " &
                                        " /* Get Fee Code */ " &
                                    " AND bd.fee_typ_id = ft.fee_typ_id ; " &
                        " COMMIT; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := SQLERRM ; " &
                            " ROLLBACK ; " &
                    " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                Return "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Return "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Dim p_bill_date = Format(DateTime.Parse(month + "-01-" + year), "MM-dd-yyyy")
        reportname = "premium_breakup"
        filename = "PremiumBreakup"
        If report_format = "EXCEL" Then
            If calling_type = "RDF" Then
                result = wsBackStage.GetReportFileName(reportname, "EXCEL", "+P_BILL_DATE=" + p_bill_date + "+P_FROM_GROUP=" + from_group + "+P_TO_GROUP=" + to_group)
            Else
                result = RunPremiumBrkDownReport("+P_BILL_DATE=" + p_bill_date + "+P_FROM_GROUP=" + from_group + "+P_TO_GROUP=" + to_group + "+P_FOR_EXCEL=Y", "xlsx", filename)
            End If
        End If
        If report_format = "PDF" Then
            If calling_type = "RDF" Then
                result = wsBackStage.GetReportFileName(reportname, "PDF", "+P_BILL_DATE=" + p_bill_date + "+P_FROM_GROUP=" + from_group + "+P_TO_GROUP=" + to_group)
            Else
                result = RunPremiumBrkDownReport("+P_BILL_DATE=" + p_bill_date + "+P_FROM_GROUP=" + from_group + "+P_TO_GROUP=" + to_group + "+P_FOR_EXCEL=N", "pdf", filename)
            End If
        End If
        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' OR rl.rep_loc_code LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             "  rl.rep_loc_id " &
                             " , rl.rep_loc_code " &
                             " , rl.description " &
                             " , g.grp_num " &
                             " , g.name " &
                    " FROM " &
                             " reporting_locations rl " &
                             " JOIN groups g ON (g.grp_id = rl.grp_id) " &
                    " WHERE " &
                             " rl.billable_flag='Y' " &
                             " AND " & EnterKeyCond &
                    " ORDER BY " &
                             " g.grp_num, rl.rep_loc_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daRepLoc As New OracleDataAdapter(cmd)
            Dim dtRepLoc As New DataTable()

            Try
                con.Open()
                daRepLoc.Fill(dtRepLoc)
                For Each dtRow As DataRow In dtRepLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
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
                dtRepLoc.Dispose()
                daRepLoc.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupList(ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Group)
        Dim conGrp As New OracleConnection
        Dim cmdGrp As New OracleCommand
        Dim daGrp As New OracleDataAdapter
        Dim dsGrp As New DataSet()
        Dim GrpList As New System.Collections.Generic.List(Of Group)
        Dim Group As New Group
        Dim query As String = ""
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim wsBackStage As New wsBackStage

        If HttpContext.Current.Session("username") Is Nothing Then
            Group = New Group
            Group.ErrMsg = "Session Expired"
            GrpList.Add(Group)
            Return GrpList
        End If

        conGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions = "" Then
            sortExpressions = " g.grp_num, rl.rep_loc_code "
        End If

        Try
            conGrp.Open()
            query = " SELECT " &
                             "  rl.rep_loc_id " &
                             " , rl.rep_loc_code " &
                             " , rl.description " &
                             " , g.grp_num " &
                             " , g.name " &
                    " FROM " &
                             " reporting_locations rl " &
                             " JOIN groups g ON (g.grp_id = rl.grp_id) " &
                    " WHERE " &
                             " rl.billable_flag='Y' " &
                              l_filterExpression &
                    " ORDER BY " &
                             sortExpressions


            cmdGrp = New OracleCommand(query, conGrp)
            daGrp.SelectCommand = cmdGrp
            daGrp.Fill(dsGrp)

            For Each drGrp As DataRow In dsGrp.Tables(0).Rows
                Group = New Group
                Group.grp_num = drGrp("grp_num").ToString
                Group.Name = drGrp("name").ToString
                Group.description = drGrp("description").ToString
                Group.rep_loc_code = drGrp("rep_loc_code").ToString
                Group.rep_loc_id = drGrp("rep_loc_id").ToString
                Group.ErrMsg = "SUCCESS"
                GrpList.Add(Group)
            Next
        Catch ex As Exception
            Group = New Group
            Group.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GrpList.Add(Group)
        Finally
            dsGrp.Clear()
            daGrp.Dispose()
            cmdGrp.Dispose()
            conGrp.Close()
        End Try
        Return GrpList
    End Function

    <WebMethod()>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.DoesNotContain
                filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.StartsWith
                filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EndsWith
                filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EqualTo
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotEqualTo
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.GreaterThan
                filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.LessThan
                filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.GreaterThanOrEqualTo
                filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.LessThanOrEqualTo
                filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.Between
                strExpression = expression.FieldValue.Split(" ")
                filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                Exit Select
            Case GridKnownFunction.NotBetween
                strExpression = expression.FieldValue.Split(" ")
                filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                Exit Select
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select

        Return New String(filterExpressionVal)
    End Function

    Public Class Group
        Private _grp_num As String
        Private _description As String
        Private _Name As String
        Private _rep_loc_code As String
        Private _rep_loc_id As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property rep_loc_code As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property rep_loc_id As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    ''Added by GnanaJothi S on 12-Feb-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPremiumBrkDownReport(ByVal ParamList As String, ByVal reportFormat As String, ByVal fileName As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                   HttpContext.Current.Session("login_pwd"), "BS", fileName, ParamList, reportFormat)
        Return OutFileName
    End Function
End Class
