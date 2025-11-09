'===================================================================================================================================
'' Purpose : To Setup Plans
''
''   Who                               When                What  
'' ----------                       -----------           -------
''  Dhamu,                          01-July-2014           Initial
''  Anandhi
''
'' Santhi,                         25-Aug-2016             Revisit
'' Balkis,
'' Karthik
''
''  Santhi                         29-Sep-2016             Added in rgGrpProvService_OnGridCreated function for Provided Service grid.
''
''  Santhi                         01-Nov-2016             Use GetServerCurrentDate function for Retriving CurrentDate in imgAddRecordCon_OnClientClick and
''                                                         lnkAddRcd_OnClientClick function.
''
''  M.Ushanandhini                 21-Dec-2016             Changed the Warnnotes (textbox) to Warnnotes Image Icon
''
''  M.Ushanandhini                 02-Jan-2017             Show Notes or Warnnotes Icon based on WarnNotes 
''
''  Santhi                         09-Jan-2017             While adding the Reporting Location clear the Branch of and Bill Location Combobox Items
''
''  Santhi                         11-Jan-2017             Give Focus for Groups DropDown when the page is initially comes.

''  M.Ushanandhini                 07-Mar-2017             In Contacts Tab, Populate name automatically based on SSN instead of using Find Button 
''
''  M.Ushanandhini                 29-Jun-2017             Clear the old items for rcbRepLocBillLocation, rcbRepLocBranchOf combobox
''
''  M.Ushanandhini                 17-Jul-2017             Give Focus to first record when click paging in rgRepLocation Grid
''  
''  Santhi                         28-Dec-2018             Added restriction for group combobox and Reporting Location grid, if Provided Services grid have any changes.
''
'' Malathy                         21-Jan-2018             Changed provided service gridcreated function to fix the dropdown opening issue
''
'' Nandhini A                      31-Oct-2019             Added company name column in rgRepLocation Grid for billing
''
'' Sahimeenal                      04-13-2020              To change the datatype of oracleParameter VarChar to Char
''
'' Roselin Monica J                10-May-2021             Removed where condition in GetAdminServ to display all admin services and
''                                                         changed the query to check the overlapping service in insert_update_delete_provided_service. 
''
'' Uma Maheswari K                 08-Sep-2021             Added new tab 'Docebo'.
''
'' K. Jusmitha                     01-Oct-2021             Made changes to synchronize employee(s) and changed the procedure name docebo_txn_req in DoceboSyncEmployees().
'' 
'' Uma Maheswari K                 04-Oct-2021             Added new function GetRoleFlag() for authorization.
''
'' Uma Maheswari K                 21-Oct-2021             To Check active_flag = 'Y' in DoceboPortalUserName().
''
'' Roselin Monica J                24-Oct-2023             To show only Billable departmens in Reporting Locations grid.
''
'' Prema Latha S
'' , Sibi S                        15-Feb-2024             To add new column census by dept in reporting location grid.
''
''Mahalakshmmi C                   26-Feb-2024             To change the default value of this option “Cen Brk?” as NOT CHECKED.
''
'' Govindaraj M                    23-Aug-2024             To Change GetRoleFlag Methode dba_role_privs change in to user_role_privs

'' Sibiyarasu S,Theepan Raj S      29-Aug-2024             To add new column "Display Link As" Portal links tab.
'==============================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Web.Util.Transactions
Imports System.Collections.Generic

Partial Class Groups_SetupGroups
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Request("Context") = "View" Then
            imgbtnAdd.Visible = False
            rbCreateClient.Visible = False
            rbCreateEmployees.Visible = False
            rbSyncRefresh.Visible = False
            rgGroups.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgGroups.MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            rgRepLocation.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgRepLocation.MasterTableView.Columns.FindByUniqueName("DeleteRepLoc").Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("AdrEditCmdClmn").Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("DeleteAddress").Visible = False
            rgContacts.MasterTableView.Columns.FindByUniqueName("ContactEdit").Visible = False
            rgContacts.MasterTableView.Columns.FindByUniqueName("DeleteContact").Visible = False
            rgContactsInfo.MasterTableView.Columns.FindByUniqueName("DeleteContactInfo").Visible = False
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("AltKeyEditColumn").Visible = False
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("AltKeyDeletecolumn").Visible = False
            rgGrpProvService.MasterTableView.Columns.FindByUniqueName("GrpProvServDelClmn").Visible = False
            rgGrpProvService.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgGrpPortalLink.MasterTableView.Columns.FindByUniqueName("GrpPortalEditCmdColumn").Visible = False
            rgGrpPortalLink.MasterTableView.Columns.FindByUniqueName("GridPortLnkDelClmn").Visible = False
            rgSetupDoceboUser.MasterTableView.Columns.FindByUniqueName("DoceboDeleteColumn").Visible = False
            hfViewContext.Value = Request("Context")
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    <WebMethod()>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    '' Groups Grid Web service starts - Added by Yogesh on 12-May-2016
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupsSel(ByVal GrpId As String) As System.Collections.Generic.IList(Of Groups)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmdgroups As New OracleCommand
        Dim drGrps As OracleDataReader
        Dim GroupList As New System.Collections.Generic.List(Of Groups)

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_Groups As New Groups
            l_Groups.ErrMsg = "Session Expired"
            GroupList.Add(l_Groups)
            Return GroupList
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            cmdgroups.Connection = con
            cmdgroups.CommandText = " SELECT " &
                                                " g.grp_id " &
                                                " , g.grp_num " &
                                                " , g.name " &
                                                " , g.cobra_admin " &
                                                " , g.tax_id " &
                                                " , g.school_flag " &
                                                " , g.k_12_flag " &
                                                " , g.corporate_flag " &
                                                " , g.mpi_c_code " &
                                                " , g.mbi_grp_num " &
                                  " FROM " &
                                                 " groups g " &
                                 " WHERE " &
                                                " g.grp_id = " & GrpId
            con.Open()
            drGrps = cmdgroups.ExecuteReader

            If drGrps.HasRows Then
                drGrps.Read()
                Dim l_Groups As New Groups
                l_Groups.grp_id = drGrps("grp_id")
                l_Groups.grp_num = drGrps("grp_num").ToString
                l_Groups.name = drGrps("name").ToString
                l_Groups.cobra_admin = IIf(drGrps("cobra_admin").ToString = "T", "TPA Administered COBRA", IIf(drGrps("cobra_admin") = "G", "Group Administered COBRA", IIf(drGrps("cobra_admin") = "O", "Outsourced COBRA", IIf(drGrps("cobra_admin") = "N", "No COBRA election", ""))))
                l_Groups.tax_id = drGrps("tax_id").ToString
                l_Groups.school_flag = (drGrps("school_flag").ToString = "Y")
                l_Groups.k_12_flag = (drGrps("k_12_flag").ToString = "Y")
                l_Groups.corporate_flag = (drGrps("corporate_flag").ToString = "Y")
                If drGrps("mpi_c_code").ToString <> "" Then
                    l_Groups.mpi_c_code = drGrps("mpi_c_code").ToString
                Else
                    l_Groups.mpi_c_code = ""
                End If
                If drGrps("mbi_grp_num").ToString <> "" Then
                    l_Groups.mbi_grp_num = drGrps("mbi_grp_num").ToString
                Else
                    l_Groups.mbi_grp_num = ""
                End If
                l_Groups.ErrMsg = "SUCCESS"
                GroupList.Add(l_Groups)
                drGrps.Close()
            Else
                Dim l_Groups As New Groups
                l_Groups.ErrMsg = "NORECORD"
                GroupList.Add(l_Groups)
            End If

        Catch ex As Exception
            Dim l_Groups As New Groups
            l_Groups.ErrMsg = ex.Message.ToString
            GroupList.Add(l_Groups)
        Finally
            cmdgroups.Dispose()
            con.Close()
        End Try

        Return GroupList
    End Function

    Public Class Groups
        Private _grp_id As Int32
        Private _grp_num As String
        Private _name As String
        Private _cobra_admin As String
        Private _tax_id As String
        Private _school_flag As Boolean
        Private _k_12_flag As Boolean
        Private _corporate_flag As Boolean
        Private _mpi_c_code As String
        Private _mbi_grp_num As String
        Private _errMsg As String

        Public Property grp_id() As Int32
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property cobra_admin() As String
            Get
                Return Me._cobra_admin
            End Get
            Set(ByVal value As String)
                If Me._cobra_admin <> value Then
                    Me._cobra_admin = value
                End If
            End Set
        End Property
        Public Property tax_id() As String
            Get
                Return Me._tax_id
            End Get
            Set(ByVal value As String)
                If Me._tax_id <> value Then
                    Me._tax_id = value
                End If
            End Set
        End Property
        Public Property school_flag() As Boolean
            Get
                Return Me._school_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._school_flag <> value Then
                    Me._school_flag = value
                End If
            End Set
        End Property
        Public Property k_12_flag() As Boolean
            Get
                Return Me._k_12_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._k_12_flag <> value Then
                    Me._k_12_flag = value
                End If
            End Set
        End Property
        Public Property corporate_flag() As Boolean
            Get
                Return Me._corporate_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._corporate_flag <> value Then
                    Me._corporate_flag = value
                End If
            End Set
        End Property
        Public Property mpi_c_code() As String
            Get
                Return Me._mpi_c_code
            End Get
            Set(ByVal value As String)
                If Me._mpi_c_code <> value Then
                    Me._mpi_c_code = value
                End If
            End Set
        End Property
        Public Property mbi_grp_num() As String
            Get
                Return Me._mbi_grp_num
            End Get
            Set(ByVal value As String)
                If Me._mbi_grp_num <> value Then
                    Me._mbi_grp_num = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertUpdDelGroups(ByVal mode As String, ByVal GrpNum As String, ByVal name As String, ByVal cobraAdmin As String, ByVal taxid As String, ByVal schoolflag As String, ByVal K12 As String, ByVal corporate As String, ByVal mpicode As String, ByVal mbigrpnum As String, ByVal GrpId As String, ByVal delGrpId As Int32) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_SqlConnStr As New ConnString
        Dim InsUpdDelGroupsQuery As String = ""
        Dim msg As New OracleParameter
        Dim grp_id As New OracleParameter
        Dim GrpInsUpdDel As String = ""


        If HttpContext.Current.Session("username") Is Nothing Then
            GrpInsUpdDel = "ERROR|Session Expired"
            Return GrpInsUpdDel
        End If

        Try
            con.ConnectionString = l_SqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            InsUpdDelGroupsQuery = " BEGIN " &
                                            " IF :P_MODE = 'INSERT' THEN " &
                                                  " INSERT INTO " &
                                         " groups ( " &
                                                                         " grp_num " &
                                                                         " , name " &
                                                                         " , cobra_admin " &
                                                                         " , tax_id " &
                                                                         " , school_flag " &
                                                                         " , k_12_flag " &
                                                                         " , corporate_flag " &
                                                                         " , mpi_c_code " &
                                                                        " , mbi_grp_num " &
                                                                        " , status " &
                                                                    " ) " &
                                             " VALUES ( " &
                                                                    " :P_GRP_NUM " &
                                                                 " , :P_NAME " &
                                                                 " , :P_COBRA_ADMIN " &
                                                                 " , :P_TAX_ID " &
                                                                 " , :P_SCHOOL_FLAG " &
                                                                 " , :P_K_12_FLAG" &
                                                                 " , :P_CORPORATE_FLAG " &
                                                                 " , :P_MPI_C_CODE " &
                                                                 " , :P_MBI_GRP_NUM " &
                                                                 " , :P_STATUS " &
                                                              " )" &
                                          " RETURNING " &
                                                            "  grp_id " &
                                          " INTO " &
                                                     "  :P_GRP_ID ; " &
                                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                                             " UPDATE " &
                                                     " groups " &
                                             " SET " &
                                                         " grp_num                           = :P_GRP_NUM " &
                                                         " , name                            = :P_NAME " &
                                                         " , cobra_admin                     = :P_COBRA_ADMIN " &
                                                         " , tax_id                          = :P_TAX_ID " &
                                                         " , school_flag                     = :P_SCHOOL_FLAG " &
                                                         " , k_12_flag                       = :P_K_12_FLAG" &
                                                         " , corporate_flag                  = :P_CORPORATE_FLAG " &
                                                         " , mpi_c_code                      = :P_MPI_C_CODE " &
                                                         " , mbi_grp_num                     = :P_MBI_GRP_NUM " &
                                                         " , status                          = :P_STATUS " &
                                        " WHERE " &
                                                           " grp_id = :P_GRP_ID ; " &
                                          " END IF; " &
                                              " :P_MESSAGE := 'SUCCESS' ;" &
                                    " EXCEPTION " &
                                 " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'PROBLEM IN MANAGING GROUP -' || SQLERRM; " &
                                         " ROLLBACK; " &
                                       " END; "
            cmd = New OracleCommand(InsUpdDelGroupsQuery, con)

            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode

            If mode = "INSERT" Or mode = "UPDATE" Then

                cmd.Parameters.Add("P_GRP_NUM", OracleType.VarChar, 10).Value = GrpNum
                cmd.Parameters.Add("P_NAME", OracleType.VarChar, 40).Value = name.ToUpper
                cmd.Parameters.Add("P_COBRA_ADMIN", OracleType.VarChar, 1).Value = cobraAdmin
                cmd.Parameters.Add("P_TAX_ID", OracleType.VarChar, 12).Value = taxid
                cmd.Parameters.Add("P_SCHOOL_FLAG", OracleType.VarChar, 1).Value = schoolflag
                cmd.Parameters.Add("P_K_12_FLAG", OracleType.VarChar, 1).Value = K12
                cmd.Parameters.Add("P_CORPORATE_FLAG", OracleType.VarChar, 1).Value = corporate


                If mpicode <> "" Then
                    cmd.Parameters.Add("P_MPI_C_CODE", OracleType.VarChar, 30).Value = mpicode
                Else
                    cmd.Parameters.Add("P_MPI_C_CODE", OracleType.VarChar, 30).Value = DBNull.Value.ToString
                End If

                If mbigrpnum <> "" Then
                    cmd.Parameters.Add("P_MBI_GRP_NUM", OracleType.VarChar, 12).Value = mbigrpnum
                Else
                    cmd.Parameters.Add("P_MBI_GRP_NUM", OracleType.VarChar, 12).Value = DBNull.Value.ToString
                End If

                cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = "NEW"

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                grp_id = New OracleParameter("P_GRP_ID", OracleType.Number, 10)
                grp_id.Direction = Data.ParameterDirection.InputOutput
                If GrpId = "" Then
                    grp_id.Value = DBNull.Value
                Else
                    grp_id.Value = GrpId
                End If
                cmd.Parameters.Add(grp_id)

                cmd.ExecuteNonQuery()
                msg.Value = msg.Value.ToString().Trim()
                If grp_id.Value.ToString <> "" Then
                    GrpInsUpdDel = String.Format("SUCCESS|{0}", grp_id.Value.ToString)
                End If

            End If
            If mode = "DELETE" Then
                InsUpdDelGroupsQuery = " DELETE FROM groups WHERE grp_id =  " & delGrpId
                cmd = New OracleCommand(InsUpdDelGroupsQuery, con)
                cmd.ExecuteNonQuery()
            End If

        Catch ex As Exception
            GrpInsUpdDel = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return GrpInsUpdDel

    End Function

    '' Reporting Locations Grid Web service starts - Added by Yogesh on 13-May-2016
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRepLocSel(ByVal GrpId As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReportingLocations)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRepLoc As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim GrpReportingLoc As New System.Collections.Generic.List(Of ReportingLocations)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_RepLoc As New ReportingLocations
            l_RepLoc.ErrMsg = "Session Expired"
            GrpReportingLoc.Add(l_RepLoc)
            Return GrpReportingLoc
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " DECODE(parent_rep_loc_id, null, rep_loc_code ,RPAD(rpt_pkg.get_rep_loc_cd(parent_rep_loc_id), 10) || RPAD(rep_loc_code, 10)) ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "BalFwdDt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If GrpId <> "" Then
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                    " SELECT " &
                                    " rl.rep_loc_id " &
                                    " , rl.rep_loc_code  rep_loc_code" &
                                    " , rl.description " &
                                    " , rl.billable_flag " &
                                    " , rl.parent_rep_loc_id  parent_rep_loc_id" &
                                    " , rl.bil_rate_break " &
                                    " , rl.bil_census_break " &
                                    " , rl.rep_loc_summary_flag " &
                                    " , rl.show_adj_details_flag " &
                                    " , rl.interface_pty_num " &
                                    " , rl.cobra_flag " &
                                    " , rl.portal_view_flag " &
                                    " , rl.balance_forward_date " &
                                    " , rl.balance_forward_adj_amt " &
                                    " , rl.bal_fwd_curr_month_day " &
                                    " , rl.bill_rep_loc_id " &
                                    " , rl.grp_id " &
                                    " , rl_bill.rep_loc_code  bill_rep_loc_code " &
                                    " , rl_par.rep_loc_code   parent_rep_loc_code " &
                                    " , adic.company_name   company_name " &
                                    " , adic.adh_inv_comp_id " &
                                    " , dbc.docebo_branch_code " &
                                    " , rl.bil_census_by_client_dept_flag   bil_census_by_client_dept_flag " &
                " FROM " &
                                    " reporting_locations   rl " &
                                    " LEFT JOIN reporting_locations    rl_bill ON ( rl.bill_rep_loc_id = rl_bill.rep_loc_id ) " &
                                    " LEFT JOIN reporting_locations    rl_par    ON ( rl.parent_rep_loc_id = rl_par.rep_loc_id ) " &
                                    " LEFT JOIN adhoc_invoice_companies adic ON(adic.adh_inv_comp_id = rl.adh_inv_comp_id) " &
                                    " LEFT JOIN docebo_branch_config    dbc  ON(dbc.rep_loc_id = rl.rep_loc_id) " &
               " WHERE " &
                                    " rl.grp_id = " & GrpId &
                                    " AND rl.client_dept_flag = 'N' " &
                                     " ORDER BY " &
                                                " DECODE(parent_rep_loc_id, null, rep_loc_code ,RPAD(rpt_pkg.get_rep_loc_cd(parent_rep_loc_id), 10) || RPAD(rep_loc_code, 10))  " &
                                                " ) q " & l_FilterExpresn &
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            Try
                cmdRepLoc = New OracleCommand(query, con)
                daRepLoc.SelectCommand = cmdRepLoc
                daRepLoc.Fill(dsRepLoc)
                If dsRepLoc.Tables(0).Rows.Count > 0 Then
                    For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                        Dim l_RepLoc As New ReportingLocations
                        l_RepLoc = New ReportingLocations
                        l_RepLoc.rep_loc_id = drRepLoc("rep_loc_id")
                        l_RepLoc.rep_loc_code = drRepLoc("rep_loc_code").ToString
                        l_RepLoc.description = drRepLoc("description").ToString
                        l_RepLoc.billable_flag = (drRepLoc("billable_flag").ToString = "Y")
                        l_RepLoc.parent_rep_loc_id = drRepLoc("parent_rep_loc_id").ToString
                        l_RepLoc.bil_rate_break = (drRepLoc("bil_rate_break").ToString = "Y")
                        l_RepLoc.bil_census_break = (drRepLoc("bil_census_break").ToString = "Y")
                        l_RepLoc.bil_census_by_client_dept_flag = (drRepLoc("bil_census_by_client_dept_flag").ToString = "Y")
                        l_RepLoc.rep_loc_summary_flag = (drRepLoc("rep_loc_summary_flag").ToString = "Y")
                        l_RepLoc.show_adj_details_flag = (drRepLoc("show_adj_details_flag").ToString = "Y")
                        l_RepLoc.interface_pty_num = drRepLoc("interface_pty_num").ToString
                        l_RepLoc.cobra_flag = (drRepLoc("cobra_flag").ToString = "Y")
                        l_RepLoc.portal_view_flag = (drRepLoc("portal_view_flag").ToString = "Y")
                        If drRepLoc("balance_forward_date").ToString <> "" Then
                            l_RepLoc.balance_forward_date = Format(drRepLoc("balance_forward_date"), "MM-dd-yyyy")
                        Else
                            l_RepLoc.balance_forward_date = ""
                        End If
                        If drRepLoc("balance_forward_adj_amt").ToString <> "" Then
                            l_RepLoc.balance_forward_adj_amt = drRepLoc("balance_forward_adj_amt")
                        End If

                        l_RepLoc.bal_fwd_curr_month_day = drRepLoc("bal_fwd_curr_month_day").ToString
                        l_RepLoc.bill_rep_loc_id = drRepLoc("bill_rep_loc_id").ToString
                        l_RepLoc.grp_id = drRepLoc("grp_id")
                        l_RepLoc.bill_rep_loc_code = drRepLoc("bill_rep_loc_code").ToString
                        l_RepLoc.parent_rep_loc_code = drRepLoc("parent_rep_loc_code").ToString
                        l_RepLoc.company_name = drRepLoc("company_name").ToString
                        l_RepLoc.adh_inv_comp_id = drRepLoc("adh_inv_comp_id").ToString
                        l_RepLoc.docebo_branch_code = drRepLoc("docebo_branch_code").ToString
                        l_RepLoc.ErrMsg = "SUCCESS"
                        l_RepLoc.RowCount = drRepLoc("rows_count").ToString
                        GrpReportingLoc.Add(l_RepLoc)
                    Next
                Else
                    Dim l_RepLoc As New ReportingLocations
                    l_RepLoc.ErrMsg = "NORECORD"
                    GrpReportingLoc.Add(l_RepLoc)
                End If

            Catch ex As Exception
                Dim l_RepLoc As New ReportingLocations
                l_RepLoc.ErrMsg = ex.Message.ToString
                GrpReportingLoc.Add(l_RepLoc)
            Finally
                dsRepLoc.Clear()
                daRepLoc.Dispose()
                cmdRepLoc.Dispose()
                con.Close()
            End Try
        End If

        Return GrpReportingLoc
    End Function

    Public Class ReportingLocations
        Private _rep_loc_id As Int32
        Private _rep_loc_code As String
        Private _description As String
        Private _billable_flag As Boolean
        Private _parent_rep_loc_id As String
        Private _bil_rate_break As Boolean
        Private _bil_census_break As Boolean
        Private _bil_census_by_dept As Boolean
        Private _rep_loc_summary_flag As Boolean
        Private _show_adj_details_flag As Boolean
        Private _interface_pty_num As String
        Private _cobra_flag As Boolean
        Private _portal_view_flag As Boolean
        Private _balance_forward_date As String
        Private _balance_forward_adj_amt As Decimal
        Private _bal_fwd_curr_month_day As String
        Private _bill_rep_loc_id As String
        Private _grp_id As Int32
        Private _bill_rep_loc_code As String
        Private _parent_rep_loc_code As String
        Private _company_name As String
        Private _adh_inv_comp_id As String
        Private _docebo_branch_code As String
        Private _rows_count As String
        Private _errMsg As String

        Public Property rep_loc_id() As Int32
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As Int32)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property billable_flag() As Boolean
            Get
                Return Me._billable_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._billable_flag <> value Then
                    Me._billable_flag = value
                End If
            End Set
        End Property

        Public Property parent_rep_loc_id() As String
            Get
                Return Me._parent_rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._parent_rep_loc_id <> value Then
                    Me._parent_rep_loc_id = value
                End If
            End Set
        End Property
        Public Property bil_census_by_client_dept_flag() As Boolean
            Get
                Return Me._bil_census_by_dept
            End Get
            Set(ByVal value As Boolean)
                If Me._bil_census_by_dept <> value Then
                    Me._bil_census_by_dept = value
                End If
            End Set
        End Property

        Public Property bil_rate_break() As Boolean
            Get
                Return Me._bil_rate_break
            End Get
            Set(ByVal value As Boolean)
                If Me._bil_rate_break <> value Then
                    Me._bil_rate_break = value
                End If
            End Set
        End Property

        Public Property bil_census_break() As Boolean
            Get
                Return Me._bil_census_break
            End Get
            Set(ByVal value As Boolean)
                If Me._bil_census_break <> value Then
                    Me._bil_census_break = value
                End If
            End Set
        End Property

        Public Property rep_loc_summary_flag() As Boolean
            Get
                Return Me._rep_loc_summary_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._rep_loc_summary_flag <> value Then
                    Me._rep_loc_summary_flag = value
                End If
            End Set
        End Property

        Public Property show_adj_details_flag() As Boolean
            Get
                Return Me._show_adj_details_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._show_adj_details_flag <> value Then
                    Me._show_adj_details_flag = value
                End If
            End Set
        End Property

        Public Property interface_pty_num() As String
            Get
                Return Me._interface_pty_num
            End Get
            Set(ByVal value As String)
                If Me._interface_pty_num <> value Then
                    Me._interface_pty_num = value
                End If
            End Set
        End Property

        Public Property cobra_flag() As Boolean
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property

        Public Property portal_view_flag() As Boolean
            Get
                Return Me._portal_view_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._portal_view_flag <> value Then
                    Me._portal_view_flag = value
                End If
            End Set
        End Property

        Public Property balance_forward_date() As String
            Get
                Return Me._balance_forward_date
            End Get
            Set(ByVal value As String)
                If Me._balance_forward_date <> value Then
                    Me._balance_forward_date = value
                End If
            End Set
        End Property

        Public Property balance_forward_adj_amt() As Decimal
            Get
                Return Me._balance_forward_adj_amt
            End Get
            Set(ByVal value As Decimal)
                If Me._balance_forward_adj_amt <> value Then
                    Me._balance_forward_adj_amt = value
                End If
            End Set
        End Property

        Public Property bal_fwd_curr_month_day() As String
            Get
                Return Me._bal_fwd_curr_month_day
            End Get
            Set(ByVal value As String)
                If Me._bal_fwd_curr_month_day <> value Then
                    Me._bal_fwd_curr_month_day = value
                End If
            End Set
        End Property

        Public Property bill_rep_loc_id() As String
            Get
                Return Me._bill_rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._bill_rep_loc_id <> value Then
                    Me._bill_rep_loc_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As Int32
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property bill_rep_loc_code() As String
            Get
                Return Me._bill_rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._bill_rep_loc_code <> value Then
                    Me._bill_rep_loc_code = value
                End If
            End Set
        End Property

        Public Property parent_rep_loc_code() As String
            Get
                Return Me._parent_rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._parent_rep_loc_code <> value Then
                    Me._parent_rep_loc_code = value
                End If
            End Set
        End Property
        Public Property company_name() As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
                End If
            End Set
        End Property
        Public Property adh_inv_comp_id() As String
            Get
                Return Me._adh_inv_comp_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_comp_id <> value Then
                    Me._adh_inv_comp_id = value
                End If
            End Set
        End Property
        Public Property docebo_branch_code() As String
            Get
                Return Me._docebo_branch_code
            End Get
            Set(ByVal value As String)
                If Me._docebo_branch_code <> value Then
                    Me._docebo_branch_code = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRepLocBranchOf(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("BillFlag") = "N" Then
            wherecond = "rl.grp_id = " & context("GrpID") &
                        " AND rl.client_dept_flag = 'N' "
        Else
            wherecond = "rl.grp_id = " & context("GrpID") &
                            " AND rl.billable_flag = 'Y' " &
                        " AND rl.client_dept_flag = 'N' "
        End If

        query = " SELECT " &
                             "   rl.rep_loc_id " &
                             " , rl.rep_loc_code " &
                " FROM " &
                            " reporting_locations rl " &
                 " WHERE " &
                            wherecond &
                " ORDER BY " &
                            " rl.rep_loc_code"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daRepLoc As New OracleDataAdapter(cmd)
        Dim dtRepLoc As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daRepLoc.Fill(dtRepLoc)
            ''     Dim i As Integer = 0
            For Each dtRow As DataRow In dtRepLoc.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("rep_loc_id").ToString()
                itemData.Text = dtRow("rep_loc_code").ToString()
                itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtRepLoc.Dispose()
            daRepLoc.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertUpdDelReportingLoc(ByVal mode As String, ByVal rep_loc_code As String, ByVal description As String, ByVal billable_flag As String, ByVal branch_rep_loc_code As String, ByVal bill_rate_break As String, ByVal bill_census_break As String, ByVal rep_loc_sum As String, ByVal shw_adj_dtl_flg As String, ByVal intr_pty_num As String, ByVal cobra_flag As String, ByVal portal_vw_flag As String, ByVal bal_fwd_date As String, ByVal bal_frwd_adj_amt As String, ByVal bal_fwd_cur_month_day As String, ByVal bill_rep_loc_code As String, ByVal GrpId As String, ByVal rep_loc_id As String, ByVal delreplocid As Int32, ByVal adh_inv_comp_id As String, ByVal cli_dep_flag As String, ByVal cens_by_dept As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_SqlConnStr As New ConnString
        Dim InsUpdDelRepLocQuery As String = ""
        Dim msg As New OracleParameter
        Dim report_loc_id As New OracleParameter
        Dim RepLocInsUpdDel As String = ""


        If HttpContext.Current.Session("username") Is Nothing Then
            RepLocInsUpdDel = "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_SqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            InsUpdDelRepLocQuery = " BEGIN " &
                                            " IF :P_MODE = 'INSERT' THEN " &
                                      " INSERT INTO " &
                                                " reporting_locations ( " &
                                                                " rep_loc_code " &
                                                                " , description " &
                                                                " , billable_flag " &
                                                                " , parent_rep_loc_id " &
                                                                " , bil_census_by_client_dept_flag " &
                                                                " , bil_rate_break " &
                                                                " , bil_census_break " &
                                                                " , rep_loc_summary_flag " &
                                                                " , show_adj_details_flag " &
                                                                " , interface_pty_num " &
                                                                " , cobra_flag " &
                                                                " , portal_view_flag " &
                                                                " , balance_forward_date " &
                                                                " , balance_forward_adj_amt " &
                                                                " , bal_fwd_curr_month_day " &
                                                                " , bill_rep_loc_id " &
                                                                " , grp_id " &
                                                                " , adh_inv_comp_id " &
                                                                " , client_dept_flag " &
                                                " ) " &
                                                " VALUES ( " &
                                                                " :P_REP_LOC_CODE " &
                                                                " , :P_DESCRIPTION " &
                                                                " , :P_BILLABLE_FLAG " &
                                                                " , :P_PARENT_REP_LOC_ID " &
                                                                " , :P_CENSUS_FLAG " &
                                                                " , :P_BIL_RATE_BREAK " &
                                                                " , :P_BIL_CENSUS_BREAK " &
                                                                " , :P_REP_LOC_SUMMARY_FLAG " &
                                                                " , :P_SHOW_ADJ_DETAILS_FLAG " &
                                                                " , :P_INTERFACE_PTY_NUM " &
                                                                " , :P_COBRA_FLAG " &
                                                                " , :P_PORTAL_VIEW_FLAG " &
                                                                " , :P_BALANCE_FORWARD_DATE " &
                                                                " , :P_BALANCE_FORWARD_ADJ_AMT " &
                                                                " , :P_BAL_FWD_CURR_MONTH_DAY " &
                                                                " , :P_BILL_REP_LOC_ID " &
                                                                " , :P_GRP_ID " &
                                                                " , :P_ADH_INV_COMP_ID " &
                                                                " , :P_CLIENT_DEPT_FLAG " &
                                                " ) " &
                                " RETURNING " &
                                                " rep_loc_id " &
                                " INTO " &
                                                " :P_REP_LOC_ID ; " &
                " ELSIF :P_MODE = 'UPDATE' THEN " &
                                " UPDATE  " &
                                                " reporting_locations " &
                                " SET " &
                                                " rep_loc_code = :P_REP_LOC_CODE " &
                                                " , description = :P_DESCRIPTION " &
                                                " , billable_flag = :P_BILLABLE_FLAG " &
                                                " , parent_rep_loc_id = :P_PARENT_REP_LOC_ID " &
                                                " , bil_census_by_client_dept_flag =  :P_CENSUS_FLAG " &
                                                " , bil_rate_break = :P_BIL_RATE_BREAK " &
                                                " , bil_census_break = :P_BIL_CENSUS_BREAK " &
                                                " , rep_loc_summary_flag = :P_REP_LOC_SUMMARY_FLAG " &
                                                " , show_adj_details_flag = :P_SHOW_ADJ_DETAILS_FLAG " &
                                                " , interface_pty_num = :P_INTERFACE_PTY_NUM " &
                                                " , cobra_flag = :P_COBRA_FLAG " &
                                                " , portal_view_flag = :P_PORTAL_VIEW_FLAG " &
                                                " , balance_forward_date = :P_BALANCE_FORWARD_DATE " &
                                                " , balance_forward_adj_amt = :P_BALANCE_FORWARD_ADJ_AMT " &
                                                " , bal_fwd_curr_month_day = :P_BAL_FWD_CURR_MONTH_DAY " &
                                                " , bill_rep_loc_id = :P_BILL_REP_LOC_ID " &
                                                " , adh_inv_comp_id = :P_ADH_INV_COMP_ID " &
                                                 " , client_dept_flag = :P_CLIENT_DEPT_FLAG" &
                                " WHERE  " &
                                                " rep_loc_id = :P_REP_LOC_ID ; " &
                                          " END IF; " &
                                              " :P_MESSAGE := 'SUCCESS' ;" &
                                    " EXCEPTION " &
                                 " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'PROBLEM IN MANAGING REPORTING_LOCATIONS -' || SQLERRM; " &
                                         " ROLLBACK; " &
                                       " END; "
            cmd = New OracleCommand(InsUpdDelRepLocQuery, con)

            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode

            If mode = "INSERT" Or mode = "UPDATE" Then
                cmd.Parameters.Add("P_REP_LOC_CODE", OracleType.VarChar, 10).Value = rep_loc_code
                cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = description
                cmd.Parameters.Add("P_BILLABLE_FLAG", OracleType.VarChar, 1).Value = billable_flag
                cmd.Parameters.Add("P_PARENT_REP_LOC_ID", OracleType.Number, 10).Value = IIf(branch_rep_loc_code = "" Or branch_rep_loc_code = "null", DBNull.Value, branch_rep_loc_code)
                cmd.Parameters.Add("P_CENSUS_FLAG", OracleType.VarChar, 1).Value = cens_by_dept
                cmd.Parameters.Add("P_BIL_RATE_BREAK", OracleType.VarChar, 1).Value = bill_rate_break
                cmd.Parameters.Add("P_BIL_CENSUS_BREAK", OracleType.VarChar, 1).Value = bill_census_break
                cmd.Parameters.Add("P_REP_LOC_SUMMARY_FLAG", OracleType.VarChar, 1).Value = rep_loc_sum
                cmd.Parameters.Add("P_SHOW_ADJ_DETAILS_FLAG", OracleType.VarChar, 1).Value = shw_adj_dtl_flg
                cmd.Parameters.Add("P_INTERFACE_PTY_NUM", OracleType.VarChar, 40).Value = intr_pty_num
                cmd.Parameters.Add("P_COBRA_FLAG", OracleType.VarChar, 1).Value = cobra_flag
                cmd.Parameters.Add("P_PORTAL_VIEW_FLAG", OracleType.VarChar, 1).Value = portal_vw_flag

                If bal_fwd_date = "" Then
                    cmd.Parameters.Add("P_BALANCE_FORWARD_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BALANCE_FORWARD_DATE", OracleType.DateTime).Value = CDate(bal_fwd_date)
                End If

                If bal_frwd_adj_amt = "" Then
                    cmd.Parameters.Add("P_BALANCE_FORWARD_ADJ_AMT", OracleType.Number).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BALANCE_FORWARD_ADJ_AMT", OracleType.Number).Value = bal_frwd_adj_amt
                End If

                If bal_fwd_cur_month_day = "" Then
                    cmd.Parameters.Add("P_BAL_FWD_CURR_MONTH_DAY", OracleType.Number).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BAL_FWD_CURR_MONTH_DAY", OracleType.Number).Value = bal_fwd_cur_month_day
                End If

                cmd.Parameters.Add("P_BILL_REP_LOC_ID", OracleType.Number, 10).Value = IIf(bill_rep_loc_code = "" Or bill_rep_loc_code = "null", DBNull.Value, bill_rep_loc_code)
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpId
                cmd.Parameters.Add("P_ADH_INV_COMP_ID", OracleType.Number, 10).Value = IIf(adh_inv_comp_id = "" Or adh_inv_comp_id = "null", DBNull.Value, adh_inv_comp_id)
                cmd.Parameters.Add("P_CLIENT_DEPT_FLAG", OracleType.VarChar, 1).Value = IIf(cli_dep_flag <> "", cli_dep_flag, DBNull.Value)

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                report_loc_id = New OracleParameter("P_REP_LOC_ID", OracleType.Number, 10)
                report_loc_id.Direction = Data.ParameterDirection.InputOutput
                If rep_loc_id = "" Then
                    report_loc_id.Value = DBNull.Value
                Else
                    report_loc_id.Value = rep_loc_id
                End If
                cmd.Parameters.Add(report_loc_id)

                cmd.ExecuteNonQuery()
                msg.Value = msg.Value.ToString().Trim()
                If msg.Value.ToString = "SUCCESS" Then
                    RepLocInsUpdDel = msg.Value.ToString + "|" + report_loc_id.Value.ToString
                Else
                    RepLocInsUpdDel = msg.Value.ToString + "|" + report_loc_id.Value.ToString
                End If

            End If
            If mode = "DELETE" Then
                InsUpdDelRepLocQuery = " DELETE FROM reporting_locations WHERE rep_loc_id =  " & delreplocid
                cmd = New OracleCommand(InsUpdDelRepLocQuery, con)
                cmd.ExecuteNonQuery()
                RepLocInsUpdDel = "SUCCESS"
            End If

        Catch ex As Exception
            RepLocInsUpdDel = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return RepLocInsUpdDel

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function validate_interface_pty_num(ByVal Rep_Loc_id As String) As String
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim l_ValidatePtyNum As String

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ValidatePtyNum = "Session Expired"
        End If

        Try
            Dim ValInterPtyNumquery As String = " DECLARE " &
                                              " l_cnt number ; " &
                                                      " BEGIN " &
                                                              " SELECT " &
                                                                       " COUNT(*) " &
                                                                " INTO " &
                                                                       " l_cnt " &
                                                                " FROM " &
                                                                       " bill_hdrs " &
                                                               " WHERE " &
                                                                       " rep_loc_id = :P_REP_LOC_ID " &
                                                                       " and exp_bch_id is not null ; " &
                                                               " IF l_cnt > 0 THEN " &
                                                                       " :P_MESSAGE :=  'Bills have been exported with this reporting location, therefore changing Interface Pty Num is not allowed' ; " &
                                                                       " RETURN ; " &
                                                               " END IF ; " &
                                                               " SELECT " &
                                                                       " COUNT(*) " &
                                                                " INTO " &
                                                                       " l_cnt " &
                                                                " FROM " &
                                                                       " receipt_hdrs " &
                                                               " WHERE " &
                                                                       " rep_loc_id = :P_REP_LOC_ID " &
                                                                       " and exp_bch_id is not null ; " &
                                                               " IF l_cnt > 0 THEN " &
                                                                          " :P_MESSAGE :=  'Receipts have been exported with this reporting location, therefore changing Interface Pty Num is not allowed' ; " &
                                                               " END IF ; " &
                                                        " END;  "
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ValInterPtyNumquery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Int32).Value = Rep_Loc_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "" Then
                l_ValidatePtyNum = "SUCCESS"
            Else
                l_ValidatePtyNum = ErrMsg.Value
            End If

        Catch ex As Exception
            l_ValidatePtyNum = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_ValidatePtyNum

    End Function

    '' Address Tab
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAddressType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        Dim query As String = " SELECT " &
                             "   adt.add_type_id " &
                             " , adt.add_type_code " &
                " FROM " &
                            " address_types adt " &
                " ORDER BY " &
                            " adt.add_type_code"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAddrType As New OracleDataAdapter(cmd)
        Dim dtAddrType As New DataTable()

        Try
            con.Open()
            daAddrType.Fill(dtAddrType)
            For Each dtRow As DataRow In dtAddrType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("add_type_id").ToString()
                itemData.Text = dtRow("add_type_code").ToString()
                itemData.Attributes("add_type_code") = dtRow("add_type_code").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtAddrType.Dispose()
            daAddrType.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpAddressSel(ByVal RepLocId As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Address)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim Address As New Address
        Dim query As String = String.Empty
        Dim AddressList As New System.Collections.Generic.List(Of Address)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            Address = New Address
            Address.ErrMsg = "Session Expired"
            AddressList.Add(Address)
            Return AddressList
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "effectivaDate" Or expression.ColumnUniqueName = "terminationDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " activeFlag desc, effectivaDate desc, terminationDate desc ", sortExp)

        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                            "SELECT " &
                                                            " q.* " &
                                                                " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            "FROM ( " &
                                                            " SELECT " &
                                                                        "   add_id                                      addID " &
                                                                        " , adt.add_type_code                          addTypeCode " &
                                                                        " , adr.add_type_id                            addTypID" &
                                                                        " , address_1                                  address_1 " &
                                                                        " , address_2                                  address_2 " &
                                                                        " , city                                       city" &
                                                                        " , state                                      state" &
                                                                        " , zip                                        zip" &
                                                                        " , active_flag                                activeFlag" &
                                                                        " , effective_date                             effectivaDate" &
                                                                        " , termination_date                           terminationDate " &
                                                                    " FROM " &
                                                                        " addresses		adr " &
                                                                        " JOIN address_types	adt	ON (adt.add_type_id = adr.add_type_id) " &
                                                                    " WHERE " &
                                                                        " rep_loc_id  = " & RepLocId &
                                                " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"


            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)
            If dsAddress.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsAddress.Tables(0).Rows
                    Address = New Address
                    Address.addTypeCode = dr("addTypeCode").ToString
                    Address.addID = dr("addID").ToString
                    Address.addTypID = dr("addTypID").ToString
                    Address.address_1 = dr("address_1").ToString
                    Address.address_2 = dr("address_2").ToString
                    Address.city = dr("city").ToString
                    Address.state = dr("state").ToString
                    Address.zip = dr("zip").ToString
                    If dr("effectivaDate").ToString <> "" Then
                        Address.effectivaDate = Format(dr("effectivaDate"), "MM-dd-yyyy")
                    End If
                    If dr("terminationDate").ToString <> "" Then
                        Address.terminationDate = Format(dr("terminationDate"), "MM-dd-yyyy")
                    End If
                    Address.activeFlag = (dr("activeFlag").ToString = "Y")
                    Address.ErrMsg = "SUCCESS"
                    AddressList.Add(Address)
                Next
            Else
                Address = New Address
                Address.ErrMsg = "NORECORD"
                AddressList.Add(Address)
            End If


        Catch ex As Exception
            Address = New Address
            Address.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AddressList.Add(Address)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AddressList
    End Function

    Public Class Address
        Private _addTypeCode As String
        Private _addID As Int32
        Private _addTypID As Int32
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _effectivaDate As String
        Private _activeFlag As Boolean
        Private _terminationDate As String
        Private _errMsg As String

        Public Property addID() As Int32
            Get
                Return Me._addID
            End Get
            Set(ByVal value As Int32)
                If Me._addID <> value Then
                    Me._addID = value
                End If
            End Set
        End Property
        Public Property addTypID() As Int32
            Get
                Return Me._addTypID
            End Get
            Set(ByVal value As Int32)
                If Me._addTypID <> value Then
                    Me._addTypID = value
                End If
            End Set
        End Property

        Public Property addTypeCode() As String
            Get
                Return Me._addTypeCode
            End Get
            Set(ByVal value As String)
                If Me._addTypeCode <> value Then
                    Me._addTypeCode = value
                End If
            End Set
        End Property

        Public Property address_1() As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property
        Public Property address_2() As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property

        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property

        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property

        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property effectivaDate() As String
            Get
                Return Me._effectivaDate
            End Get
            Set(ByVal value As String)
                If Me._effectivaDate <> value Then
                    Me._effectivaDate = value
                End If
            End Set
        End Property

        Public Property activeFlag() As Boolean
            Get
                Return Me._activeFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._activeFlag <> value Then
                    Me._activeFlag = value
                End If
            End Set
        End Property

        Public Property terminationDate() As String
            Get
                Return Me._terminationDate
            End Get
            Set(ByVal value As String)
                If Me._terminationDate <> value Then
                    Me._terminationDate = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function AddressInsUpdDel(ByVal addressType As String, ByVal addressID As String, ByVal addressTypID As String, ByVal address1 As String, ByVal address2 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal effectivaDate As String, ByVal terminationDate As String, ByVal activeFlag As String, ByVal replocid As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, AddID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            If addressType = "INSERT" Then
                query = " BEGIN " &
                                    " 	INSERT INTO " &
                                    " 		addresses ( " &
                                    " 			add_type_id " &
                                    " 			, address_1 " &
                                    " 			, address_2 " &
                                    " 			, city " &
                                    " 			, state " &
                                    " 			, zip " &
                                    " 			, effective_date " &
                                    " 			, termination_date " &
                                    " 			, active_flag " &
                                    " 			, rep_loc_id " &
                                    " 			) " &
                                    " 		VALUES ( " &
                                    " 			:P_ADD_TYPE_ID " &
                                    " 			, :P_ADDRESS_1 " &
                                    " 			, :P_ADDRESS_2 " &
                                    " 			, :P_CITY " &
                                    " 			, :P_STATE " &
                                    " 			, :P_ZIP " &
                                    " 			, :P_EFFECTIVE_DATE " &
                                    " 			, :P_TERMINATION_DATE " &
                                    " 			, :P_ACTIVE_FLAG " &
                                    " 			, :P_REP_LOC_ID " &
                                    " 			) " &
                                    " 		RETURNING  " &
                                    " 			add_id  " &
                                    " 		INTO " &
                                    " 			:P_ADD_ID ; " &
                                    "  " &
                                    " 		:P_MESSAGE := 'SUCCESS' ; " &
                         " EXCEPTION " &
                            " 	WHEN OTHERS THEN " &
                                    " 	:P_MESSAGE := SQLERRM ; " &
                                    " ROLLBACK; " &
                        " END ; "

            ElseIf addressType = "UPDATE" Then
                query = " BEGIN " &
                                        " 	/* -- Updating the Address */ " &
                                        " 	UPDATE " &
                                                " 		addresses " &
                                        " 	SET " &
                                                " 		add_type_id	= :P_ADD_TYPE_ID " &
                                                " 		, address_1	= :P_ADDRESS_1 " &
                                                " 		, address_2	= :P_ADDRESS_2 " &
                                                " 		, city		= :P_CITY " &
                                                " 		, state		= :P_STATE " &
                                                " 		, zip		= :P_ZIP " &
                                                " 		, effective_date	= :P_EFFECTIVE_DATE " &
                                                " 		, termination_date	= :P_TERMINATION_DATE " &
                                                " 		, active_flag	= :P_ACTIVE_FLAG " &
                                        " 	WHERE " &
                                                " 		add_id = :P_ADD_ID ; " &
                                                "  " &
                                                " 	:P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                    " 	WHEN OTHERS THEN " &
                                        " 		:P_MESSAGE := SQLERRM ; " &
                                        " ROLLBACK; " &
                        " END ; "

            ElseIf addressType = "DELETE" Then

                query = " BEGIN " &
                                " 	/* -- Deleting the address */ " &
                                " 	DELETE FROM addresses WHERE add_id = :P_ADD_ID ; " &
                                "  " &
                                " 	:P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                " 	WHEN OTHERS THEN " &
                                " 		:P_MESSAGE := SQLERRM ; " &
                                " ROLLBACK; " &
                        " END ; "
            End If
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If addressType = "INSERT" Then
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = replocid
            End If
            If addressType = "INSERT" Or addressType = "UPDATE" Then
                cmd.Parameters.Add("P_ADD_TYPE_ID", OracleType.Number, 10).Value = addressTypID
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = address1
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = address2
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = city
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = state
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = zip
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = effectivaDate
                If terminationDate = Nothing Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = terminationDate
                End If

                cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 2).Value = activeFlag
                AddID = New OracleParameter("P_ADD_ID", OracleType.Number, 10)
                AddID.Direction = ParameterDirection.InputOutput
                If addressID = "" Then
                    AddID.Value = DBNull.Value
                Else
                    AddID.Value = addressID
                End If
                cmd.Parameters.Add(AddID)
            End If

            If addressType = "DELETE" Then
                cmd.Parameters.Add("P_ADD_ID", OracleType.Number, 10).Value = addressID
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}|{1}", ErrMsg.Value, AddID.Value)
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Contacts Tab
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpContacts(ByVal replocid As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RepLocContacts)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daContact As New OracleDataAdapter
        Dim dsContact As New DataSet
        Dim ConItem As New RepLocContacts
        Dim ContactList As New System.Collections.Generic.List(Of RepLocContacts)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            ConItem = New RepLocContacts
            ConItem.ErrMsg = "Session Expired"
            ContactList.Add(ConItem)
            Return ContactList
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  effective_date desc,termination_date desc   ", sortExp)


        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        Try
            con.Open()

            Dim RepLocContactQry As String = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                         " SELECT " &
                                                  " con.con_typ_id " &
                                                  " , con.effective_date  " &
                                                  " , con.termination_date " &
                                                  " , ct.con_typ_code ConTypCode" &
                                                  " , con.con_id " &
                                                  " , p.fid_ssn FIDSSN" &
                                                  " , con.show_in_portal_flag  ShowPortFlg" &
                                                  " , con.contact_pty_id " &
                                                  " , SUBSTR(pty_pkg.get_pty_name(con.contact_pty_id), 1, 40)	name	 " &
                                          " FROM " &
                                                 " contacts 	con " &
                                                 " JOIN contact_types	ct	ON (ct.con_typ_id = con.con_typ_id) " &
                                                 " JOIN parties	p	ON (p.pty_id = con.contact_pty_id) " &
                                         " WHERE " &
                                                 " con.rep_loc_id = " & replocid &
                                      " ) q  " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(RepLocContactQry, con)
            daContact.SelectCommand = cmd
            daContact.Fill(dsContact)

            If dsContact.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsContact.Tables(0).Rows
                    ConItem = New RepLocContacts
                    ConItem.ConTypID = dr("con_typ_id").ToString
                    ConItem.ConTypCode = dr("ConTypCode").ToString
                    ConItem.Effective_Date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                    If dr("termination_date").ToString = DBNull.Value.ToString Then
                        ConItem.Termination_date = DBNull.Value.ToString
                    Else
                        ConItem.Termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                    End If
                    ConItem.ContactPtyID = dr("contact_pty_id").ToString
                    ConItem.FIDSSN = dr("FIDSSN").ToString
                    ConItem.ConID = dr("con_id").ToString
                    ConItem.Name = dr("name").ToString
                    ConItem.ShowPortFlg = (dr("ShowPortFlg").ToString = "Y")
                    ConItem.RowCount = dr("rows_count").ToString
                    ConItem.ErrMsg = "SUCCESS"
                    ContactList.Add(ConItem)
                Next
            Else
                ConItem = New RepLocContacts
                ConItem.ErrMsg = "NORECORD"
                ContactList.Add(ConItem)
            End If

        Catch ex As Exception
            ConItem = New RepLocContacts
            ConItem.ErrMsg = ex.Message.Replace("""", "'")
            ContactList.Add(ConItem)
        Finally
            dsContact.Clear()
            daContact.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ContactList
    End Function

    Public Class RepLocContacts
        Private _Con_Typ_id As String
        Private _Con_Typ_Code As String
        Private _Con_ID As String
        Private _Con_Pty_id As String
        Private _show_portal_flag As Boolean
        Private _Name As String
        Private _Effective_Date As String
        Private _Termination_Date As String
        Private _Fid_SSN As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property ConTypID() As Int32
            Get
                Return Me._Con_Typ_id
            End Get
            Set(ByVal value As Int32)
                If Me._Con_Typ_id <> value Then
                    Me._Con_Typ_id = value
                End If
            End Set
        End Property

        Public Property ShowPortFlg() As Boolean
            Get
                Return Me._show_portal_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._show_portal_flag <> value Then
                    Me._show_portal_flag = value
                End If
            End Set
        End Property

        Public Property ConTypCode() As String
            Get
                Return Me._Con_Typ_Code
            End Get
            Set(ByVal value As String)
                If Me._Con_Typ_Code <> value Then
                    Me._Con_Typ_Code = value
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

        Public Property ContactPtyID() As String
            Get
                Return Me._Con_Pty_id
            End Get
            Set(ByVal value As String)
                If Me._Con_Pty_id <> value Then
                    Me._Con_Pty_id = value
                End If
            End Set
        End Property

        Public Property ConID() As String
            Get
                Return Me._Con_ID
            End Get
            Set(ByVal value As String)
                If Me._Con_ID <> value Then
                    Me._Con_ID = value
                End If
            End Set
        End Property

        Public Property Effective_Date() As String
            Get
                Return Me._Effective_Date
            End Get
            Set(ByVal value As String)
                If Me._Effective_Date <> value Then
                    Me._Effective_Date = value
                End If
            End Set
        End Property

        Public Property Termination_date() As String
            Get
                Return Me._Termination_Date
            End Get
            Set(ByVal value As String)
                If Me._Termination_Date <> value Then
                    Me._Termination_Date = value
                End If
            End Set
        End Property

        Public Property FIDSSN() As String
            Get
                Return Me._Fid_SSN
            End Get
            Set(ByVal value As String)
                If Me._Fid_SSN <> value Then
                    Me._Fid_SSN = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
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
    Public Shared Function GetContactTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                        "   con_typ_id " &
                        " , con_typ_code " &
                " FROM " &
                        "   contact_types   " &
                 " ORDER BY " &
                        "  con_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daConTypes As New OracleDataAdapter(cmd)
        Dim dtConTypes As New DataTable()

        Try
            con.Open()
            daConTypes.Fill(dtConTypes)
            For Each dtRow As DataRow In dtConTypes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("con_typ_id").ToString()
                itemData.Text = dtRow("con_typ_code").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtConTypes.Dispose()
            daConTypes.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCount(ByVal ssn As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim result As String = "SUCCESS"
        Dim l_count As String = ""
        Dim query As String
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            con.Open()
            query = " SELECT " &
                                " count (*) " &
                            " FROM " &
                                " parties pty " &
                            " WHERE " &
                            " pty.fid_ssn = '" & ssn & "'"
            cmd = New OracleCommand(query, con)
            l_count = cmd.ExecuteScalar
            result = "SUCCESS|" + l_count
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSSN(ByVal ssn As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        Dim query As String
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            con.Open()
            query = " SELECT " &
                           " pty.pty_id " &
                           " , pty_pkg.get_pty_name(pty.pty_id)	  PtyName " &
                       " FROM " &
                           " parties pty " &
                       " WHERE " &
                       " pty.fid_ssn = '" & ssn & "'"

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("PtyName").ToString + "|" + dr("pty_id").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpContactInfo(ByVal ConID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanContactInfo)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daContactInfo As New OracleDataAdapter
        Dim dsContactInfo As New DataSet
        Dim ConInfoItem As New PlanContactInfo
        Dim ContactInfoList As New System.Collections.Generic.List(Of PlanContactInfo)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            ConInfoItem = New PlanContactInfo
            ConInfoItem.ErrMsg = "Session Expired"
            ContactInfoList.Add(ConInfoItem)
            Return ContactInfoList
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  TO_CHAR(NVL(termination_date, '01-JAN-1900') ,'RRRRMMDD') || InfoTypCode ||TO_CHAR(effective_date , 'RRRRMMDD')", sortExp)


        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If


        Try
            con.Open()

            Dim RepLocConInfoQry As String = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                         " SELECT " &
                                                  "  ci.con_inf_id " &
                                                  " , cc.con_id " &
                                                  " , cc.con_con_id " &
                                                  " , cit.inf_typ_code InfoTypCode" &
                                                  " , ci.info " &
                                                  " , ci.effective_date     effective_date " &
                                                  " , ci.termination_date   termination_date " &
                                                  " , ci.qualifier " &
                                                  " , ci.notes " &
                                          " FROM " &
                                                 " contact_contact_info        	cc " &
                                                 " JOIN contact_info	       	ci       ON (ci.con_inf_id = cc.con_inf_id)" &
                                                 " JOIN contact_info_types	    cit      ON (cit.inf_typ_id = ci.inf_typ_id ) " &
                                         " WHERE " &
                                                 " cc.con_id = " & ConID &
                                      " ) q  " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(RepLocConInfoQry, con)
            daContactInfo.SelectCommand = cmd
            daContactInfo.Fill(dsContactInfo)

            If dsContactInfo.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsContactInfo.Tables(0).Rows
                    ConInfoItem = New PlanContactInfo
                    ConInfoItem.ConConID = dr("con_con_id").ToString
                    ConInfoItem.ConInfID = dr("con_inf_id").ToString
                    ConInfoItem.InfoTypCode = dr("InfoTypCode").ToString
                    ConInfoItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")

                    If dr("termination_date").ToString <> "" Then
                        ConInfoItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                    Else
                        ConInfoItem.termination_date = ""
                    End If

                    ConInfoItem.Info = dr("info").ToString
                    ConInfoItem.ConID = dr("con_id").ToString
                    ConInfoItem.Notes = dr("notes").ToString
                    ConInfoItem.Qualifier = dr("qualifier").ToString
                    ConInfoItem.RowCount = dr("rows_count").ToString
                    ConInfoItem.ErrMsg = "SUCCESS"
                    ContactInfoList.Add(ConInfoItem)
                Next
            Else
                ConInfoItem = New PlanContactInfo
                ConInfoItem.ErrMsg = "NORECORD"
                ContactInfoList.Add(ConInfoItem)
            End If

        Catch ex As Exception
            ConInfoItem = New PlanContactInfo
            ConInfoItem.ErrMsg = ex.Message.Replace("""", "'")
            ContactInfoList.Add(ConInfoItem)
        Finally
            dsContactInfo.Clear()
            daContactInfo.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ContactInfoList
    End Function

    Public Class PlanContactInfo
        Private _Con_con_ID As Int32
        Private _Con_inf_id As String
        Private _inf_typ_code As String
        Private _Con_ID As String
        Private _info As String
        Private _notes As String
        Private _Effective_Date As String
        Private _Termination_Date As String
        Private _qualifier As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property ConConID() As Int32
            Get
                Return Me._Con_con_ID
            End Get
            Set(ByVal value As Int32)
                If Me._Con_con_ID <> value Then
                    Me._Con_con_ID = value
                End If
            End Set
        End Property

        Public Property ConInfID() As Int32
            Get
                Return Me._Con_inf_id
            End Get
            Set(ByVal value As Int32)
                If Me._Con_inf_id <> value Then
                    Me._Con_inf_id = value
                End If
            End Set
        End Property

        Public Property InfoTypCode() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
                End If
            End Set
        End Property

        Public Property Info() As String
            Get
                Return Me._info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
                End If
            End Set
        End Property

        Public Property Notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property ConID() As String
            Get
                Return Me._Con_ID
            End Get
            Set(ByVal value As String)
                If Me._Con_ID <> value Then
                    Me._Con_ID = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._Effective_Date
            End Get
            Set(ByVal value As String)
                If Me._Effective_Date <> value Then
                    Me._Effective_Date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._Termination_Date
            End Get
            Set(ByVal value As String)
                If Me._Termination_Date <> value Then
                    Me._Termination_Date = value
                End If
            End Set
        End Property

        Public Property Qualifier() As String
            Get
                Return Me._qualifier
            End Get
            Set(ByVal value As String)
                If Me._qualifier <> value Then
                    Me._qualifier = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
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
    Public Shared Function insert_update_delete_plan_contacts(ByVal replocid As String, ByVal con_pty_Id As String, ByVal con_typ_id As String, ByVal ConId As String, ByVal EffDate As String, ByVal TermDate As String, ByVal mode As String, ByVal PortFlag As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, PLN_ID As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanContactQry As String = ""
        Dim l_Message As String = ""
        Dim CON_ID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Message = "Session Expired"
            Return l_Message
        End If
        Try

            con.Open()
            PlanContactQry = " BEGIN " &
                                      " IF  :P_MODE = 'INSERT' THEN " &
                                          " INSERT INTO  " &
                                                   " contacts " &
                                                   " ( " &
                                                   " con_typ_id " &
                                                   " , contact_pty_id " &
                                                   " , effective_date " &
                                                   " , termination_date " &
                                                   " , rep_loc_id  " &
                                                   " , show_in_portal_flag" &
                                                   " ) " &
                                      "  VALUES " &
                                                   " ( " &
                                                   "   :P_CON_TYP_ID " &
                                                   " , :P_CONTACT_PTY_ID " &
                                                   " , :P_EFFECTIVE_DATE " &
                                                   " , :P_TERMINATION_DATE " &
                                                   " , :P_REP_LOC_ID " &
                                                   " , :P_SHOW_IN_PORTAL_FLAG " &
                                                   " ) " &
                                      " RETURNING  " &
                                                    " CON_ID " &
                                                    " INTO " &
                                                                " :P_CON_ID ; " &
                                     " ELSIF :P_MODE = 'UPDATE' THEN " &
                                          " UPDATE " &
                                                    " contacts " &
                                          " SET " &
                                               "  effective_date   = :P_EFFECTIVE_DATE " &
                                               " , termination_date = :P_TERMINATION_DATE " &
                                              " , show_in_portal_flag = :P_SHOW_IN_PORTAL_FLAG " &
                                      " WHERE " &
                                            " con_id = :P_CON_ID ; " &
                                     " ELSIF :P_MODE = 'DELETE' THEN " &
                                                 " DELETE FROM contacts WHERE con_id = :P_CON_ID ; " &
                                     " END IF; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                    " EXCEPTION " &
                                              " WHEN OTHERS THEN " &
                                              " :P_MESSAGE := SQLERRM  ; " &
                                              " ROLLBACK; " &
                                    " END; "
            cmd = New OracleCommand(PlanContactQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(replocid = "", DBNull.Value, replocid)
            cmd.Parameters.Add("P_CONTACT_PTY_ID", OracleType.Number, 10).Value = IIf(con_pty_Id = "", DBNull.Value, con_pty_Id)
            cmd.Parameters.Add("P_CON_TYP_ID", OracleType.Number, 10).Value = IIf(con_typ_id = "", DBNull.Value, con_typ_id)

            If EffDate = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = CDate(EffDate)
            End If

            If TermDate = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = CDate(TermDate)
            End If


            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cmd.Parameters.Add("P_SHOW_IN_PORTAL_FLAG", OracleType.VarChar, 1).Value = PortFlag


            CON_ID = New OracleParameter("P_CON_ID", OracleType.Number, 10)
            CON_ID.Direction = Data.ParameterDirection.InputOutput

            If ConId = "" Then
                CON_ID.Value = DBNull.Value
            Else
                CON_ID.Value = ConId
            End If

            cmd.Parameters.Add(CON_ID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode = "DELETE" Then
                    l_Message = "SUCCESS" + "|" + ""
                Else
                    l_Message = "SUCCESS" + "|" + CON_ID.Value.ToString
                End If
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetContactInfo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Contact_ptyId").ToString <> "" Then

            query = " SELECT " &
                             " cit.inf_typ_code " &
                             " , ci.con_inf_id " &
                             " , ci.info " &
                             " , ci.effective_date   effective_date " &
                             " , ci.termination_date termination_date" &
                             " , ci.qualifier" &
                             " , ci.notes " &
                      " FROM " &
                             "  contact_info ci " &
                             "  JOIN contact_info_types  cit ON (cit.inf_typ_id = ci.inf_typ_id) " &
                     " WHERE " &
                             " ci.pty_id =" & context("Contact_ptyId") &
                  " ORDER BY " &
                             "  ci.effective_date desc " &
                             " , ci.termination_date desc"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daContactInfo As New OracleDataAdapter(cmd)
            Dim dtContactInfo As New DataTable()

            Try
                con.Open()
                daContactInfo.Fill(dtContactInfo)
                For Each dtRow As DataRow In dtContactInfo.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("inf_typ_code").ToString()
                    itemData.Value = dtRow("con_inf_id").ToString()
                    itemData.Attributes("info") = dtRow("info").ToString()

                    If dtRow("effective_date").ToString() = "" Then
                        itemData.Attributes("effective_date") = ""
                    Else
                        itemData.Attributes("effective_date") = Format(Convert.ToDateTime(dtRow("effective_date")), "dd-MMM-yy")
                    End If

                    If dtRow("termination_date").ToString() = "" Then
                        itemData.Attributes("termination_date") = ""
                    Else
                        itemData.Attributes("termination_date") = Format(Convert.ToDateTime(dtRow("termination_date").ToString()), "dd-MMM-yy")
                    End If

                    itemData.Attributes("qualifier") = dtRow("qualifier").ToString()
                    itemData.Attributes("notes") = dtRow("notes").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtContactInfo.Dispose()
                daContactInfo.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function insert_update_delete_plan_contact_info(ByVal ConId As String, ByVal con_info_Id As String, ByVal con_con_id As String, ByVal mode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, cont_cont_id As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanContactInfoQry As String = ""
        Dim l_Message As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Message = "Session Expired"
        End If

        Try

            con.Open()
            PlanContactInfoQry = " BEGIN " &
                                      " IF  :P_MODE = 'INSERT' THEN " &
                                          " INSERT INTO  " &
                                                   " contact_contact_info " &
                                                   " ( " &
                                                   " con_inf_id " &
                                                   " , con_id " &
                                                   " ) " &
                                      "  VALUES " &
                                                   " ( " &
                                                   "   :P_CON_INF_ID " &
                                                   " , :P_CON_ID " &
                                                   " ) " &
                                      " RETURNING  " &
                                                    " con_con_id " &
                                                    " INTO " &
                                                                " :P_CON_CON_ID ; " &
                                     " ELSIF :P_MODE = 'DELETE' THEN " &
                                                 " DELETE FROM contact_contact_info WHERE con_con_id = :P_CON_CON_ID ; " &
                                     " END IF; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                    " EXCEPTION " &
                                              " WHEN OTHERS THEN " &
                                              " :P_MESSAGE := SQLERRM  ; " &
                                              " ROLLBACK; " &
                                    " END; "
            cmd = New OracleCommand(PlanContactInfoQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CON_ID", OracleType.Number, 10).Value = IIf(ConId = "", DBNull.Value, ConId)
            cmd.Parameters.Add("P_CON_INF_ID", OracleType.Number, 10).Value = IIf(con_info_Id = "", DBNull.Value, con_info_Id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cont_cont_id = New OracleParameter("P_CON_CON_ID", OracleType.Number, 10)
            cont_cont_id.Direction = Data.ParameterDirection.InputOutput

            If con_con_id = "" Then
                cont_cont_id.Value = DBNull.Value
            Else
                cont_cont_id.Value = con_con_id
            End If

            cmd.Parameters.Add(cont_cont_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + cont_cont_id.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    '' Customer Service Tab

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpCustService(ByVal grpid As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GroupCustomerServices)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCustService As New OracleDataAdapter
        Dim dsCustService As New DataSet
        Dim GrpCustItem As New GroupCustomerServices
        Dim GrpCustList As New System.Collections.Generic.List(Of GroupCustomerServices)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpCustItem = New GroupCustomerServices
            GrpCustItem.ErrMsg = "Session Expired"
            GrpCustList.Add(GrpCustItem)
            Return GrpCustList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  call_time desc   ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "call_time" Or expression.FieldName = "resolved_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
                If expression.FieldName = "call_time" Then
                    expression.FieldName = "TRUNC(call_time)"
                End If
            End If
            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        Try
            con.Open()
            Dim GrpCustServQry As String = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                         " SELECT " &
                                                        " csct.cst_call_typ_code " &
                                                        " , csc.called_by " &
                                                        " , csc.contact_info " &
                                                        " , csc.cs_rep_comment " &
                                                        " , csc.call_time " &
                                                        " , csc.cst_source " &
                                                        " , csc.cst_status " &
                                                        " , csou.username cs_username " &
                                                        " , rou.username resolved_username " &
                                                        " , csc.resolved_date " &
                                                        " , csc.resolver_comment " &
                                                        " , csc.cst_call_id " &
                                                        " , csc.cst_call_typ_id " &
                                                        " , csc.cs_org_usr_id " &
                                                        " , csc.resolv_org_usr_id " &
                                                        " , csc.grp_id " &
                                        " FROM " &
                                                        " customer_service_calls           csc " &
                                                        " JOIN cust_service_call_types     csct        ON         ( csct.cst_call_typ_id = csc.cst_call_typ_id ) " &
                                                        " JOIN organization_users          csou       ON         ( csou.org_usr_id = csc.cs_org_usr_id ) " &
                                                        " LEFT JOIN organization_users     rou         ON         ( rou.org_usr_id = csc.resolv_org_usr_id ) " &
                                        " WHERE " &
                                                          " csc.grp_id =  " & grpid &
                                                         " ) q " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(GrpCustServQry, con)
            daCustService.SelectCommand = cmd
            daCustService.Fill(dsCustService)

            If dsCustService.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsCustService.Tables(0).Rows
                    GrpCustItem = New GroupCustomerServices
                    GrpCustItem.cst_call_typ_code = dr("cst_call_typ_code").ToString
                    GrpCustItem.called_by = dr("called_by").ToString
                    GrpCustItem.contact_info = dr("contact_info").ToString
                    If dr("cs_rep_comment").ToString <> "" Then
                        GrpCustItem.cs_rep_comment = dr("cs_rep_comment").ToString
                    Else
                        GrpCustItem.cs_rep_comment = ""
                    End If

                    If Not dr("call_time") Is DBNull.Value Then
                        GrpCustItem.call_time = Format(dr("call_time"), "MM-dd-yyyy hh:mm:ss tt").ToString
                    Else
                        GrpCustItem.call_time = ""
                    End If
                    GrpCustItem.cst_source = dr("cst_source").ToString
                    GrpCustItem.cst_status = dr("cst_status").ToString
                    GrpCustItem.cs_username = dr("cs_username").ToString
                    GrpCustItem.resolved_username = dr("resolved_username").ToString
                    If Not dr("resolved_date") Is DBNull.Value Then
                        GrpCustItem.resolved_date = Format(dr("resolved_date"), "MM-dd-yyyy").ToString
                    Else
                        GrpCustItem.resolved_date = ""
                    End If
                    GrpCustItem.resolver_comment = dr("resolver_comment").ToString
                    GrpCustItem.cst_call_id = dr("cst_call_id").ToString
                    GrpCustItem.cs_org_usr_id = dr("cs_org_usr_id").ToString
                    GrpCustItem.resolv_org_usr_id = dr("resolv_org_usr_id").ToString
                    GrpCustItem.grp_id = dr("grp_id")
                    GrpCustItem.ErrMsg = "SUCCESS"
                    GrpCustList.Add(GrpCustItem)
                Next
            Else
                GrpCustItem = New GroupCustomerServices
                GrpCustItem.ErrMsg = "NORECORD"
                GrpCustList.Add(GrpCustItem)
            End If

        Catch ex As Exception
            GrpCustItem = New GroupCustomerServices
            GrpCustItem.ErrMsg = ex.Message.Replace("""", "'")
            GrpCustList.Add(GrpCustItem)
        Finally
            dsCustService.Clear()
            daCustService.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return GrpCustList
    End Function

    Public Class GroupCustomerServices
        Private _cst_call_typ_code As String
        Private _called_by As String
        Private _contact_info As String
        Private _cs_rep_comment As String
        Private _call_time As String
        Private _cst_source As String
        Private _cst_status As String
        Private _cs_username As String
        Private _resolved_username As String
        Private _resolved_date As String
        Private _resolver_comment As String
        Private _cst_call_id As String
        Private _cst_call_typ_id As String
        Private _cs_org_usr_id As String
        Private _resolv_org_usr_id As String
        Private _grp_id As Int32
        Private _errMsg As String

        Public Property cst_call_typ_code() As String
            Get
                Return Me._cst_call_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cst_call_typ_code <> value Then
                    Me._cst_call_typ_code = value
                End If
            End Set
        End Property

        Public Property called_by() As String
            Get
                Return Me._called_by
            End Get
            Set(ByVal value As String)
                If Me._called_by <> value Then
                    Me._called_by = value
                End If
            End Set
        End Property

        Public Property contact_info() As String
            Get
                Return Me._contact_info
            End Get
            Set(ByVal value As String)
                If Me._contact_info <> value Then
                    Me._contact_info = value
                End If
            End Set
        End Property

        Public Property cs_rep_comment() As String
            Get
                Return Me._cs_rep_comment
            End Get
            Set(ByVal value As String)
                If Me._cs_rep_comment <> value Then
                    Me._cs_rep_comment = value
                End If
            End Set
        End Property

        Public Property call_time() As String
            Get
                Return Me._call_time
            End Get
            Set(ByVal value As String)
                If Me._call_time <> value Then
                    Me._call_time = value
                End If
            End Set
        End Property

        Public Property cst_source() As String
            Get
                Return Me._cst_source
            End Get
            Set(ByVal value As String)
                If Me._cst_source <> value Then
                    Me._cst_source = value
                End If
            End Set
        End Property

        Public Property cst_status() As String
            Get
                Return Me._cst_status
            End Get
            Set(ByVal value As String)
                If Me._cst_status <> value Then
                    Me._cst_status = value
                End If
            End Set
        End Property

        Public Property cs_username() As String
            Get
                Return Me._cs_username
            End Get
            Set(ByVal value As String)
                If Me._cs_username <> value Then
                    Me._cs_username = value
                End If
            End Set
        End Property

        Public Property resolved_username() As String
            Get
                Return Me._resolved_username
            End Get
            Set(ByVal value As String)
                If Me._resolved_username <> value Then
                    Me._resolved_username = value
                End If
            End Set
        End Property

        Public Property resolved_date() As String
            Get
                Return Me._resolved_date
            End Get
            Set(ByVal value As String)
                If Me._resolved_date <> value Then
                    Me._resolved_date = value
                End If
            End Set
        End Property

        Public Property resolver_comment() As String
            Get
                Return Me._resolver_comment
            End Get
            Set(ByVal value As String)
                If Me._resolver_comment <> value Then
                    Me._resolver_comment = value
                End If
            End Set
        End Property

        Public Property cst_call_id() As String
            Get
                Return Me._cst_call_id
            End Get
            Set(ByVal value As String)
                If Me._cst_call_id <> value Then
                    Me._cst_call_id = value
                End If
            End Set
        End Property

        Public Property cst_call_typ_id() As String
            Get
                Return Me._cst_call_typ_id
            End Get
            Set(ByVal value As String)
                If Me._cst_call_typ_id <> value Then
                    Me._cst_call_typ_id = value
                End If
            End Set
        End Property

        Public Property cs_org_usr_id() As String
            Get
                Return Me._cs_org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._cs_org_usr_id <> value Then
                    Me._cs_org_usr_id = value
                End If
            End Set
        End Property

        Public Property resolv_org_usr_id() As String
            Get
                Return Me._resolv_org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._resolv_org_usr_id <> value Then
                    Me._resolv_org_usr_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As Int32
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpProvidedService(ByVal grpid As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GroupProvidedServices)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daProvService As New OracleDataAdapter
        Dim dsProvService As New DataSet
        Dim GrpProvServItem As New GroupProvidedServices
        Dim GrpProvServList As New System.Collections.Generic.List(Of GroupProvidedServices)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpProvServItem = New GroupProvidedServices
            GrpProvServItem.ErrMsg = "Session Expired"
            GrpProvServList.Add(GrpProvServItem)
            Return GrpProvServList
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  termination_date desc , adm_serv_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If


        Try
            con.Open()

            Dim GrpProvServQry As String = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                         " SELECT " &
                                                        " gas.effective_date  effective_date" &
                                                        " , gas.termination_date termination_date" &
                                                        " , gas.memo " &
                                                        " , gas.grp_adm_serv_id " &
                                                        " , gas.adm_serv_id " &
                                                        " , ads.adm_serv_code  adm_serv_code" &
                                                        " , ads.description " &
                                                        " , gas.grp_id " &
                                        " FROM " &
                                                        " group_admin_services	gas " &
                                                        " JOIN admin_services	ads	ON (ads.adm_serv_id = gas.adm_serv_id) " &
                                        " WHERE " &
                                                        " gas.grp_id =  " & grpid &
                                                        " ) q " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(GrpProvServQry, con)
            daProvService.SelectCommand = cmd
            daProvService.Fill(dsProvService)

            If dsProvService.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsProvService.Tables(0).Rows
                    GrpProvServItem = New GroupProvidedServices
                    GrpProvServItem.grp_adm_serv_id = dr("grp_adm_serv_id").ToString
                    GrpProvServItem.adm_serv_code = dr("adm_serv_code").ToString
                    GrpProvServItem.adm_serv_id = dr("adm_serv_id").ToString
                    GrpProvServItem.description = dr("description").ToString
                    If dr("memo").ToString <> "" Then
                        GrpProvServItem.memo = dr("memo").ToString
                    Else
                        GrpProvServItem.memo = " "
                    End If
                    If dr("effective_date").ToString <> "" Then
                        GrpProvServItem.effective_date = Format(dr("effective_date"), "MM-dd-yyyy")
                    End If
                    If dr("termination_date").ToString <> "" Then
                        GrpProvServItem.termination_date = Format(dr("termination_date"), "MM-dd-yyyy")
                    Else
                        GrpProvServItem.termination_date = " "
                    End If
                    GrpProvServItem.grp_id = dr("grp_id")
                    GrpProvServItem.ErrMsg = "SUCCESS"
                    GrpProvServList.Add(GrpProvServItem)
                Next
            Else
                GrpProvServItem = New GroupProvidedServices
                GrpProvServItem.ErrMsg = "NORECORD"
                GrpProvServList.Add(GrpProvServItem)
            End If

        Catch ex As Exception
            GrpProvServItem = New GroupProvidedServices
            GrpProvServItem.ErrMsg = ex.Message.Replace("""", "'")
            GrpProvServList.Add(GrpProvServItem)
        Finally
            dsProvService.Clear()
            daProvService.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GrpProvServList

    End Function

    Public Class GroupProvidedServices
        Private _memo As String
        Private _grp_adm_serv_id As String
        Private _adm_serv_id As String
        Private _adm_serv_code As String
        Private _description As String
        Private _effective_date As String
        Private _termination_date As String
        Private _grp_id As Int32
        Private _errMsg As String

        Public Property grp_adm_serv_id() As String
            Get
                Return Me._grp_adm_serv_id
            End Get
            Set(ByVal value As String)
                If Me._grp_adm_serv_id <> value Then
                    Me._grp_adm_serv_id = value
                End If
            End Set
        End Property

        Public Property adm_serv_id() As String
            Get
                Return Me._adm_serv_id
            End Get
            Set(ByVal value As String)
                If Me._adm_serv_id <> value Then
                    Me._adm_serv_id = value
                End If
            End Set
        End Property

        Public Property adm_serv_code() As String
            Get
                Return Me._adm_serv_code
            End Get
            Set(ByVal value As String)
                If Me._adm_serv_code <> value Then
                    Me._adm_serv_code = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property grp_id() As Int32
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class
    'Changed by Roselin Monica J on 10-May-2021 Removed where condition to display all admin services.'
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdminServ(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                             "   ads.adm_serv_id " &
                             " , ads.adm_serv_code " &
                             " , ads.description " &
                " FROM " &
                            " admin_services ads " &
                " ORDER BY " &
                            " ads.adm_serv_code"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAdmService As New OracleDataAdapter(cmd)
        Dim dtAdmService As New DataTable()

        Try
            con.Open()
            daAdmService.Fill(dtAdmService)
            For Each dtRow As DataRow In dtAdmService.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("adm_serv_id").ToString()
                itemData.Text = dtRow("adm_serv_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtAdmService.Dispose()
            daAdmService.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpPortalLink(ByVal grpid As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GroupPortalLinks)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daGrpPortLink As New OracleDataAdapter
        Dim dsGrpPortLink As New DataSet
        Dim GrpPortLinkItem As New GroupPortalLinks
        Dim GrpPortLink As New System.Collections.Generic.List(Of GroupPortalLinks)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpPortLinkItem = New GroupPortalLinks
            GrpPortLinkItem.ErrMsg = "Session Expired"
            GrpPortLink.Add(GrpPortLinkItem)
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  website ", sortExp)


        For Each expression As GridFilterExpression In filterExplist
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If


        Try
            con.Open()

            Dim PortLnkquery As String = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                         " SELECT " &
                                                        " port_other_link_id " &
                                                        " , website " &
                                                        " , description " &
                                                        " , display_link_desc " &
                                                        " , grp_id " &
                                          " FROM " &
                                                        " portal_other_links pol" &
                                          " WHERE " &
                                                          " pol.grp_id =  " & grpid &
                                                         " ) q " & l_FilterExpresn & ")"

            cmd = New OracleCommand(PortLnkquery, con)
            daGrpPortLink.SelectCommand = cmd
            daGrpPortLink.Fill(dsGrpPortLink)

            If dsGrpPortLink.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsGrpPortLink.Tables(0).Rows
                    GrpPortLinkItem = New GroupPortalLinks
                    GrpPortLinkItem.port_other_link_id = dr("port_other_link_id").ToString
                    GrpPortLinkItem.website = dr("website").ToString
                    GrpPortLinkItem.description = dr("description").ToString
                    GrpPortLinkItem.display_link_desc = dr("display_link_desc").ToString
                    If dr("display_link_desc").ToString <> "" Then
                        GrpPortLinkItem.display_link_desc = dr("display_link_desc").ToString
                    Else
                        GrpPortLinkItem.display_link_desc = Nothing
                    End If
                    GrpPortLinkItem.grp_id = dr("grp_id")
                    GrpPortLinkItem.ErrMsg = "SUCCESS"
                    GrpPortLink.Add(GrpPortLinkItem)
                Next
            Else
                GrpPortLinkItem = New GroupPortalLinks
                GrpPortLinkItem.ErrMsg = "NORECORD"
                GrpPortLink.Add(GrpPortLinkItem)
            End If

        Catch ex As Exception
            GrpPortLinkItem = New GroupPortalLinks
            GrpPortLinkItem.ErrMsg = ex.Message.Replace("""", "'")
            GrpPortLink.Add(GrpPortLinkItem)
        Finally
            dsGrpPortLink.Clear()
            daGrpPortLink.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GrpPortLink
    End Function

    Public Class GroupPortalLinks
        Private _website As String
        Private _description As String
        Private _port_other_link_id As String
        Private _grp_id As Int32
        Private _errMsg As String
        Private _display_link_desc As String

        Public Property website() As String
            Get
                Return Me._website
            End Get
            Set(ByVal value As String)
                If Me._website <> value Then
                    Me._website = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property port_other_link_id() As String
            Get
                Return Me._port_other_link_id
            End Get
            Set(ByVal value As String)
                If Me._port_other_link_id <> value Then
                    Me._port_other_link_id = value
                End If
            End Set
        End Property
        Public Property display_link_desc() As String
            Get
                Return Me._display_link_desc
            End Get
            Set(ByVal value As String)
                If Me._display_link_desc <> value Then
                    Me._display_link_desc = value
                End If
            End Set
        End Property
        Public Property grp_id() As Int32
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    'Changed by Roselin Monica J on 10-May-2021 Changed the query to check the overlapping service.'
    <WebMethod(EnableSession:=True)>
    Public Shared Function insert_update_delete_provided_service(ByVal AdmServXml As String, ByVal grp_Id As String, ByVal GrpAdmServId As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, cont_cont_id As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Message = "Session Expired"
            Return l_Message
        End If

        Try

            con.Open()
            Dim GrpProvServQry As String = " DECLARE " &
                                               " l_count NUMBER;" &
                                               " l_adm_serv_code VARCHAR2(60);" &
                                           " BEGIN " &
                                               " FOR rec IN " &
                                               " ( " &
                                               " SELECT " &
                                               " TRIM(EXTRACTVALUE(VALUE(X),   '/AdmServ/EffectiveDate' )) effective_date" &
                                               ", TRIM(EXTRACTVALUE(VALUE(X), '/AdmServ/AdmServId' )) adm_serv_id " &
                                               ", TRIM(EXTRACTVALUE(VALUE(X), '/AdmServ/TerminationDate')) termination_date " &
                                               ", TRIM(EXTRACTVALUE(VALUE(X), '/AdmServ/Memo'))                         memo" &
                                               " , TRIM(EXTRACTVALUE(VALUE(X), '/AdmServ/GrpAdmServId'))             grp_adm_serv_id" &
                                               ", TRIM(EXTRACTVALUE(VALUE(X), '/AdmServ/Mode'))                     Prov_mode" &
                                               " FROM " &
                                                    " TABLE( XMLSEQUENCE ( XMLTYPE(:P_PROV_SERV_XML). extract ('/Groups/AdmServ')))  X  " &
                                               " ) " &
                                               " LOOP " &
                                                "IF rec.Prov_mode IN ('INSERT', 'UPDATE') THEN" &
                                                " BEGIN " &
                                                        " SELECT " &
                                                            " count(*) " &
                                                            ", ass.adm_serv_code " &
                                                        " INTO " &
                                                            " l_count " &
                                                            ", l_adm_serv_code " &
                                                        " FROM " &
                                                            " group_admin_services   gas " &
                                                            " JOIN admin_services    ass     ON (gas.adm_serv_id = ass.adm_serv_id)" &
                                                        " WHERE " &
                                                            " gas.grp_id = :P_GRP_ID " &
                                                            " AND gas.adm_serv_id = rec.adm_serv_id " &
                                                            " AND (" &
                                                                "(rec.Prov_mode = 'UPDATE' AND gas.grp_adm_serv_id <> rec.grp_adm_serv_id) " &
                                                                "OR " &
                                                                "rec.Prov_mode = 'INSERT' " &
                                                            ")" &
                                                            " AND ( " &
                                                                    " rec.effective_date BETWEEN gas.effective_date AND NVL(gas.termination_date, SYSDATE) " &
                                                                    " OR " &
                                                                    " NVL(rec.termination_date, SYSDATE) BETWEEN gas.effective_date AND NVL(gas.termination_date, SYSDATE) " &
                                                                    " OR " &
                                                                    " gas.effective_date BETWEEN rec.effective_date AND NVL(rec.termination_date, SYSDATE )" &
                                                                    " OR " &
                                                                    "NVL(gas.termination_date, SYSDATE) BETWEEN rec.effective_date  AND NVL(rec.termination_date, SYSDATE)" &
                                                                " ) " &
                                                        " GROUP BY " &
                                                            " ass.adm_serv_code; " &
                                                        " EXCEPTION " &
                                                            " WHEN NO_DATA_FOUND THEN" &
                                                            " l_count := 0 ;" &
                                                        " END ;" &
                                                " END IF;" &
                                                " IF l_count > 0 THEN " &
                                                    " :P_MESSAGE := l_adm_serv_code || ' service is overlapping.'; " &
                                                    " RETURN; " &
                                                " END IF ; " &
                                                " IF  rec.Prov_mode = 'INSERT' THEN " &
                                                    " INSERT INTO  " &
                                                        " group_admin_services " &
                                                            " ( " &
                                                                " effective_date " &
                                                                " , termination_date " &
                                                                " , memo  " &
                                                                " , grp_id  " &
                                                                " , adm_serv_id " &
                                                            " ) " &
                                                    "  VALUES " &
                                                           " ( " &
                                                                " rec.effective_date " &
                                                                " , rec.termination_date " &
                                                                " , rec.memo  " &
                                                                " , :P_GRP_ID  " &
                                                                " , rec.adm_serv_id " &
                                                            " ) ; " &
                                                " ELSIF rec.Prov_mode = 'UPDATE' THEN " &
                                                       "  UPDATE  " &
                                                                 " group_admin_services " &
                                                         "  SET  " &
                                                               " effective_date = rec.effective_date " &
                                                               "   , termination_date = rec.termination_date " &
                                                               "   , memo = rec.memo " &
                                                         " WHERE " &
                                                                  "   grp_adm_serv_id = rec.grp_adm_serv_id ; " &
                                                " ELSIF rec.Prov_mode = 'DELETE' THEN " &
                                                         " DELETE FROM group_admin_services WHERE grp_adm_serv_id =:P_GRP_ADM_SERV_ID ; " &
                                                   " END IF ; " &
                                               " END LOOP ;" &
                                               " :P_MESSAGE := 'SUCCESS'; " &
                                               " EXCEPTION " &
                                               " WHEN OTHERS THEN " &
                                               " :P_MESSAGE := SQLERRM  ; " &
                                               " ROLLBACK; " &
                                               " END; "
            cmd = New OracleCommand(GrpProvServQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grp_Id = "", DBNull.Value, grp_Id)
            cmd.Parameters.Add("P_PROV_SERV_XML", OracleType.Clob).Value = IIf(AdmServXml = "", DBNull.Value, AdmServXml)
            cmd.Parameters.Add("P_GRP_ADM_SERV_ID", OracleType.Number, 10).Value = IIf(GrpAdmServId = "", DBNull.Value, GrpAdmServId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_Message = ErrMsg.Value.ToString

        Catch ex As Exception
            l_Message = ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function insert_update_delete_PortalLinks(ByVal website As String, ByVal desc As String, ByVal display_link_desc As String, ByVal GrpId As String, ByVal port_oth_lnk_id As String, ByVal mode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, Port_other_link_id As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim GrpPortLinkQry As String = ""
        Dim l_Message As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Message = "Session Expired"
        End If

        Try

            con.Open()
            GrpPortLinkQry = " BEGIN " &
                                         " IF :P_MODE = 'INSERT' THEN " &
                                                 " INSERT INTO portal_other_links( " &
                                                       " website " &
                                                       " , description " &
                                                       " , display_link_desc " &
                                                       " , grp_id ) " &
                                          " VALUES( " &
                                                       " :P_WEBSITE " &
                                                       " , :P_DESCRIPTION " &
                                                       " , :P_DISPLAY_LINK_DESC " &
                                                       " , :P_GRP_ID " &
                                                       " ) " &
                                          " RETURNING " &
                                                " port_other_link_id " &
                                          " INTO " &
                                               " :P_PORT_OTHER_LINK_ID ; " &
                                 " ELSIF :P_MODE = 'UPDATE' THEN " &
                                            " UPDATE  " &
                                                     " portal_other_links " &
                                          " SET " &
                                                   " website = :P_WEBSITE " &
                                                   " , description = :P_DESCRIPTION " &
                                                   " , display_link_desc = :P_DISPLAY_LINK_DESC " &
                                          " WHERE " &
                                                 " port_other_link_id = :P_PORT_OTHER_LINK_ID ; " &
                               " ELSIF :P_MODE = 'DELETE' THEN " &
                                                 " DELETE FROM portal_other_links WHERE port_other_link_id = :P_PORT_OTHER_LINK_ID  ; " &
                                         " END IF ; " &
                                                 " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                         " WHEN OTHERS THEN " &
                                                  " :P_MESSAGE := SQLERRM ; " &
                                                  " ROLLBACK; " &
                                        " END ;	 "
            cmd = New OracleCommand(GrpPortLinkQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_WEBSITE", OracleType.VarChar, 2000).Value = IIf(website = "", DBNull.Value, website)
            cmd.Parameters.Add("P_DISPLAY_LINK_DESC", OracleType.VarChar, 2000).Value = IIf(display_link_desc = "", DBNull.Value, display_link_desc)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 500).Value = IIf(desc = "", DBNull.Value, desc)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpId = "", DBNull.Value, GrpId)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            Port_other_link_id = New OracleParameter("P_PORT_OTHER_LINK_ID", OracleType.Number, 10)
            Port_other_link_id.Direction = Data.ParameterDirection.InputOutput

            If port_oth_lnk_id = "" Then
                Port_other_link_id.Value = DBNull.Value
            Else
                Port_other_link_id.Value = port_oth_lnk_id
            End If

            cmd.Parameters.Add(Port_other_link_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode = "DELETE" Then
                    l_Message = "SUCCESS" + "|" + Nothing
                Else
                    l_Message = "SUCCESS" + "|" + Port_other_link_id.Value.ToString
                End If

            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpAltKeys(ByVal replocid As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GroupAltKeys)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daGrAltKeys As New OracleDataAdapter
        Dim dsGrpAltKeys As New DataSet
        Dim GrpAltKeyItem As New GroupAltKeys
        Dim GrpAltKeys As New System.Collections.Generic.List(Of GroupAltKeys)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpAltKeyItem = New GroupAltKeys
            GrpAltKeyItem.ErrMsg = "Session Expired"
            GrpAltKeys.Add(GrpAltKeyItem)
            Return GrpAltKeys
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, " effective_date desc, termination_date desc ", sortExp)


        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        Try
            con.Open()

            Dim PortLnkquery As String = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                        " SELECT " &
                                                         " oi.effective_date    effective_date  " &
                                                         " , oi.obj_val_id  " &
                                                         " , oi.obj_ins_id  " &
                                                         " , oi.termination_date    termination_date " &
                                                         " , oi.notes  " &
                                                         " , ov.obj_cls_value  " &
                                                         " , oc.name  " &
                                        " FROM " &
                                                         " object_class_instances	oi  " &
                                                         " JOIN object_class_values	ov	ON (ov.obj_val_id = oi.obj_val_id)  " &
                                                         " JOIN object_classifications	oc	ON (oc.obj_cls_id = ov.obj_cls_id)  " &
                                        " WHERE  " &
                                                         " oi.rep_loc_id = " & replocid &
                                                         " ) q  " & l_FilterExpresn.ToUpper & ")"


            cmd = New OracleCommand(PortLnkquery, con)
            daGrAltKeys.SelectCommand = cmd
            daGrAltKeys.Fill(dsGrpAltKeys)

            If dsGrpAltKeys.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsGrpAltKeys.Tables(0).Rows
                    GrpAltKeyItem = New GroupAltKeys
                    GrpAltKeyItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                    GrpAltKeyItem.obj_val_id = dr("obj_val_id").ToString
                    GrpAltKeyItem.obj_ins_id = dr("obj_ins_id").ToString
                    If dr("termination_date").ToString = "" Then
                        GrpAltKeyItem.termination_date = dr("termination_date").ToString
                    Else
                        GrpAltKeyItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                    End If
                    GrpAltKeyItem.notes = dr("notes").ToString
                    GrpAltKeyItem.obj_cls_value = dr("obj_cls_value").ToString
                    GrpAltKeyItem.name = dr("name").ToString
                    GrpAltKeyItem.ErrMsg = "SUCCESS"
                    GrpAltKeys.Add(GrpAltKeyItem)
                Next
            Else
                GrpAltKeyItem = New GroupAltKeys
                GrpAltKeyItem.ErrMsg = "NORECORD"
                GrpAltKeys.Add(GrpAltKeyItem)
            End If

        Catch ex As Exception
            GrpAltKeyItem = New GroupAltKeys
            GrpAltKeyItem.ErrMsg = ex.Message.Replace("""", "'")
            GrpAltKeys.Add(GrpAltKeyItem)
        Finally
            dsGrpAltKeys.Clear()
            daGrAltKeys.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GrpAltKeys
    End Function

    Public Class GroupAltKeys
        Private _effective_date As String
        Private _obj_val_id As String
        Private _obj_ins_id As String
        Private _termination_date As String
        Private _notes As String
        Private _obj_cls_value As String
        Private _name As String
        Private _errMsg As String

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property obj_val_id() As String
            Get
                Return Me._obj_val_id
            End Get
            Set(ByVal value As String)
                If Me._obj_val_id <> value Then
                    Me._obj_val_id = value
                End If
            End Set
        End Property
        Public Property obj_ins_id() As String
            Get
                Return Me._obj_ins_id
            End Get
            Set(ByVal value As String)
                If Me._obj_ins_id <> value Then
                    Me._obj_ins_id = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
        Public Property obj_cls_value() As String
            Get
                Return Me._obj_cls_value
            End Get
            Set(ByVal value As String)
                If Me._obj_cls_value <> value Then
                    Me._obj_cls_value = value
                End If
            End Set
        End Property
        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetObjClassification(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                        "   oc.obj_cls_id " &
                        " , oc.name " &
                " FROM " &
                        " object_classifications	oc   " &
                        " JOIN object_types		ot	ON (ot.obj_typ_id = oc.obj_typ_id) " &
                " WHERE " &
                        " ot.obj_typ_code = 'LOCATION'" &
                " ORDER BY " &
                        " oc.name "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daObjClass As New OracleDataAdapter(cmd)
        Dim dtObjClass As New DataTable()

        Try
            con.Open()
            daObjClass.Fill(dtObjClass)
            For Each dtRow As DataRow In dtObjClass.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("obj_cls_id").ToString()
                itemData.Text = dtRow("name").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtObjClass.Dispose()
            daObjClass.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function insert_update_delete_GrpAltKeys(ByVal eff_date As String, ByVal term_date As String, ByVal notes As String, ByVal replocid As String, ByVal objvalid As String, ByVal obj_ins_id As String, ByVal mode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, objec_ins_id As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim GrpAltKeyQry As String = ""
        Dim l_Message As String = ""


        If HttpContext.Current.Session("username") Is Nothing Then
            l_Message = "Session Expired"
        End If

        Try

            con.Open()
            GrpAltKeyQry = " BEGIN " &
                                        " 	IF :P_MODE = 'INSERT' THEN " &
                                        " 		INSERT INTO " &
                                        " 			object_class_instances ( " &
                                        " 				effective_date " &
                                        " 				, termination_date " &
                                        " 				, notes " &
                                        " 				, rep_loc_id " &
                                        " 				, obj_val_id " &
                                        " 				) " &
                                        " 			VALUES ( " &
                                        " 				:P_EFFECTIVE_DATE " &
                                        " 				, :P_TERMINATION_DATE " &
                                        " 				, :P_NOTES " &
                                        " 				, :P_REP_LOC_ID " &
                                        " 				, :P_OBJ_VAL_ID " &
                                        " 				) " &
                                        " 			RETURNING  " &
                                        " 				obj_ins_id " &
                                        " 			INTO " &
                                        " 				:P_OBJ_INS_ID ; " &
                                        "  " &
                                        " 	ELSIF :P_MODE = 'UPDATE' THEN " &
                                        " 		UPDATE " &
                                        " 			object_class_instances " &
                                        " 		SET " &
                                        " 			effective_date = :P_EFFECTIVE_DATE " &
                                        " 			, termination_date = :P_TERMINATION_DATE " &
                                        " 			, notes = :P_NOTES " &
                                        " 		WHERE " &
                                        " 			obj_ins_id = :P_OBJ_INS_ID ; " &
                                        "  " &
                                        " 	ELSIF :P_MODE = 'DELETE'  THEN " &
                                        " 		DELETE FROM object_class_instances WHERE obj_ins_id = :P_OBJ_INS_ID ; " &
                                        " 	END IF ; " &
                                        "	:P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                        " 	WHEN OTHERS THEN " &
                                        " 		:P_MESSAGE := SQLERRM ; " &
                                        " ROLLBACK; " &
                                        " END ; "
            cmd = New OracleCommand(GrpAltKeyQry, con)
            cmd.CommandType = Data.CommandType.Text

            If eff_date = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = CDate(eff_date)
            End If
            If term_date = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = CDate(term_date)
            End If
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 80).Value = IIf(notes = "", DBNull.Value, notes)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(replocid = "", DBNull.Value, replocid)
            cmd.Parameters.Add("P_OBJ_VAL_ID", OracleType.Number, 10).Value = IIf(objvalid = "", DBNull.Value, objvalid)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            objec_ins_id = New OracleParameter("P_OBJ_INS_ID", OracleType.Number, 10)
            objec_ins_id.Direction = Data.ParameterDirection.InputOutput

            If obj_ins_id = "" Then
                objec_ins_id.Value = DBNull.Value
            Else
                objec_ins_id.Value = obj_ins_id
            End If

            cmd.Parameters.Add(objec_ins_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode = "DELETE" Then
                    l_Message = "SUCCESS" + "|" + Nothing
                Else
                    l_Message = "SUCCESS" + "|" + objec_ins_id.Value.ToString
                End If
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    Protected Sub rgRepLocation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRepLocation.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgRepLocation.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Reporting Location"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAddress.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Address"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgContacts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgContacts.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Contacts"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgContactsInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgContactsInfo.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgContactsInfo, "Contact Info")
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkinsBtn.Text = heading
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAltKeys.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Alt Keys"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgGrpProvService_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGrpProvService.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Provided Service"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibProvCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbProvCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgGrpPortalLink_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGrpPortalLink.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Portal Links"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    Protected Sub rgSetupDoceboUser_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSetupDoceboUser.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgSetupDoceboUser.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lbAddNewRecordsSetupDoceboUser"), LinkButton).Text = "Docebo Power User"
            TryCast(cmdItem.FindControl("lbAddNewRecordsSetupDoceboUser"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lbAddNewRecordsSetupDoceboUser"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibAddDoceboPowerUser"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    '' Docebo Changes - Start ''
    <WebMethod(EnableSession:=True)>
    Public Shared Function DoceboPortalUserName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                        " port_user_id " &
                        " , username " &
                        " , location " &
                        " , rep_loc_id " &
                        " , (SELECT docebo_user_id FROM docebo_user_info WHERE port_user_id = t.port_user_id) docebo_user_id " &
                        " , LISTAGG(port_role, ',') WITHIN GROUP (ORDER BY port_role) user_role " &
                " FROM " &
                    " ( " &
                        " SELECT  " &
                            " pu.port_user_id port_user_id " &
                            " , pu.username 	username " &
                            " , rl.rep_loc_id   rep_loc_id " &
                            " , rl.rep_loc_code location " &
                            " , pr.port_role	 " &
                        " FROM " &
                            " groups                        grp " &
                            " JOIN reporting_locations 	    rl	    ON (rl.grp_id = grp.grp_id) " &
                            " JOIN portal_user_locations	pul	    ON (pul.rep_loc_id = rl.rep_loc_id) " &
                            " JOIN portal_users 		    pu	    ON (pu.port_user_id = pul.port_user_id) " &
                            " JOIN portal_user_roles   	    pur  	ON (pur.port_user_id = pu.port_user_id) " &
                            " JOIN portal_roles  		    pr   	ON (pr.port_role_id = pur.port_role_id) " &
                        " WHERE " &
                            " grp.grp_id = " & context("grp_id").ToString &
                            " AND pu.internal_user = 'N' " &
                            " AND pr.application_name = 'CORP' " &
                            " AND pu.active_flag = 'Y' " &
                            " AND NOT EXISTS" &
                                               "   (  " &
                                               "   SELECT  " &
                                                        " 1 " &
                                                "  FROM " &
                                                        " docebo_branch_config  dbc " &
                                                        " JOIN docebo_user_branches	dob	ON	( dob.doc_brn_con_id = dbc.doc_brn_con_id ) " &
                                                        " JOIN docebo_user_info		dui	ON	( dui.doc_usr_inf_id = dob.doc_usr_inf_id ) " &
                                                "  WHERE " &
                                                        " dui.port_user_id = pu.port_user_id  " &
                                                        " AND dbc.rep_loc_id = pul.rep_loc_id " &
                                                  "    )  " &
                        " GROUP BY " &
                            " pu.port_user_id " &
                            " , pu.username " &
                            " , rl.rep_loc_code " &
                            " , rl.rep_loc_id " &
                            " , pr.port_role	 " &
                        " ) t " &
                    " GROUP BY " &
                        "  port_user_id " &
                        " , username " &
                        " , location " &
                        " , rep_loc_id " &
                    " ORDER BY " &
                        "  username " &
                        "  , user_role "

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("username").ToString()
                itemData.Value = dtRow("port_user_id").ToString()
                itemData.Attributes("user_role") = dtRow("user_role").ToString()
                itemData.Attributes("location") = dtRow("location").ToString()
                itemData.Attributes("rep_loc_id") = dtRow("rep_loc_id").ToString()
                itemData.Attributes("docebo_user_id") = dtRow("docebo_user_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDoceboBranchCode(ByVal grp_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim result As String = ""
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Dim query As String = " SELECT " &
                                        " doc_brn_con_id " &
                                        " , docebo_branch_code " &
                                        " , last_api_date " &
                                        " , ( SELECT " &
                                                " status " &
                                            " FROM " &
                                                " docebo_txn_requests     " &
                                            " WHERE " &
                                                " doc_txn_req_id IN ( " &
                                                    " SELECT MAX(doc_txn_req_id) FROM docebo_txn_requests WHERE grp_id = " & grp_id &
                                                                    "  ) " &
                                         " )                                        show_create_user_status " &
                                        " , ( SELECT " &
                                                "  MAX (completed_date) " &
                                              " FROM " &
                                                  " docebo_txn_requests " &
                                              " WHERE " &
                                                  " grp_id = " & grp_id &
                                                  " AND status = 'COMPLETED' )                last_sync_date " &
                                       " FROM " &
                                            " docebo_branch_config " &
                                    " WHERE " &
                                            " grp_id = " & grp_id

            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader()
            If dr.HasRows Then
                dr.Read()
                result = dr("docebo_branch_code").ToString + "|" + dr("last_api_date").ToString +
                            "|" + dr("show_create_user_status").ToString + "|" + dr("last_sync_date").ToString
            End If
            dr.Close()
        Catch ex As Exception
            result = ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDoceboSyncStatus(ByVal grp_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim result As String = ""
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Dim query As String = " SELECT " &
                                            " status " &
                                            " , completed_date " &
                                  " FROM " &
                                            " docebo_txn_requests " &
                                  " WHERE " &
                                            " doc_txn_req_id IN ( " &
                                                " SELECT MAX(doc_txn_req_id) FROM docebo_txn_requests WHERE grp_id = " & grp_id &
                                            " ) "

            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader()
            If dr.HasRows Then
                dr.Read()
                result = dr("status").ToString + "|" + dr("completed_date").ToString
            End If
            dr.Close()
        Catch ex As Exception
            result = ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDoceboPowerUser(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal selGrpId As String) As System.Collections.Generic.IList(Of DoceboUser)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_DoceboUser As DoceboUser
        Dim DoceboUserList As New System.Collections.Generic.List(Of DoceboUser)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_DoceboUser = New DoceboUser
            l_DoceboUser.ErrMsg = "Session Expired"
            DoceboUserList.Add(l_DoceboUser)
            Return DoceboUserList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " username ", sortExpressions)
        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT" &
                                     " dui.port_user_id                port_user_id" &
                                     " , pu.username                   username" &
                                     " , dui.docebo_user_id" &
                                     " , dui.docebo_user_name          docebo_user_name" &
                                     " , dui.last_api_date             last_api_date" &
                                     " , dui.doc_usr_inf_id            doc_usr_inf_id " &
                                     " , dbc.docebo_branch_code        docebo_branch_code" &
                                     " , dbc.rep_loc_id                 rep_loc_id" &
                                     " , rl.rep_loc_code               location" &
                                     " , rl.description                description" &
                                 " FROM" &
                                     " reporting_locations        rl" &
                                     " JOIN docebo_branch_config  dbc ON (dbc.rep_loc_id = rl.rep_loc_id )" &
                                     " JOIN docebo_user_branches  dub ON (dub.doc_brn_con_id = dbc.doc_brn_con_id )" &
                                     " JOIN docebo_user_info      dui ON (dui.doc_usr_inf_id = dub.doc_usr_inf_id )" &
                                     " JOIN portal_users           pu ON (pu.port_user_id = dui.port_user_id)" &
                                 " WHERE" &
                                     " rl.grp_id = " & selGrpId &
                                     " AND dui.docebo_user_role = 'POWER_USER'" &
                        " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_DoceboUser = New DoceboUser
                l_DoceboUser.port_user_id = dr("port_user_id").ToString
                l_DoceboUser.doc_usr_inf_id = dr("doc_usr_inf_id").ToString
                l_DoceboUser.username = dr("username").ToString
                l_DoceboUser.docebo_user_id = dr("docebo_user_id").ToString
                l_DoceboUser.docebo_user_name = dr("docebo_user_name").ToString
                l_DoceboUser.docebo_branch_code = dr("docebo_branch_code").ToString
                l_DoceboUser.location = dr("location").ToString
                l_DoceboUser.last_api_date = dr("last_api_date").ToString
                l_DoceboUser.description = dr("description").ToString
                l_DoceboUser.rep_loc_id = dr("rep_loc_id").ToString
                l_DoceboUser.RowCount = dr("rows_count").ToString
                l_DoceboUser.ErrMsg = "SUCCESS"
                DoceboUserList.Add(l_DoceboUser)
            Next

        Catch ex As Exception
            l_DoceboUser = New DoceboUser
            l_DoceboUser.ErrMsg = ex.Message.ToString.Replace("""", "'")
            DoceboUserList.Add(l_DoceboUser)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return DoceboUserList

    End Function

    Public Class DoceboUser
        Private _port_user_id As String
        Private _doc_usr_inf_id As String
        Private _username As String
        Private _docebo_user_id As String
        Private _docebo_branch_code As String
        Private _location As String
        Private _docebo_user_name As String
        Private _last_api_date As String
        Private _description As String
        Private _rep_loc_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property port_user_id() As String
            Get
                Return Me._port_user_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_id <> value Then
                    Me._port_user_id = value
                End If
            End Set
        End Property
        Public Property doc_usr_inf_id() As String
            Get
                Return Me._doc_usr_inf_id
            End Get
            Set(ByVal value As String)
                If Me._doc_usr_inf_id <> value Then
                    Me._doc_usr_inf_id = value
                End If
            End Set
        End Property
        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property
        Public Property docebo_branch_code() As String
            Get
                Return Me._docebo_branch_code
            End Get
            Set(ByVal value As String)
                If Me._docebo_branch_code <> value Then
                    Me._docebo_branch_code = value
                End If
            End Set
        End Property
        Public Property location() As String
            Get
                Return Me._location
            End Get
            Set(ByVal value As String)
                If Me._location <> value Then
                    Me._location = value
                End If
            End Set
        End Property
        Public Property docebo_user_name() As String
            Get
                Return Me._docebo_user_name
            End Get
            Set(ByVal value As String)
                If Me._docebo_user_name <> value Then
                    Me._docebo_user_name = value
                End If
            End Set
        End Property
        Public Property docebo_user_id() As String
            Get
                Return Me._docebo_user_id
            End Get
            Set(ByVal value As String)
                If Me._docebo_user_id <> value Then
                    Me._docebo_user_id = value
                End If
            End Set
        End Property
        Public Property last_api_date() As String
            Get
                Return Me._last_api_date
            End Get
            Set(ByVal value As String)
                If Me._last_api_date <> value Then
                    Me._last_api_date = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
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
    Public Shared Function DoceboAddClient(ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg, StrTraTolID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            cmd = New OracleCommand("docebo_pkg.docebo_add_client", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpID = "", DBNull.Value, GrpID)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function DoceboAddPowerUser(ByVal RepLocList As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            cmd = New OracleCommand("docebo_pkg.docebo_add_power_usr", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_USR_REP_LOC_LIST", OracleType.VarChar, 4000).Value = RepLocList
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function DoceboRemovePowerUser(ByVal repLocID As String, ByVal portUserID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("docebo_pkg.docebo_del_user_brn", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = repLocID
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = portUserID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function DoceboSyncEmployees(ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("docebo_pkg.docebo_txn_req", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpID = "", DBNull.Value, GrpID)
            cmd.Parameters.Add("P_REQUEST_TYPE", OracleType.VarChar, 60).Value = "SYNC_EMP"
            cmd.Parameters.Add("P_REQ_PORT_USER_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRoleFlag() As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim l_flag As String = ""
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Dim query As String = " SELECT " &
                                        " DECODE(COUNT(*), 0, 'N', 'Y')  granted_role " &
                                  " FROM " &
                                       " user_role_privs " &
                                  " WHERE " &
                                        "  granted_role= 'ECS_DOCEBO_ADMINISTRATOR' "

            con.Open()
            cmd = New OracleCommand(query, con)
            l_flag = cmd.ExecuteScalar
            result = "SUCCESS|" + l_flag
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' Docebo Changes - End ''

End Class

