'===================================================================================================================================
'' Purpose : To Setup Plans
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Dhamu,               01-July-2014           Initial
''  Balkis
''
'' Anandhi               02-Oct-2015            Model Name = SetupPlanModel
'' Shahithya             02-Nov-2015            Filter MixedCase Changes
'' Shahithya             12-Nov-2015            To Clear the filter while inserting the record.
'' Shahithya             24-Nov-2015            Changes done in prerender for view.
'' Balkis                29-Feb-2016            Remove ucPartysearch user control and check "If not page.isPostback" condition while
''                                              checking the count dba_role_privs and set header and item style width.
'' Anandhi               03-Mar-2016            Added AutoPage="true",AutoSort="true" property in EDSPlans EntityDataSource 
'' Anandhi               04-May-2016            Modified Page in ClientSide
'' Siddharth             06-Jun-2016            Removed the background_color style
'' Siddharth             13-Jun-2016            Changed the Termination Date Validation event in Save button click.
'' Siddharth             14-Jun-2016            Fixed the paging problem in Plans Grid, and also fixed aligment issue in Carriers Tab
'' Anandhi               21-Jun-2016            Fixed Editing Flex Plan Benefits grid binding problem
'' Anandhi               24-Jun-2016            Fixed Termination Date issue while changing Termination date
'' Anandhi               29-Jun-2016            restrict contact Info before adding contacts, added alert message when error shows in pagemethod
'' Balkis                19-Aug-2016            Modified to remove term date validation.
''                                              Modified based on code, document and query reviews.
'' Nandhinidevi          12-oct-2016            Added Aca Reporting flag column in rgPlans Grid.
'' Santhi                14-Nov-2016            Change the Date column as GridDateTimeColumn for filter.
'' M.Ushanandhini        21-Feb-2017            Change the Column width in rgPlans Grid
'' Balkis                06-Mar-2017            Increase pagesize for alt keys radgrid.
'' Karthik               10-Mar-2017            Removed pagesize in alt keys grid and fixed rowindex issue.
'' Santhi                05-May-2017            Declare CLOB variable in insert_update_delete_altkeys WebService.
'' M.Ushanandhini        17-Jul-2017            Give Focus to first record when click paging in rgPlans Grid
'' K.Jusmitha            20-Jul-2017            Changed the caption as "Grandfathered?" in rgPlans Grid and rwPlans window.
''
''Vikehthasri N.R        08-SEP-2017            Added new Column "Secondary Insurance flag" in rgPlans Grid and rwPlans window.
''
'' M.Ushanandhini        15-Dec-2017            Find the grid in ucPlanPayrollSchedule and disable batchedit in view Page
''
'' M.Ushanandhini        31-Jan-2018            Implemented templob variable to pass clob parameter in insert_update_delete_altkeys
''
''Divyalakshmi S         10-Jan-2019            To disable the Secondary Insurance checkbox for 'MEDVIV' PlanType.
''
''R.MANOHARAN            14-Apr-2020            Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''
''Keerthana A,           11-May-2020            Added 2 columns (Front And Back) to show Plan level scanned Id cards.
''Karthika KK       
''
'' Kavitha N             04-Sep-2020            Changed rwFlex height and made that window to center
''
'' Kavitha N             25-Sep-2020            Reverted previous changes and added close button in rwFlex.
''
'' Kavitha N             04-Mar-2021            Changed rwFlex height.
''
'' Nandhini R            14-Oct-2021            Added new Column "Cerpass Grp Num" in rgPlans Grid and rwPlans window.
'====================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Web.Util.Transactions
Imports System.Collections.Generic

Partial Class Groups_SetupPlans
    Inherits System.Web.UI.Page
    Dim l_Connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If


        con.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        If Request("Context") = "View" Then
            rgPlans.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgPlans.MasterTableView.Columns.FindByUniqueName("DeletePlans").Visible = False
            rgPlanNetworks.MasterTableView.Columns.FindByUniqueName("PlanNetDelete").Visible = False
            rgPlanCoverages.MasterTableView.Columns.FindByUniqueName("CoverageDelete").Visible = False
            rgPlanCarriers.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgPlanCarriers.MasterTableView.Columns.FindByUniqueName("DeleteCarrier").Visible = False
            rgContacts.MasterTableView.Columns.FindByUniqueName("ContactEdit").Visible = False
            rgContacts.MasterTableView.Columns.FindByUniqueName("DeleteContact").Visible = False
            rgContactsInfo.MasterTableView.Columns.FindByUniqueName("DeleteContactInfo").Visible = False
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("DeleteAltKey").Visible = False
            rgAltKeys.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgACACoverages.MasterTableView.Columns.FindByUniqueName("ACACoveragesEdit").Visible = False
            rgACACoverages.MasterTableView.Columns.FindByUniqueName("DeleteACACoverages").Visible = False
            rgPlnPayrolCycle.MasterTableView.Columns.FindByUniqueName("DeleteFlexPlans").Visible = False
            rgPlnPayrolCycle.MasterTableView.Columns.FindByUniqueName("FlexPlanEditCmdColumn").Visible = False
            rgPlanFlexBenefits.MasterTableView.Columns.FindByUniqueName("FlexBeneEditCmdColumn").Visible = False
            rgPlanFlexBenefits.MasterTableView.Columns.FindByUniqueName("DeleteFlexBenefPlans").Visible = False
            rgPaidPlnTypes.MasterTableView.Columns.FindByUniqueName("EditPaidPlansTypes").Visible = False
            rgPaidPlnTypes.MasterTableView.Columns.FindByUniqueName("DeletePaidPlansTypes").Visible = False
            rgPaidInelCodes.MasterTableView.Columns.FindByUniqueName("DeletePaidInelCodes").Visible = False
            Dim rgPaySched As RadGrid = TryCast(TryCast(ucPlanPayrollSchedule.FindControl("rwPayrolSchedule"), RadWindow).Controls(0).FindControl("rgPaySched"), RadGrid)
            ' rgPaySched.MasterTableView.Columns.FindByUniqueName("EditColumn").Visible = False
            rgPaySched.MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            rgPaySched.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgPaySched.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
        End If

        imgbtnFind.Attributes.Add("onkeypress", "return onkeypress(e);")
    End Sub

    '' Query to get Groups
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal GrpID As String) As System.Collections.Generic.IList(Of Groups)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daGroup As New OracleDataAdapter
        Dim dsGroupList As New DataSet
        Dim Groups As New Groups
        Dim GroupList As New System.Collections.Generic.List(Of Groups)

        If HttpContext.Current.Session("username") Is Nothing Then
            Groups = New Groups
            Groups.ErrMsg = "Session Expired"
            GroupList.Add(Groups)
            Return GroupList
        End If

        Try
            con.Open()

            Dim query As String = " SELECT " & _
                                "  grp_id " & _
                                ", grp_num " & _
                                ", name	    " & _
                                ", school_flag " & _
                                ", k_12_flag " & _
                                ", corporate_flag " & _
                        " FROM " & _
                                " groups	g " & _
                        " WHERE " & _
                                " g.grp_id = " & GrpID

            cmd = New OracleCommand(query, con)
            daGroup.SelectCommand = cmd
            daGroup.Fill(dsGroupList)
            If dsGroupList.Tables(0).Rows.Count > 0 Then

                For Each dr As DataRow In dsGroupList.Tables(0).Rows
                    Groups = New Groups
                    Groups.GrpID = dr("grp_id").ToString
                    Groups.Name = dr("name").ToString
                    Groups.GrpNum = dr("grp_num").ToString
                    Groups.SchoolFlag = (dr("school_flag").ToString = "Y")
                    Groups.CorpFlag = (dr("corporate_flag").ToString = "Y")
                    Groups.k_12_flag = (dr("k_12_flag").ToString = "Y")
                    Groups.ErrMsg = "SUCCESS"
                    GroupList.Add(Groups)
                Next
            Else
                Groups = New Groups
                Groups.ErrMsg = "NORECORD"
                GroupList.Add(Groups)
            End If

        Catch ex As Exception
            Groups = New Groups
            Groups.ErrMsg = ex.Message.Replace("""", "'")
            GroupList.Add(Groups)
        Finally
            dsGroupList.Clear()
            daGroup.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GroupList
    End Function

    Public Class Groups
        Private _GrpID As Int32
        Private _GrpNum As String
        Private _GrpName As String
        Private _SchoolFlag As Boolean
        Private _CorpFlag As Boolean
        Private _k_12_flag As Boolean
        Private _ErrMsg As String

        Public Property GrpID() As Int32
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As Int32)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property SchoolFlag() As Boolean
            Get
                Return Me._SchoolFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._SchoolFlag <> value Then
                    Me._SchoolFlag = value
                End If
            End Set
        End Property

        Public Property CorpFlag() As Boolean
            Get
                Return Me._CorpFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._CorpFlag <> value Then
                    Me._CorpFlag = value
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

    '' Query to get Plans based on the group id
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlans(ByVal GrpID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Plans)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPlan As New OracleDataAdapter
        Dim dsPlanList As New DataSet
        Dim PlanItem As New Plans
        Dim PlanList As New System.Collections.Generic.List(Of Plans)
        Dim PlanQry, FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer


        If HttpContext.Current.Session("username") Is Nothing Then
            PlanItem = New Plans
            PlanItem.ErrMsg = "Session Expired"
            PlanList.Add(PlanItem)
            Return PlanList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  effective_date DESC, termination_date DESC ", sortExp)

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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()

            PlanQry = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                                " SELECT " &
                                                       "   p.pln_id" &
                                                       " , p.grp_id" &
                                                       " , p.pln_typ_id " &
                                                       " , p.pln_fnd_id " &
                                                       " , pt.pln_typ_code " &
                                                       " , p.pln_num                pln_num" &
                                                       " , pft.pln_fnd_typ_code     pln_fnd_typ_code" &
                                                       " , p.rate_schedule_type     rate_schedule_type" &
                                                       " , p.effective_date         effective_date" &
                                                       " , p.termination_date       termination_date " &
                                                       " , p.description " &
                                                       " , p.id_card_flag " &
                                                       " , p.salary_required_flag " &
                                                       " , p.age_determination_type " &
                                                       " , p.non_billable_flag " &
                                                       " , p.policy_number " &
                                                       " , p.portal_description " &
                                                       " , p.external_pln_num " &
                                                       " , p.portal_enroll_flag " &
                                                       " , p.grand_fathered_plan_flag " &
                                                       " , p.hdhp_flag " &
                                                       " , p.status " &
                                                       " , p.aca_reporting_flag " &
                                                       " , p.secondary_insurance_flag " &
                                                       " , dict.id_card_front " &
                                                       " , dict.id_card_back " &
                                                       " ,p.cerpass_grp_num" &
                                                " FROM " &
                                                        " plans p " &
                                                        " JOIN plan_types                   pt   ON ( pt.pln_typ_id = p.pln_typ_id ) " &
                                                        " JOIN plan_funding_types           pft  ON ( pft.pln_fnd_id = p.pln_fnd_id ) " &
                                                        " LEFT JOIN digital_id_card_txns    dict ON ( dict.pln_id = p.pln_id ) " &
                                                " WHERE " &
                                                        " p.grp_id = " & GrpID &
                                             " ORDER BY " &
                                                        " p.effective_date DESC, p.termination_date DESC " &
                                             " ) q " & l_FilterExpresn &
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(PlanQry, con)
            daPlan.SelectCommand = cmd
            daPlan.Fill(dsPlanList)

            If dsPlanList.Tables(0).Rows.Count > 0 Then

                For Each dr As DataRow In dsPlanList.Tables(0).Rows
                    PlanItem = New Plans
                    PlanItem.GrpID = dr("grp_id").ToString
                    PlanItem.pln_id = dr("pln_id").ToString
                    PlanItem.pln_num = dr("pln_num").ToString
                    PlanItem.pln_typ_code = dr("pln_typ_code").ToString
                    PlanItem.pln_typ_id = dr("pln_typ_id").ToString
                    PlanItem.pln_fnd_typ_code = dr("pln_fnd_typ_code").ToString
                    PlanItem.pln_fnd_id = dr("pln_fnd_id").ToString
                    PlanItem.rate_schedule_type = dr("rate_schedule_type").ToString
                    PlanItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                    PlanItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                    PlanItem.description = dr("description").ToString
                    PlanItem.id_card_flag = (dr("id_card_flag").ToString = "Y")
                    PlanItem.salary_required_flag = (dr("salary_required_flag").ToString = "Y")
                    PlanItem.age_determination_type = IIf(dr("age_determination_type").ToString = "I", "Rate based on Insured DOB", IIf(dr("age_determination_type").ToString = "D", "Rate based on Dependant DOB", ""))
                    PlanItem.non_billable_flag = (dr("non_billable_flag").ToString = "Y")
                    PlanItem.policy_number = dr("policy_number").ToString
                    PlanItem.portal_description = dr("portal_description").ToString
                    PlanItem.external_pln_num = dr("external_pln_num").ToString
                    PlanItem.portal_enroll_flag = (dr("portal_enroll_flag").ToString = "Y")
                    PlanItem.grand_fathered_plan_flag = (dr("grand_fathered_plan_flag").ToString = "Y")
                    PlanItem.hdhp_flag = (dr("hdhp_flag").ToString = "Y")
                    PlanItem.Status = dr("status").ToString
                    PlanItem.aca_reporting_flag = (dr("aca_reporting_flag").ToString = "Y")
                    PlanItem.secondary_insurance_flag = dr("secondary_insurance_flag").ToString
                    PlanItem.cerpass_grp_num = dr("cerpass_grp_num").ToString
                    PlanItem.RowCount = dr("rows_count").ToString
                    If dr("id_card_front").ToString <> "" Then
                        PlanItem.id_card_front = dr("id_card_front")
                    Else
                        PlanItem.id_card_front = {""}
                    End If
                    If dr("id_card_back").ToString <> "" Then
                        PlanItem.id_card_back = dr("id_card_back")
                    Else
                        PlanItem.id_card_back = {""}
                    End If
                    PlanItem.ErrMsg = "SUCCESS"
                    PlanList.Add(PlanItem)
                Next
            Else
                PlanItem = New Plans
                PlanItem.ErrMsg = "NORECORD"
                PlanList.Add(PlanItem)
            End If
        Catch ex As Exception
            PlanItem = New Plans
            PlanItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanList.Add(PlanItem)
        Finally
            dsPlanList.Clear()
            daPlan.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanList
    End Function

    <WebMethod()> _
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

    Public Class Plans
        Private _GrpID As Int32
        Private _PlanId As Int32
        Private _pln_typ_id As Int32
        Private _pln_fnd_id As Int32
        Private _pln_typ_code As String
        Private _pln_num As String
        Private _pln_fnd_typ_code As String
        Private _rate_schedule_type As String
        Private _effective_date As String
        Private _termination_date As String
        Private _description As String
        Private _id_card_flag As Boolean
        Private _salary_required_flag As Boolean
        Private _age_determination_type As String
        Private _non_billable_flag As Boolean
        Private _policy_number As String
        Private _portal_description As String
        Private _external_pln_num As String
        Private _portal_enroll_flag As Boolean
        Private _grand_fathered_plan_flag As Boolean
        Private _hdhp_flag As Boolean
        Private _Status As String
        Private _rows_count As String
        Private _ErrMsg As String
        Private _aca_reporting_flag As Boolean
        Private _secondary_insurance_flag As String
        Private _id_card_front As Array
        Private _id_card_back As Array
        Private _cerpass_grp_num As String

        Public Property GrpID() As Int32
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As Int32)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property pln_id() As String
            Get
                Return Me._PlanId
            End Get
            Set(ByVal value As String)
                If Me._PlanId <> value Then
                    Me._PlanId = value
                End If
            End Set
        End Property

        Public Property pln_typ_id() As String
            Get
                Return Me._pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
                End If
            End Set
        End Property

        Public Property pln_fnd_id() As String
            Get
                Return Me._pln_fnd_id
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_id <> value Then
                    Me._pln_fnd_id = value
                End If
            End Set
        End Property

        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property pln_fnd_typ_code() As String
            Get
                Return Me._pln_fnd_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_typ_code <> value Then
                    Me._pln_fnd_typ_code = value
                End If
            End Set
        End Property

        Public Property rate_schedule_type() As String
            Get
                Return Me._rate_schedule_type
            End Get
            Set(ByVal value As String)
                If Me._rate_schedule_type <> value Then
                    Me._rate_schedule_type = value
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

        Public Property id_card_flag() As Boolean
            Get
                Return Me._id_card_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._id_card_flag <> value Then
                    Me._id_card_flag = value
                End If
            End Set
        End Property

        Public Property aca_reporting_flag() As Boolean
            Get
                Return Me._aca_reporting_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._aca_reporting_flag <> value Then
                    Me._aca_reporting_flag = value
                End If
            End Set
        End Property
        Public Property secondary_insurance_flag() As String
            Get
                Return Me._secondary_insurance_flag
            End Get
            Set(ByVal value As String)
                If Me._secondary_insurance_flag <> value Then
                    Me._secondary_insurance_flag = value
                End If
            End Set
        End Property

        Public Property salary_required_flag() As Boolean
            Get
                Return Me._salary_required_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._salary_required_flag <> value Then
                    Me._salary_required_flag = value
                End If
            End Set
        End Property

        Public Property age_determination_type() As String
            Get
                Return Me._age_determination_type
            End Get
            Set(ByVal value As String)
                If Me._age_determination_type <> value Then
                    Me._age_determination_type = value
                End If
            End Set
        End Property

        Public Property non_billable_flag() As Boolean
            Get
                Return Me._non_billable_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._non_billable_flag <> value Then
                    Me._non_billable_flag = value
                End If
            End Set
        End Property

        Public Property policy_number() As String
            Get
                Return Me._policy_number
            End Get
            Set(ByVal value As String)
                If Me._policy_number <> value Then
                    Me._policy_number = value
                End If
            End Set
        End Property

        Public Property portal_description() As String
            Get
                Return Me._portal_description
            End Get
            Set(ByVal value As String)
                If Me._portal_description <> value Then
                    Me._portal_description = value
                End If
            End Set
        End Property

        Public Property external_pln_num() As String
            Get
                Return Me._external_pln_num
            End Get
            Set(ByVal value As String)
                If Me._external_pln_num <> value Then
                    Me._external_pln_num = value
                End If
            End Set
        End Property

        Public Property portal_enroll_flag() As Boolean
            Get
                Return Me._portal_enroll_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._portal_enroll_flag <> value Then
                    Me._portal_enroll_flag = value
                End If
            End Set
        End Property

        Public Property grand_fathered_plan_flag() As Boolean
            Get
                Return Me._grand_fathered_plan_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._grand_fathered_plan_flag <> value Then
                    Me._grand_fathered_plan_flag = value
                End If
            End Set
        End Property

        Public Property hdhp_flag() As Boolean
            Get
                Return Me._hdhp_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._hdhp_flag <> value Then
                    Me._hdhp_flag = value
                End If
            End Set
        End Property

        Public Property Status() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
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

        Public Property id_card_front() As Array
            Get
                Return Me._id_card_front
            End Get
            Set(ByVal value As Array)
                If Me._id_card_front IsNot value Then
                    Me._id_card_front = value
                End If

            End Set
        End Property

        Public Property id_card_back() As Array
            Get
                Return Me._id_card_back
            End Get
            Set(ByVal value As Array)
                If Me._id_card_back IsNot value Then
                    Me._id_card_back = value
                End If
            End Set
        End Property

        Public Property cerpass_grp_num As String
            Get
                Return Me._cerpass_grp_num
            End Get
            Set(ByVal value As String)
                If Me._cerpass_grp_num <> value Then
                    Me._cerpass_grp_num = value
                End If
            End Set
        End Property
    End Class

    '' Query to get Plan Networks based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanNetworks(ByVal plnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanNetworks)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_FilterExpresn As String = ""
        Dim FilterExprVal As String
        Dim daPlanNwk As New OracleDataAdapter
        Dim dsPlanNwkList As New DataSet
        Dim PlanNetItem As New PlanNetworks
        Dim PlanNwkList As New System.Collections.Generic.List(Of PlanNetworks)

        If HttpContext.Current.Session("username") Is Nothing Then
            PlanNetItem = New PlanNetworks
            PlanNetItem.ErrMsg = "Session Expired"
            PlanNwkList.Add(PlanNetItem)
            Return PlanNwkList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  networks  ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            FilterExprVal = GetFilterExpression(expression)
            If l_FilterExpresn <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + l_FilterExpresn.ToUpper
            Else
                If FilterExprVal <> "" Then
                    l_FilterExpresn = " AND " + FilterExprVal
                End If
            End If
        Next

        Try
            con.Open()

            Dim PlanNtwkQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                               " SELECT " & _
                                                                         "   (SELECT p.pty_num FROM parties p WHERE p.pty_id = ppn.pty_id ) networks" & _
                                                                         " , ppn.pln_net_id " & _
                                                                         " , ppn.pln_id " & _
                                                                         " , ppn.pty_id " & _
                                                                  " FROM " & _
                                                                         " plan_provider_networks ppn " & _
                                                                 " WHERE " & _
                                                                         " ppn.pln_id = " & plnID &
                                                                   " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"


            cmd = New OracleCommand(PlanNtwkQry, con)
            daPlanNwk.SelectCommand = cmd
            daPlanNwk.Fill(dsPlanNwkList)

            If dsPlanNwkList.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsPlanNwkList.Tables(0).Rows
                    PlanNetItem = New PlanNetworks
                    PlanNetItem.Networks = dr("networks").ToString
                    PlanNetItem.PlnID = dr("pln_id").ToString
                    PlanNetItem.PlnNetID = dr("pln_net_id").ToString
                    PlanNetItem.PtyID = dr("pty_id").ToString
                    PlanNetItem.RowCount = dr("rows_count").ToString
                    PlanNetItem.ErrMsg = "SUCCESS"
                    PlanNwkList.Add(PlanNetItem)
                Next
            Else
                PlanNetItem = New PlanNetworks
                PlanNetItem.ErrMsg = "NORECORD"
                PlanNwkList.Add(PlanNetItem)
            End If

        Catch ex As Exception
            PlanNetItem = New PlanNetworks
            PlanNetItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanNwkList.Add(PlanNetItem)
        Finally
            dsPlanNwkList.Clear()
            daPlanNwk.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanNwkList
    End Function

    Public Class PlanNetworks
        Private _PlnID As Int32
        Private _PlnNetID As String
        Private _networks As String
        Private _PtyId As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnID() As Int32
            Get
                Return Me._PlnID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

        Public Property PlnNetID() As Int32
            Get
                Return Me._PlnNetID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnNetID <> value Then
                    Me._PlnNetID = value
                End If
            End Set
        End Property

        Public Property Networks() As String
            Get
                Return Me._networks
            End Get
            Set(ByVal value As String)
                If Me._networks <> value Then
                    Me._networks = value
                End If
            End Set
        End Property

        Public Property PtyID() As Int32
            Get
                Return Me._PtyId
            End Get
            Set(ByVal value As Int32)
                If Me._PtyId <> value Then
                    Me._PtyId = value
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

    '' Query to get Plan Coverage based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanCoverages(ByVal plnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanCoverage)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPlanCvg As New OracleDataAdapter
        Dim dsPlanCvgList As New DataSet
        Dim PlanCvgItem As New PlanCoverage
        Dim PlanCvgList As New System.Collections.Generic.List(Of PlanCoverage)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            PlanCvgItem = New PlanCoverage
            PlanCvgItem.ErrMsg = "Session Expired"
            PlanCvgList.Add(PlanCvgItem)
            Return PlanCvgList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " cvg_typ_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            FilterExprVal = GetFilterExpression(expression)
            If l_FilterExpresn <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + l_FilterExpresn.ToUpper
            Else
                If FilterExprVal <> "" Then
                    l_FilterExpresn = " AND " + FilterExprVal
                End If
            End If
        Next

        Try
            con.Open()

            Dim PlanCvgQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                              " FROM ( " & _
                                                        " SELECT " & _
                                                             "   ( SELECT ct.cvg_typ_code FROM coverage_types ct  WHERE ct.cvg_typ_id = pct.cvg_typ_id )  cvg_typ_code" & _
                                                             " , pct.pln_cvg_id " & _
                                                             " , pct.pln_id " & _
                                                             " , pct.cvg_typ_id " & _
                                                      " FROM " & _
                                                             " plan_coverage_types pct  " & _
                                                     " WHERE " & _
                                                             " pct.pln_id = " & plnID &
                                                               " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"


            cmd = New OracleCommand(PlanCvgQry, con)
            daPlanCvg.SelectCommand = cmd
            daPlanCvg.Fill(dsPlanCvgList)

            If dsPlanCvgList.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsPlanCvgList.Tables(0).Rows
                    PlanCvgItem = New PlanCoverage
                    PlanCvgItem.cvg_typ_code = dr("cvg_typ_code").ToString
                    PlanCvgItem.PlnID = dr("pln_id").ToString
                    PlanCvgItem.PlnCvgID = dr("pln_cvg_id").ToString
                    PlanCvgItem.CvgTypID = dr("cvg_typ_id").ToString
                    PlanCvgItem.RowCount = dr("rows_count").ToString
                    PlanCvgItem.ErrMsg = "SUCCESS"
                    PlanCvgList.Add(PlanCvgItem)
                Next
            Else
                PlanCvgItem = New PlanCoverage
                PlanCvgItem.ErrMsg = "NORECORD"
                PlanCvgList.Add(PlanCvgItem)
            End If

        Catch ex As Exception
            PlanCvgItem = New PlanCoverage
            PlanCvgItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanCvgList.Add(PlanCvgItem)
        Finally
            dsPlanCvgList.Clear()
            daPlanCvg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanCvgList
    End Function

    Public Class PlanCoverage
        Private _PlnID As Int32
        Private _PlnCvgID As String
        Private _cvg_typ_code As String
        Private _CvgTypId As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnID() As Int32
            Get
                Return Me._PlnID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

        Public Property PlnCvgID() As Int32
            Get
                Return Me._PlnCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnCvgID <> value Then
                    Me._PlnCvgID = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code() As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
                End If
            End Set
        End Property

        Public Property CvgTypID() As Int32
            Get
                Return Me._CvgTypId
            End Get
            Set(ByVal value As Int32)
                If Me._CvgTypId <> value Then
                    Me._CvgTypId = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function PlnTypValidation(ByVal plnTypID As String) As String
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            retMsg = "ERROR| Session Expired"
            Return retMsg
        End If

        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = " SELECT count(*) FROM txn_plan_types WHERE pln_typ_id=" & plnTypID & " AND txn_type = 'C'"
            cmd = New OracleCommand(query, con)
            Dim plnParticipantsCount As String = cmd.ExecuteScalar.ToString

            If plnParticipantsCount <> 0 Then
                retMsg = retMsg + "CONFIRM"
            Else
                retMsg = retMsg + "CLEARIDCHK"
            End If

        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function

    '' Query to get Plan Carriers based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanCarriers(ByVal plnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanCarriers)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPlanCar As New OracleDataAdapter
        Dim dsPlanCarList As New DataSet
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim PlanCarItem As New PlanCarriers
        Dim PlanCarList As New System.Collections.Generic.List(Of PlanCarriers)

        If HttpContext.Current.Session("username") Is Nothing Then
            PlanCarItem = New PlanCarriers
            PlanCarItem.ErrMsg = "Session Expired"
            PlanCarList.Add(PlanCarItem)
            Return PlanCarList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  effective_date desc,termination_date desc ,PtyNum  ", sortExp)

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

            Dim PlanCarrierQry As String = " SELECT * FROM ( " & _
                                                            " SELECT " & _
                                                                " q.* " & _
                                                                " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                            " FROM ( " & _
                                                                       " SELECT " & _
                                                                                 "  TRUNC(pc.effective_date) effective_date" & _
                                                                                 " , TRUNC(pc.termination_date) termination_date" & _
                                                                                 " , (SELECT p.pty_num FROM parties p WHERE p.pty_id = pc.pty_id ) PtyNum" & _
                                                                                 " , (SELECT ct.car_typ_code FROM carrier_types ct WHERE ct.car_typ_id = pc.car_typ_id ) CarTypCode " & _
                                                                                 " , pc.pln_car_id " & _
                                                                                 " , pc.pln_id " & _
                                                                                 " , pc.pty_id " & _
                                                                                 " , pc.car_typ_id " & _
                                                                          " FROM " & _
                                                                                 " plan_carriers pc  " & _
                                                                         " WHERE " & _
                                                                                 " pc.pln_id = " & plnID &
                                                                                " ) q " & l_FilterExpresn.ToUpper & ")"


            cmd = New OracleCommand(PlanCarrierQry, con)
            daPlanCar.SelectCommand = cmd
            daPlanCar.Fill(dsPlanCarList)

            If dsPlanCarList.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsPlanCarList.Tables(0).Rows
                    PlanCarItem = New PlanCarriers
                    PlanCarItem.CarTypCode = dr("CarTypCode").ToString
                    PlanCarItem.PtyNum = dr("PtyNum").ToString
                    If dr("effective_date").ToString <> "" Then
                        PlanCarItem.effective_date = Format(dr("effective_date"), "MM-dd-yyyy")
                    End If
                    If dr("termination_date").ToString <> "" Then
                        PlanCarItem.termination_date = Format(dr("termination_date"), "MM-dd-yyyy")
                    Else
                        PlanCarItem.termination_date = ""
                    End If

                    PlanCarItem.PlnID = dr("pln_id").ToString
                    PlanCarItem.PlnCarID = dr("pln_car_id").ToString
                    PlanCarItem.CarTypID = dr("car_typ_id").ToString
                    PlanCarItem.PtyID = dr("pty_id").ToString
                    PlanCarItem.ErrMsg = "SUCCESS"
                    PlanCarItem.RowCount = dr("rows_count").ToString
                    PlanCarList.Add(PlanCarItem)
                Next
            Else
                PlanCarItem = New PlanCarriers
                PlanCarItem.ErrMsg = "NORECORD"
                PlanCarList.Add(PlanCarItem)
            End If

        Catch ex As Exception
            PlanCarItem = New PlanCarriers
            PlanCarItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanCarList.Add(PlanCarItem)
        Finally
            dsPlanCarList.Clear()
            daPlanCar.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanCarList
    End Function

    Public Class PlanCarriers
        Private _PlnID As Int32
        Private _PlnCarID As String
        Private _PtyID As String
        Private _Car_Typ_Code As String
        Private _Car_Typ_ID As String
        Private _Pty_num As String
        Private _EffDate As String
        Private _TermDate As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnID() As Int32
            Get
                Return Me._PlnID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

        Public Property PlnCarID() As Int32
            Get
                Return Me._PlnCarID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnCarID <> value Then
                    Me._PlnCarID = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._PtyID
            End Get
            Set(ByVal value As String)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property

        Public Property CarTypCode() As String
            Get
                Return Me._Car_Typ_Code
            End Get
            Set(ByVal value As String)
                If Me._Car_Typ_Code <> value Then
                    Me._Car_Typ_Code = value
                End If
            End Set
        End Property

        Public Property CarTypID() As String
            Get
                Return Me._Car_Typ_ID
            End Get
            Set(ByVal value As String)
                If Me._Car_Typ_ID <> value Then
                    Me._Car_Typ_ID = value
                End If
            End Set
        End Property

        Public Property PtyNum() As String
            Get
                Return Me._Pty_num
            End Get
            Set(ByVal value As String)
                If Me._Pty_num <> value Then
                    Me._Pty_num = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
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

    '' Query to get ACA Coverage based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetACACoverage(ByVal plnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ACACoverage)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daACACvg As New OracleDataAdapter
        Dim dsACACvgList As New DataSet
        Dim ACACvgItem As New ACACoverage
        Dim ACACvgList As New System.Collections.Generic.List(Of ACACoverage)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            ACACvgItem = New ACACoverage
            ACACvgItem.ErrMsg = "Session Expired"
            ACACvgList.Add(ACACvgItem)
            Return ACACvgList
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

            Dim PlanACACvgQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                             " SELECT " & _
                                                                     "  TRUNC(pac.effective_date) effective_date" & _
                                                                     " , TRUNC(pac.termination_date)  termination_date" & _
                                                                     " , ac.description" & _
                                                                     " , ac.aca_cvg_typ_code  ACACvgTypCode" & _
                                                                     " , pac.pln_aca_cov_id " & _
                                                                     " , pac.pln_id " & _
                                                                     " , pac.aca_cov_id " & _
                                                              " FROM " & _
                                                                     " plan_aca_coverages pac  " & _
                                                                     " JOIN aca_coverages ac ON ( ac.aca_cov_id = pac.aca_cov_id )  " & _
                                                             " WHERE " & _
                                                                     " pac.pln_id = " & plnID &
                                                          " ) q  " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanACACvgQry, con)
            daACACvg.SelectCommand = cmd
            daACACvg.Fill(dsACACvgList)

            If dsACACvgList.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsACACvgList.Tables(0).Rows
                    ACACvgItem = New ACACoverage
                    ACACvgItem.ACACvgTypCode = dr("ACACvgTypCode").ToString
                    ACACvgItem.Description = dr("description").ToString
                    If dr("effective_date").ToString <> "" Then
                        ACACvgItem.effective_date = Format(dr("effective_date"), "MM-dd-yyyy")
                    End If
                    If dr("termination_date").ToString <> "" Then
                        ACACvgItem.termination_date = Format(dr("termination_date"), "MM-dd-yyyy")
                    Else
                        ACACvgItem.termination_date = " "
                    End If
                    ACACvgItem.PlnID = dr("pln_id").ToString
                    ACACvgItem.PlnACACovID = dr("pln_aca_cov_id").ToString
                    ACACvgItem.ACACvgTypID = dr("aca_cov_id").ToString
                    ACACvgItem.RowCount = dr("rows_count").ToString
                    ACACvgItem.ErrMsg = "SUCCESS"
                    ACACvgList.Add(ACACvgItem)
                Next
            Else
                ACACvgItem = New ACACoverage
                ACACvgItem.ErrMsg = "NORECORD"
                ACACvgList.Add(ACACvgItem)
            End If

        Catch ex As Exception
            ACACvgItem = New ACACoverage
            ACACvgItem.ErrMsg = ex.Message.Replace("""", "'")
            ACACvgList.Add(ACACvgItem)
        Finally
            dsACACvgList.Clear()
            daACACvg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ACACvgList
    End Function

    Public Class ACACoverage
        Private _PlnID As Int32
        Private _PlnACACovID As String
        Private _ACA_Cvg_Typ_Code As String
        Private _ACA_Cvg_Typ_ID As String
        Private _Description As String
        Private _EffDate As String
        Private _TermDate As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnID() As Int32
            Get
                Return Me._PlnID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

        Public Property PlnACACovID() As Int32
            Get
                Return Me._PlnACACovID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnACACovID <> value Then
                    Me._PlnACACovID = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property ACACvgTypCode() As String
            Get
                Return Me._ACA_Cvg_Typ_Code
            End Get
            Set(ByVal value As String)
                If Me._ACA_Cvg_Typ_Code <> value Then
                    Me._ACA_Cvg_Typ_Code = value
                End If
            End Set
        End Property

        Public Property ACACvgTypID() As String
            Get
                Return Me._ACA_Cvg_Typ_ID
            End Get
            Set(ByVal value As String)
                If Me._ACA_Cvg_Typ_ID <> value Then
                    Me._ACA_Cvg_Typ_ID = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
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

    '' Query to get Contact Info based on the contact pty id
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetContactInfo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)

        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = ""
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Contact_ptyId").ToString <> "" Then

            Dim ContactQry As String = " SELECT " & _
                                                 " inf_typ_code " & _
                                                 " , con_inf_id " & _
                                                 " , info " & _
                                                 " , effective_date " & _
                                                 " , termination_date " & _
                                                 " , qualifier" & _
                                                 " , notes " & _
                                          " FROM " & _
                                                 "  contact_info ci " & _
                                                 "  JOIN contact_info_types  cit ON (cit.inf_typ_id = ci.inf_typ_id) " & _
                                         " WHERE " & _
                                                 " ci.pty_id =" & context("Contact_ptyId") & _
                                      " ORDER BY " & _
                                                 "  ci.effective_date desc " & _
                                                 " , ci.termination_date desc"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(ContactQry, con)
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
                    itemData.Attributes("effective_date") = Format(Convert.ToDateTime(dtRow("effective_date")), "MM-dd-yyyy")
                    If dtRow("termination_date").ToString() = "" Then
                        itemData.Attributes("termination_date") = ""
                    Else
                        itemData.Attributes("termination_date") = Format(Convert.ToDateTime(dtRow("termination_date")), "MM-dd-yyyy")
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

    '' Query to get Plan Contact based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanContacts(ByVal plnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanContacts)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daContact As New OracleDataAdapter
        Dim dsContact As New DataSet
        Dim ConItem As New PlanContacts
        Dim ContactList As New System.Collections.Generic.List(Of PlanContacts)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            ConItem = New PlanContacts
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

            Dim PlanContactQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                             " SELECT " & _
                                                                      " con.con_typ_id " & _
                                                                      " , con.effective_date  " & _
                                                                      " , con.termination_date " & _
                                                                      " , ct.con_typ_code ConTypCode " & _
                                                                      " , con.pln_id " & _
                                                                      " , con.con_id " & _
                                                                      " , p.fid_ssn  FIDSSN" & _
                                                                      " , con.show_in_portal_flag  ShowPortFlg" & _
                                                                      " , con.contact_pty_id " & _
                                                                      " , SUBSTR(trim(name)  " & _
                                                                      " || DECODE(suffix, NULL, NULL, ' ' || trim(suffix) )  " & _
                                                                      " || DECODE(first_name, null, '', ', ')  " & _
                                                                      " || trim(first_name ) " & _
                                                                      " || DECODE(middle_initial, NULL, NULL, ' ' || trim(middle_initial)),1,40)	name	 " & _
                                                              " FROM " & _
                                                                     " contacts 	con " & _
                                                                     " JOIN contact_types	ct	ON (ct.con_typ_id = con.con_typ_id) " & _
                                                                     " JOIN parties	p	ON (p.pty_id = con.contact_pty_id) " & _
                                                             " WHERE " & _
                                                                     " con.pln_id = " & plnID &
                                                          " ) q " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanContactQry, con)
            daContact.SelectCommand = cmd
            daContact.Fill(dsContact)

            If dsContact.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsContact.Tables(0).Rows
                    ConItem = New PlanContacts
                    ConItem.ConTypID = dr("con_typ_id").ToString
                    ConItem.ConTypCode = dr("ConTypCode").ToString
                    ConItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                    If dr("termination_date").ToString = DBNull.Value.ToString Then
                        ConItem.termination_date = DBNull.Value.ToString
                    Else
                        ConItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                    End If
                    ConItem.ContactPtyID = dr("contact_pty_id").ToString
                    ConItem.PlnID = dr("pln_id").ToString
                    ConItem.FIDSSN = dr("FIDSSN").ToString
                    ConItem.ConID = dr("con_id").ToString
                    ConItem.Name = dr("name").ToString
                    ConItem.ShowPortFlg = dr("ShowPortFlg").ToString
                    ConItem.RowCount = dr("rows_count").ToString
                    ConItem.ErrMsg = "SUCCESS"
                    ContactList.Add(ConItem)
                Next
            Else
                ConItem = New PlanContacts
                ConItem.ErrMsg = "NORECORD"
                ContactList.Add(ConItem)
            End If

        Catch ex As Exception
            ConItem = New PlanContacts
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

    Public Class PlanContacts
        Private _PlnID As Int32
        Private _Con_Typ_id As String
        Private _Con_Typ_Code As String
        Private _Con_ID As String
        Private _Con_Pty_id As String
        Private _show_portal_flag As String
        Private _Name As String
        Private _Effective_Date As String
        Private _Termination_Date As String
        Private _Fid_SSN As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnID() As Int32
            Get
                Return Me._PlnID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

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

        Public Property ShowPortFlg() As String
            Get
                Return Me._show_portal_flag
            End Get
            Set(ByVal value As String)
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

    '' Query to get  Contact Info based on the Contact
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanContactInfo(ByVal ConID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanContactInfo)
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

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  TO_CHAR(NVL(termination_date, '01-JAN-1900'),'RRRRMMDD')|| InfoTypCode ||TO_CHAR(effective_date,'RRRRMMDD') ", sortExp)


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

            Dim PlanConInfoQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                             " SELECT " & _
                                                                      "  ci.con_inf_id " & _
                                                                      " , cc.con_id " & _
                                                                      " , cc.con_con_id " & _
                                                                      " , inf_typ_code  InfoTypCode" & _
                                                                      " , ci.info " & _
                                                                      " , ci.effective_date " & _
                                                                      " , ci.termination_date " & _
                                                                      " , ci.qualifier " & _
                                                                      " , ci.notes " & _
                                                              " FROM " & _
                                                                     " contact_contact_info        	cc " & _
                                                                     " JOIN contact_info	       	ci       ON (ci.con_inf_id = cc.con_inf_id)" & _
                                                                     " JOIN contact_info_types	    cit      ON (cit.inf_typ_id = ci.inf_typ_id ) " & _
                                                             " WHERE " & _
                                                                     " cc.con_id = " & ConID &
                                                          " ) q " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanConInfoQry, con)
            daContactInfo.SelectCommand = cmd
            daContactInfo.Fill(dsContactInfo)

            If dsContactInfo.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsContactInfo.Tables(0).Rows
                    ConInfoItem = New PlanContactInfo
                    ConInfoItem.ConConID = dr("con_con_id").ToString
                    ConInfoItem.ConInfID = dr("con_inf_id").ToString
                    ConInfoItem.InfoTypCode = dr("InfoTypCode").ToString
                    ConInfoItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")

                    If dr("termination_date").ToString = DBNull.Value.ToString Then
                        ConInfoItem.termination_date = ""
                    Else
                        ConInfoItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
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

    '' Query to get Payroll Cycle based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexPayrollCycle(ByVal PlnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanPayrolCycle)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPayrolCycle As New OracleDataAdapter
        Dim dsPayrolCycle As New DataSet
        Dim CycleItem As New PlanPayrolCycle
        Dim PayrolCycleList As New System.Collections.Generic.List(Of PlanPayrolCycle)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            CycleItem = New PlanPayrolCycle
            CycleItem.ErrMsg = "Session Expired"
            PayrolCycleList.Add(CycleItem)
            Return PayrolCycleList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  effective_date ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            FilterExprVal = GetFilterExpression(expression)
            If l_FilterExpresn <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + l_FilterExpresn.ToUpper
            Else
                If FilterExprVal <> "" Then
                    l_FilterExpresn = " AND " + FilterExprVal
                End If
            End If
        Next

        Try
            con.Open()

            Dim PlanPayrolCycleQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                             " SELECT " & _
                                                                      "  ppc.pln_cyc_id " & _
                                                                      " , ppc.cyc_typ_id " & _
                                                                      " , ppc.day_of_week                       DayOfWeek " & _
                                                                      " , TO_CHAR(ppc.day_of_month_semi, '99') DayOfMonthSemi " & _
                                                                      " , TO_CHAR(ppc.day_of_month, '99') DayofMonth " & _
                                                                      " , ppc.effective_date    effective_date " & _
                                                                      " , ppc.termination_date  termination_date " & _
                                                                      " , ( SELECT ct.cyc_typ_code FROM cycle_types ct WHERE ct.cyc_typ_id = ppc.cyc_typ_id ) CycTypCode " & _
                                                                      " , ppc.pln_id " & _
                                                              " FROM " & _
                                                                     " plan_payroll_cycles  ppc        	 " & _
                                                             " WHERE " & _
                                                                     " ppc.pln_id = " & PlnID &
                                                          " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanPayrolCycleQry, con)
            daPayrolCycle.SelectCommand = cmd
            daPayrolCycle.Fill(dsPayrolCycle)

            If dsPayrolCycle.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsPayrolCycle.Tables(0).Rows
                    CycleItem = New PlanPayrolCycle
                    CycleItem.PlnCycleID = dr("pln_cyc_id").ToString
                    CycleItem.CycTypId = dr("cyc_typ_id").ToString
                    CycleItem.CycTypCode = dr("CycTypCode").ToString

                    If dr("effective_date").ToString = "" Then
                        CycleItem.effective_date = ""
                    Else
                        CycleItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                    End If

                    If dr("termination_date").ToString = "" Then
                        CycleItem.termination_date = ""
                    Else
                        CycleItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                    End If

                    CycleItem.DayofMonth = dr("DayofMonth").ToString
                    CycleItem.DayOfMonthSemi = dr("DayOfMonthSemi").ToString
                    CycleItem.DayOfWeek = dr("DayOfWeek").ToString
                    CycleItem.PlnId = dr("pln_id").ToString
                    CycleItem.RowCount = dr("rows_count").ToString
                    CycleItem.ErrMsg = "SUCCESS"
                    PayrolCycleList.Add(CycleItem)
                Next
            Else
                CycleItem = New PlanPayrolCycle
                CycleItem.ErrMsg = "NORECORD"
                PayrolCycleList.Add(CycleItem)
            End If

        Catch ex As Exception
            CycleItem = New PlanPayrolCycle
            CycleItem.ErrMsg = ex.Message.Replace("""", "'")
            PayrolCycleList.Add(CycleItem)
        Finally
            dsPayrolCycle.Clear()
            daPayrolCycle.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrolCycleList
    End Function

    Public Class PlanPayrolCycle
        Private _Pln_cyc_ID As Int32
        Private _Cyc_typ_id As String
        Private _Day_Of_Week As String
        Private _Day_Of_Month As String
        Private _Day_Of_Month_Semi As String
        Private _Cyc_typ_code As String
        Private _Effective_Date As String
        Private _Termination_Date As String
        Private _pln_id As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnCycleID() As Int32
            Get
                Return Me._Pln_cyc_ID
            End Get
            Set(ByVal value As Int32)
                If Me._Pln_cyc_ID <> value Then
                    Me._Pln_cyc_ID = value
                End If
            End Set
        End Property

        Public Property CycTypId() As Int32
            Get
                Return Me._Cyc_typ_id
            End Get
            Set(ByVal value As Int32)
                If Me._Cyc_typ_id <> value Then
                    Me._Cyc_typ_id = value
                End If
            End Set
        End Property

        Public Property DayOfWeek() As String
            Get
                Return Me._Day_Of_Week
            End Get
            Set(ByVal value As String)
                If Me._Day_Of_Week <> value Then
                    Me._Day_Of_Week = value
                End If
            End Set
        End Property

        Public Property DayofMonth() As String
            Get
                Return Me._Day_Of_Month
            End Get
            Set(ByVal value As String)
                If Me._Day_Of_Month <> value Then
                    Me._Day_Of_Month = value
                End If
            End Set
        End Property

        Public Property DayOfMonthSemi() As String
            Get
                Return Me._Day_Of_Month_Semi
            End Get
            Set(ByVal value As String)
                If Me._Day_Of_Month_Semi <> value Then
                    Me._Day_Of_Month_Semi = value
                End If
            End Set
        End Property

        Public Property CycTypCode() As String
            Get
                Return Me._Cyc_typ_code
            End Get
            Set(ByVal value As String)
                If Me._Cyc_typ_code <> value Then
                    Me._Cyc_typ_code = value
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

        Public Property PlnId() As String
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As String)
                If Me._pln_id <> value Then
                    Me._pln_id = value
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

    '' Query to get Plan Flex Benefits based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanFlexBenefits(ByVal PlnID As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanFlexBenefits)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daFlexBenefit As New OracleDataAdapter
        Dim dsFlexBenefit As New DataSet
        Dim FlxBenItem As New PlanFlexBenefits
        Dim PlanFlexBenefitList As New System.Collections.Generic.List(Of PlanFlexBenefits)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            FlxBenItem = New PlanFlexBenefits
            FlxBenItem.ErrMsg = "Session Expired"
            PlanFlexBenefitList.Add(FlxBenItem)
            Return PlanFlexBenefitList
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, " pln_flx_ben_id ", sortExp)


        For Each expression As GridFilterExpression In filterExplist
            FilterExprVal = GetFilterExpression(expression)
            If l_FilterExpresn <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + l_FilterExpresn.ToUpper
            Else
                If FilterExprVal <> "" Then
                    l_FilterExpresn = " AND " + FilterExprVal
                End If
            End If
        Next

        Try
            con.Open()

            Dim PlanFlexBenQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                            " SELECT " & _
                                                                     " pln_flx_ben_id " & _
                                                                     " , fbt.flx_ben_type  FlexBenCode" & _
                                                                     " , TRIM(TO_CHAR(max_amount, '999,999.99')) MaxAmount " & _
                                                                     " , pln_id " & _
                                                                     " , max_unit MaxUnit" & _
                                                                     " , reconcile_method               ReconcileMethod" & _
                                                                     " , pfb.flx_ben_id " & _
                                                                     " , flex_integration_flag          FlxIntgrtnFlag" & _
                                                                     " , auto_contribution_flag         AutoContFlag" & _
                                                                     " , allow_overdraft_flag           AllowOvrDrftFlag" & _
                                                                     " , allow_rollover_flag            AllowRolOvrFlag" & _
                                                                     " , allow_diff_cycle_type_flag     AllowDifCycFlag" & _
                                                                     " , debit_card_interface_flag      DebitCardIntFlag" & _
                                                                     " , credit_card_payment_flag " & _
                                                                     " , ext_dos_days                   ExtDosDays" & _
                                                                     " , ext_submission_days            ExtSubmsnDays" & _
                                                                     " , process_order                  ProcessOrder" & _
                                                                     " , accept_assignment              AcceptAssgnmt" & _
                                                                " FROM " & _
                                                                     " plan_flex_benefits		pfb " & _
                                                                     " JOIN flex_benefit_types	fbt	ON (fbt.flx_ben_id = pfb.flx_ben_id) " & _
                                                             " WHERE " & _
                                                                     " pfb.pln_id = " & PlnID &
                                                  " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanFlexBenQry, con)
            daFlexBenefit.SelectCommand = cmd
            daFlexBenefit.Fill(dsFlexBenefit)

            If dsFlexBenefit.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsFlexBenefit.Tables(0).Rows
                    FlxBenItem = New PlanFlexBenefits
                    FlxBenItem.PlnFlxBenID = dr("pln_flx_ben_id").ToString
                    FlxBenItem.FlexBenCode = dr("FlexBenCode").ToString
                    FlxBenItem.FlxBenId = dr("flx_ben_id").ToString
                    FlxBenItem.MaxAmount = dr("MaxAmount").ToString
                    FlxBenItem.MaxUnit = dr("MaxUnit").ToString
                    FlxBenItem.ReconcileMethod = dr("ReconcileMethod").ToString
                    FlxBenItem.FlxIntgrtnFlag = (dr("FlxIntgrtnFlag").ToString = "Y")
                    FlxBenItem.AutoContFlag = (dr("AutoContFlag").ToString = "Y")
                    FlxBenItem.AllowOvrDrftFlag = (dr("AllowOvrDrftFlag").ToString = "Y")
                    FlxBenItem.AllowRolOvrFlag = (dr("AllowRolOvrFlag").ToString = "Y")
                    FlxBenItem.AllowDifCycFlag = (dr("AllowDifCycFlag").ToString = "Y")
                    FlxBenItem.DebitCardIntFlag = (dr("DebitCardIntFlag").ToString = "Y")
                    FlxBenItem.CreditCardIntFlag = (dr("credit_card_payment_flag").ToString = "Y")
                    FlxBenItem.ExtDosDays = dr("ExtDosDays").ToString
                    FlxBenItem.ExtSubmsnDays = dr("ExtSubmsnDays").ToString
                    FlxBenItem.ProcessOrder = dr("ProcessOrder").ToString
                    FlxBenItem.AcceptAssgnmt = IIf(dr("AcceptAssgnmt").ToString = "D", "EMPLOYEE", IIf(dr("AcceptAssgnmt").ToString = "A", "PROVIDER", "ORIGINAL"))
                    FlxBenItem.PlnId = dr("pln_id").ToString
                    FlxBenItem.RowCount = dr("rows_count").ToString
                    FlxBenItem.ErrMsg = "SUCCESS"
                    PlanFlexBenefitList.Add(FlxBenItem)
                Next
            Else
                FlxBenItem = New PlanFlexBenefits
                FlxBenItem.ErrMsg = "NORECORD"
                PlanFlexBenefitList.Add(FlxBenItem)
            End If

        Catch ex As Exception
            FlxBenItem = New PlanFlexBenefits
            FlxBenItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanFlexBenefitList.Add(FlxBenItem)
        Finally
            dsFlexBenefit.Clear()
            daFlexBenefit.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanFlexBenefitList
    End Function

    Public Class PlanFlexBenefits
        Private _pln_flx_ben_id As Int32
        Private _flx_ben_id As String
        Private _flx_ben_code As String
        Private _max_unit As String
        Private _reconcile_method As String
        Private _max_amount As String
        Private _flex_integration_flag As Boolean
        Private _auto_contribution_flag As Boolean
        Private _allow_overdraft_flag As Boolean
        Private _allow_rollover_flag As Boolean
        Private _allow_diff_cycle_type_flag As Boolean
        Private _debit_card_interface_flag As Boolean
        Private _credit_card_payment_flag As Boolean
        Private _ext_dos_days As String
        Private _ext_submission_days As String
        Private _process_order As String
        Private _accept_assignment As String
        Private _pln_id As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnFlxBenID() As Int32
            Get
                Return Me._pln_flx_ben_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_flx_ben_id <> value Then
                    Me._pln_flx_ben_id = value
                End If
            End Set
        End Property

        Public Property FlxBenId() As Int32
            Get
                Return Me._flx_ben_id
            End Get
            Set(ByVal value As Int32)
                If Me._flx_ben_id <> value Then
                    Me._flx_ben_id = value
                End If
            End Set
        End Property

        Public Property MaxUnit() As String
            Get
                Return Me._max_unit
            End Get
            Set(ByVal value As String)
                If Me._max_unit <> value Then
                    Me._max_unit = value
                End If
            End Set
        End Property

        Public Property FlexBenCode() As String
            Get
                Return Me._flx_ben_code
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_code <> value Then
                    Me._flx_ben_code = value
                End If
            End Set
        End Property

        Public Property MaxAmount() As String
            Get
                Return Me._max_amount
            End Get
            Set(ByVal value As String)
                If Me._max_amount <> value Then
                    Me._max_amount = value
                End If
            End Set
        End Property

        Public Property ReconcileMethod() As String
            Get
                Return Me._reconcile_method
            End Get
            Set(ByVal value As String)
                If Me._reconcile_method <> value Then
                    Me._reconcile_method = value
                End If
            End Set
        End Property

        Public Property FlxIntgrtnFlag() As Boolean
            Get
                Return Me._flex_integration_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._flex_integration_flag <> value Then
                    Me._flex_integration_flag = value
                End If
            End Set
        End Property

        Public Property AutoContFlag() As Boolean
            Get
                Return Me._auto_contribution_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._auto_contribution_flag <> value Then
                    Me._auto_contribution_flag = value
                End If
            End Set
        End Property

        Public Property AllowOvrDrftFlag() As Boolean
            Get
                Return Me._allow_overdraft_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._allow_overdraft_flag <> value Then
                    Me._allow_overdraft_flag = value
                End If
            End Set
        End Property

        Public Property AllowRolOvrFlag() As Boolean
            Get
                Return Me._allow_rollover_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._allow_rollover_flag <> value Then
                    Me._allow_rollover_flag = value
                End If
            End Set
        End Property

        Public Property AllowDifCycFlag() As Boolean
            Get
                Return Me._allow_diff_cycle_type_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._allow_diff_cycle_type_flag <> value Then
                    Me._allow_diff_cycle_type_flag = value
                End If
            End Set
        End Property

        Public Property DebitCardIntFlag() As Boolean
            Get
                Return Me._debit_card_interface_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._debit_card_interface_flag <> value Then
                    Me._debit_card_interface_flag = value
                End If
            End Set
        End Property

        Public Property CreditCardIntFlag() As Boolean
            Get
                Return Me._credit_card_payment_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._credit_card_payment_flag <> value Then
                    Me._credit_card_payment_flag = value
                End If
            End Set
        End Property

        Public Property ExtDosDays() As String
            Get
                Return Me._ext_dos_days
            End Get
            Set(ByVal value As String)
                If Me._ext_dos_days <> value Then
                    Me._ext_dos_days = value
                End If
            End Set
        End Property

        Public Property ExtSubmsnDays() As String
            Get
                Return Me._ext_submission_days
            End Get
            Set(ByVal value As String)
                If Me._ext_submission_days <> value Then
                    Me._ext_submission_days = value
                End If
            End Set
        End Property

        Public Property ProcessOrder() As String
            Get
                Return Me._process_order
            End Get
            Set(ByVal value As String)
                If Me._process_order <> value Then
                    Me._process_order = value
                End If
            End Set
        End Property

        Public Property AcceptAssgnmt() As String
            Get
                Return Me._accept_assignment
            End Get
            Set(ByVal value As String)
                If Me._accept_assignment <> value Then
                    Me._accept_assignment = value
                End If
            End Set
        End Property

        Public Property PlnId() As String
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As String)
                If Me._pln_id <> value Then
                    Me._pln_id = value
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

    '' Query to get Plan Claim Info based on the Plan
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanClaimInfo(ByVal PlnID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim drPlanClaimInfo As OracleDataReader
        Dim PlanClaimInfo As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            PlanClaimInfo = "ERROR|Session Expired"
            Return PlanClaimInfo
        End If

        Try
            con.Open()

            Dim PlanClaimInfoQry As String = " SELECT " & _
                                                    "  flex_manual_pay_type " & _
                                                    " , ba.bnk_acc_code  " & _
                                                    " , flex_debit_pay_type " & _
                                            " FROM " & _
                                                    " plan_claim_info pci " & _
                                                    " JOIN bank_accounts ba ON (ba.bnk_acc_id=pci.bnk_acc_id)  " & _
                                            " WHERE " & _
                                                    " pci.pln_id = " & PlnID

            cmd = New OracleCommand(PlanClaimInfoQry, con)
            drPlanClaimInfo = cmd.ExecuteReader

            If drPlanClaimInfo.HasRows Then
                drPlanClaimInfo.Read()
                PlanClaimInfo = "SUCCESS" + "|" + drPlanClaimInfo("flex_manual_pay_type") + "|" + drPlanClaimInfo("bnk_acc_code") + "|" + drPlanClaimInfo("flex_debit_pay_type")
                drPlanClaimInfo.Close()
            Else
                PlanClaimInfo = "SUCCESS" + "|" + "NORECORD"
            End If
            drPlanClaimInfo.Close()
            drPlanClaimInfo.Dispose()
        Catch ex As Exception
            PlanClaimInfo = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return PlanClaimInfo
    End Function

    '' Query to get Plan Flex Benefits Plan Types based on the Flex Benefit
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexBenPlanTypes(ByVal pln_flx_ben_id As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FlexBenefitPlanTypes)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daFlexBenPlnTypes As New OracleDataAdapter
        Dim dsFlexBenPlnTypes As New DataSet
        Dim FlxPlanTypItem As New FlexBenefitPlanTypes
        Dim FlexPlanTypList As New System.Collections.Generic.List(Of FlexBenefitPlanTypes)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            FlxPlanTypItem = New FlexBenefitPlanTypes
            FlxPlanTypItem.ErrMsg = "Session Expired"
            FlexPlanTypList.Add(FlxPlanTypItem)
            Return FlexPlanTypList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " pln_flx_ben_id ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            FilterExprVal = GetFilterExpression(expression)
            If l_FilterExpresn <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + l_FilterExpresn.ToUpper
            Else
                If FilterExprVal <> "" Then
                    l_FilterExpresn = " AND " + FilterExprVal
                End If
            End If
        Next

        Try
            con.Open()

            Dim PlanPayrolCycleQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                            " SELECT " & _
                                                                     " fbpt.flx_ben_typ_id " & _
                                                                     " , fbpt.allow_copay       AllowCopay " & _
                                                                     " , fbpt.allow_deductible  AllowDedble " & _
                                                                     " , fbpt.pln_typ_id " & _
                                                                     " , pt.pln_typ_code    PlnTypCode " & _
                                                                     " , pt.description " & _
                                                                     " , fbpt.pln_flx_ben_id " & _
                                                              " FROM " & _
                                                                     " flex_benefit_plan_types	fbpt " & _
                                                                     " JOIN plan_types		pt	ON (pt.pln_typ_id = fbpt.pln_typ_id) " & _
                                                             " WHERE " & _
                                                                     " fbpt.pln_flx_ben_id = " & pln_flx_ben_id &
                                                  " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanPayrolCycleQry, con)
            daFlexBenPlnTypes.SelectCommand = cmd
            daFlexBenPlnTypes.Fill(dsFlexBenPlnTypes)

            If dsFlexBenPlnTypes.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsFlexBenPlnTypes.Tables(0).Rows
                    FlxPlanTypItem = New FlexBenefitPlanTypes
                    FlxPlanTypItem.PlnFlxBenID = dr("pln_flx_ben_id").ToString
                    FlxPlanTypItem.PlnTypCode = dr("PlnTypCode").ToString
                    FlxPlanTypItem.Description = dr("description").ToString
                    FlxPlanTypItem.PlnTypId = dr("pln_typ_id").ToString
                    FlxPlanTypItem.FlxBenTypId = dr("flx_ben_typ_id").ToString
                    FlxPlanTypItem.AllowCopay = (dr("AllowCopay").ToString = "Y")
                    FlxPlanTypItem.AllowDedble = (dr("AllowDedble").ToString = "Y")
                    FlxPlanTypItem.RowCount = dr("rows_count").ToString
                    FlxPlanTypItem.ErrMsg = "SUCCESS"
                    FlexPlanTypList.Add(FlxPlanTypItem)
                Next
            Else
                FlxPlanTypItem = New FlexBenefitPlanTypes
                FlxPlanTypItem.ErrMsg = "NORECORD"
                FlexPlanTypList.Add(FlxPlanTypItem)
            End If

        Catch ex As Exception
            FlxPlanTypItem = New FlexBenefitPlanTypes
            FlxPlanTypItem.ErrMsg = ex.Message.Replace("""", "'")
            FlexPlanTypList.Add(FlxPlanTypItem)
        Finally
            dsFlexBenPlnTypes.Clear()
            daFlexBenPlnTypes.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlexPlanTypList
    End Function

    Public Class FlexBenefitPlanTypes
        Private _pln_flx_ben_id As Int32
        Private _flx_ben_typ_id As String
        Private _pln_typ_code As String
        Private _description As String
        Private _allow_copay As Boolean
        Private _allow_deductible As Boolean
        Private _pln_typ_id As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnFlxBenID() As Int32
            Get
                Return Me._pln_flx_ben_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_flx_ben_id <> value Then
                    Me._pln_flx_ben_id = value
                End If
            End Set
        End Property

        Public Property FlxBenTypId() As Int32
            Get
                Return Me._flx_ben_typ_id
            End Get
            Set(ByVal value As Int32)
                If Me._flx_ben_typ_id <> value Then
                    Me._flx_ben_typ_id = value
                End If
            End Set
        End Property

        Public Property AllowCopay() As Boolean
            Get
                Return Me._allow_copay
            End Get
            Set(ByVal value As Boolean)
                If Me._allow_copay <> value Then
                    Me._allow_copay = value
                End If
            End Set
        End Property

        Public Property PlnTypCode() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property AllowDedble() As Boolean
            Get
                Return Me._allow_deductible
            End Get
            Set(ByVal value As Boolean)
                If Me._allow_deductible <> value Then
                    Me._allow_deductible = value
                End If
            End Set
        End Property

        Public Property PlnTypId() As String
            Get
                Return Me._pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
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

    '' Query to get Flex Benefits Inel Codes based on the Plan Flex Benefits
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexBenInelCodes(ByVal pln_flx_ben_id As String, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FlexPlanInelCode)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daFlexIneCode As New OracleDataAdapter
        Dim dsFlexIneCode As New DataSet
        Dim FlxIneCoItem As New FlexPlanInelCode
        Dim FlexIneCodeList As New System.Collections.Generic.List(Of FlexPlanInelCode)
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            FlxIneCoItem = New FlexPlanInelCode
            FlxIneCoItem.ErrMsg = "Session Expired"
            FlexIneCodeList.Add(FlxIneCoItem)
            Return FlexIneCodeList
        End If
        sortExp = " ORDER BY " & If(sortExp = String.Empty, " flx_ine_id ", sortExp)


        For Each expression As GridFilterExpression In filterExplist
            FilterExprVal = GetFilterExpression(expression)
            If l_FilterExpresn <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + l_FilterExpresn.ToUpper
            Else
                If FilterExprVal <> "" Then
                    l_FilterExpresn = " AND " + FilterExprVal
                End If
            End If
        Next

        Try
            con.Open()

            Dim PlanPayrolCycleQry As String = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                        " q.* " & _
                                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                                " SELECT " & _
                                                                         " flx_ine_id " & _
                                                                         " , ic.ine_comment cment " & _
                                                                         " , fpic.ine_id " & _
                                                                         " , fpic.pln_flx_ben_id " & _
                                                                         " , ic.ine_code    IneCode " & _
                                                                  " FROM " & _
                                                                         " flex_payable_inel_codes	fpic " & _
                                                                         " JOIN ineligible_codes		ic	ON (ic.ine_id = fpic.ine_id) " & _
                                                                 " WHERE " & _
                                                                         " fpic.pln_flx_ben_id = " & pln_flx_ben_id &
                                                      " ) q  WHERE  1 = 1 " & l_FilterExpresn.ToUpper & ")"

            cmd = New OracleCommand(PlanPayrolCycleQry, con)
            daFlexIneCode.SelectCommand = cmd
            daFlexIneCode.Fill(dsFlexIneCode)

            If dsFlexIneCode.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsFlexIneCode.Tables(0).Rows
                    FlxIneCoItem = New FlexPlanInelCode
                    FlxIneCoItem.PlnFlxBenID = dr("pln_flx_ben_id").ToString
                    FlxIneCoItem.IneCode = dr("IneCode").ToString
                    FlxIneCoItem.cment = dr("cment").ToString
                    FlxIneCoItem.IneId = dr("ine_id").ToString
                    FlxIneCoItem.FlxIneId = dr("flx_ine_id").ToString
                    FlxIneCoItem.RowCount = dr("rows_count").ToString
                    FlxIneCoItem.ErrMsg = "SUCCESS"
                    FlexIneCodeList.Add(FlxIneCoItem)
                Next
            Else
                FlxIneCoItem = New FlexPlanInelCode
                FlxIneCoItem.ErrMsg = "NORECORD"
                FlexIneCodeList.Add(FlxIneCoItem)
            End If

        Catch ex As Exception
            FlxIneCoItem = New FlexPlanInelCode
            FlxIneCoItem.ErrMsg = ex.Message.Replace("""", "'")
            FlexIneCodeList.Add(FlxIneCoItem)
        Finally
            dsFlexIneCode.Clear()
            daFlexIneCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlexIneCodeList
    End Function

    Public Class FlexPlanInelCode
        Private _pln_flx_ben_id As Int32
        Private _flx_ine_id As String
        Private _ine_code As String
        Private _comment As String
        Private _ine_id As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property PlnFlxBenID() As Int32
            Get
                Return Me._pln_flx_ben_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_flx_ben_id <> value Then
                    Me._pln_flx_ben_id = value
                End If
            End Set
        End Property

        Public Property FlxIneId() As Int32
            Get
                Return Me._flx_ine_id
            End Get
            Set(ByVal value As Int32)
                If Me._flx_ine_id <> value Then
                    Me._flx_ine_id = value
                End If
            End Set
        End Property

        Public Property IneCode() As String
            Get
                Return Me._ine_code
            End Get
            Set(ByVal value As String)
                If Me._ine_code <> value Then
                    Me._ine_code = value
                End If
            End Set
        End Property

        Public Property cment() As String
            Get
                Return Me._comment
            End Get
            Set(ByVal value As String)
                If Me._comment <> value Then
                    Me._comment = value
                End If
            End Set
        End Property


        Public Property IneId() As String
            Get
                Return Me._ine_id
            End Get
            Set(ByVal value As String)
                If Me._ine_id <> value Then
                    Me._ine_id = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CalculatePeriod(ByVal TermDate As String, ByVal EffDate As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCalculate As New OracleCommand
        Dim result As String = "SUCCESS|"

        Try

            Dim Query As String = " SELECT " & _
                                           " ROUND(months_between ( to_date('" & TermDate & "') + 1, to_date( '" & EffDate & "' )), 2)  " & _
                                " FROM " & _
                                          " dual"

            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            result = result + cmdCalculate.ExecuteScalar().ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try

        Return result
    End Function

    '' Query given by Kumar
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManagePlan(ByVal PlanId As String, ByVal GrpId As String, ByVal PlnTypID As String, ByVal PlnNum As String, ByVal FundTypID As String, ByVal RateType As String, ByVal EffDate As String, ByVal TermDate As String, ByVal Descp As String, ByVal Secondary As String, ByVal IDCdFlg As String, ByVal SalReqFlg As String, ByVal AgeDet As String, ByVal BillFlg As String, ByVal PolNum As String, ByVal PortDes As String, ByVal ExtPlnNum As String, ByVal PortEnrFlg As String, ByVal GndFtherdFlg As String, ByVal HDHPFlg As String, ByVal status As String, ByVal Mode As String, ByVal AcaRepFlg As String, ByVal CerpassGrpNum As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, PLN_ID As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Planquery As String = ""
        Dim l_Message As String = ""

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                If Mode = "INSERT" Then
                    Planquery = "BEGIN " &
                                      "  INSERT INTO  " &
                                                      "   plans (  " &
                                                                    " pln_typ_id  " &
                                                                    " , pln_num  " &
                                                                    " , rate_schedule_type  " &
                                                                    " , effective_date  " &
                                                                    " , termination_date  " &
                                                                    " , description  " &
                                                                    " , id_card_flag  " &
                                                                    " , salary_required_flag  " &
                                                                    " , pln_fnd_id  " &
                                                                    " , age_determination_type  " &
                                                                    " , non_billable_flag  " &
                                                                    " , policy_number  " &
                                                                    " , status  " &
                                                                    " , grp_id  " &
                                                                    " , portal_description  " &
                                                                    " , external_pln_num  " &
                                                                    " , portal_enroll_flag  " &
                                                                    " , grand_fathered_plan_flag  " &
                                                                    " , hdhp_flag  " &
                                                                    " , aca_reporting_flag " &
                                                                    " , secondary_insurance_flag " &
                                                                    " , cerpass_grp_num " &
                                                            " ) " &
                                                     "  VALUES ( " &
                                                                    " :P_PLN_TYP_ID " &
                                                                    ", :P_PLN_NUM " &
                                                                    ", :P_RATE_SCHEDULE_TYPE " &
                                                                    " ,:P_EFFECTIVE_DATE " &
                                                                    " ,:P_TERMINATION_DATE" &
                                                                    " ,:P_DESCRIPTION " &
                                                                    " ,:P_ID_CARD_FLAG" &
                                                                    " ,:P_SALARY_REQUIRED_FLAG" &
                                                                    " ,:P_PLN_FND_ID " &
                                                                    " ,:P_AGE_DETERMINATION_TYPE" &
                                                                    " ,:P_NON_BILLABLE_FLAG" &
                                                                    " ,:P_POLICY_NUMBER" &
                                                                    " ,:P_STATUS" &
                                                                    " ,:P_GRP_ID" &
                                                                    " ,:P_PORTAL_DESCRIPTION" &
                                                                    " ,:P_EXTERNAL_PLN_NUM" &
                                                                    " ,:P_PORTAL_ENROLL_FLAG" &
                                                                    " ,:P_GRAND_FATHERED_PLAN_FLAG" &
                                                                    " ,:P_HDHP_FLAG" &
                                                                    " ,:P_ACA_REPORTING_FLAG " &
                                                                    " ,:P_SECONDARY_INSURANCE_FLAG " &
                                                                    " ,:P_CERPASS_GRP_NUM" &
                                                                " ) " &
                                                   " RETURNING  " &
                                                   " pln_id     " &
                                                   " INTO " &
                                                                " :P_PLN_ID ; " &
                                                                " :P_MESSAGE :='SUCCESS'; " &
                                                   " EXCEPTION  " &
                                                                "   WHEN OTHERS THEN " &
                                                                " :P_MESSAGE := SQLERRM ; " &
                                                                " ROLLBACK ; " &
                                                   "  END ; "
                ElseIf Mode = "UPDATE" Then
                    Planquery = "BEGIN " &
                                       " UPDATE " &
                                                           "   plans  " &
                                                  " SET    " &
                                                           " pln_num  = :P_PLN_NUM" &
                                                           " , description  = :P_DESCRIPTION" &
                                                           " , id_card_flag = :P_ID_CARD_FLAG " &
                                                           " , salary_required_flag= :P_SALARY_REQUIRED_FLAG  " &
                                                           " , pln_fnd_id = :P_PLN_FND_ID " &
                                                           " , age_determination_type = :P_AGE_DETERMINATION_TYPE " &
                                                           " , non_billable_flag = :P_NON_BILLABLE_FLAG " &
                                                           " , policy_number = :P_POLICY_NUMBER " &
                                                           " , status = :P_STATUS " &
                                                           " , grp_id = :P_GRP_ID " &
                                                           " , portal_description = :P_PORTAL_DESCRIPTION  " &
                                                           " , external_pln_num  = :P_EXTERNAL_PLN_NUM" &
                                                           " , portal_enroll_flag = :P_PORTAL_ENROLL_FLAG " &
                                                           " , grand_fathered_plan_flag = :P_GRAND_FATHERED_PLAN_FLAG " &
                                                           " , hdhp_flag = :P_HDHP_FLAG " &
                                                           " , aca_reporting_flag = :P_ACA_REPORTING_FLAG " &
                                                           " , secondary_insurance_flag = :P_SECONDARY_INSURANCE_FLAG " &
                                                           " , cerpass_grp_num = :P_CERPASS_GRP_NUM" &
                                                   " WHERE " &
                                                           " pln_id= :P_PLN_ID ; " &
                                                   " :P_MESSAGE :='SUCCESS'; " &
                               " EXCEPTION  " &
                               "   WHEN OTHERS THEN " &
                               " :P_MESSAGE := SQLERRM ; " &
                               " ROLLBACK ; " &
                       "  END ; "
                End If

                cmd = New OracleCommand(Planquery, con)
                cmd.CommandType = Data.CommandType.Text
                If Mode = "INSERT" Then
                    cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number, 10).Value = PlnTypID
                    cmd.Parameters.Add("P_RATE_SCHEDULE_TYPE", OracleType.VarChar, 10).Value = RateType
                    cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(EffDate)
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(TermDate)
                End If

                cmd.Parameters.Add("P_PLN_NUM", OracleType.VarChar, 10).Value = PlnNum
                cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = Descp.ToUpper
                cmd.Parameters.Add("P_SECONDARY_INSURANCE_FLAG", OracleType.VarChar, 1).Value = Secondary
                cmd.Parameters.Add("P_ID_CARD_FLAG", OracleType.VarChar, 1).Value = IIf(IDCdFlg = True, "Y", "N")
                cmd.Parameters.Add("P_SALARY_REQUIRED_FLAG", OracleType.VarChar, 1).Value = IIf(SalReqFlg = True, "Y", "N")
                cmd.Parameters.Add("P_PLN_FND_ID", OracleType.Number, 10).Value = FundTypID
                cmd.Parameters.Add("P_AGE_DETERMINATION_TYPE", OracleType.VarChar, 1).Value = AgeDet
                cmd.Parameters.Add("P_NON_BILLABLE_FLAG", OracleType.VarChar, 1).Value = IIf(BillFlg = True, "Y", "N")
                cmd.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = PolNum.ToUpper
                cmd.Parameters.Add("P_ACA_REPORTING_FLAG", OracleType.VarChar, 1).Value = IIf(AcaRepFlg = True, "Y", "N")
                If Mode = "INSERT" Then
                    cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = "NEW"
                Else
                    cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = status
                End If

                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpId
                cmd.Parameters.Add("P_PORTAL_DESCRIPTION", OracleType.VarChar, 512).Value = PortDes.ToUpper
                cmd.Parameters.Add("P_EXTERNAL_PLN_NUM", OracleType.VarChar, 10).Value = ExtPlnNum
                cmd.Parameters.Add("P_PORTAL_ENROLL_FLAG", OracleType.VarChar, 1).Value = IIf(PortEnrFlg = True, "Y", "N")
                cmd.Parameters.Add("P_GRAND_FATHERED_PLAN_FLAG", OracleType.VarChar, 1).Value = IIf(GndFtherdFlg = True, "Y", "N")
                cmd.Parameters.Add("P_HDHP_FLAG", OracleType.VarChar, 1).Value = IIf(HDHPFlg = True, "Y", "N")
                cmd.Parameters.Add("P_CERPASS_GRP_NUM", OracleType.VarChar, 10).Value = CerpassGrpNum
                PLN_ID = New OracleParameter("P_PLN_ID", OracleType.Number, 10)
                PLN_ID.Direction = Data.ParameterDirection.InputOutput
                If PlanId = "" Then
                    PLN_ID.Value = DBNull.Value
                Else
                    PLN_ID.Value = PlanId
                End If
                cmd.Parameters.Add(PLN_ID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()  'Added by Manoharan on 15-apr-2020
                If ErrMsg.Value.ToString = "SUCCESS" Then
                    l_Message = "SUCCESS" + "|" + PLN_ID.Value.ToString
                Else
                    l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
                End If
            End If

            If Mode = "DELETE" Then
                Planquery = "DELETE FROM plans WHERE pln_id=" & PlanId & ""
                cmd = New OracleCommand(Planquery, con)
                cmd.ExecuteNonQuery()
                l_Message = "SUCCESS"
            End If

        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Message
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function IDCardValidation(ByVal plnTypID As String, ByVal IDCardFlag As Boolean) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS|"
        Dim l_ConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            retMsg = "ERROR|Session Expired"
            Return retMsg
        End If

        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = " SELECT count(*) FROM txn_plan_types WHERE pln_typ_id=" & plnTypID & " AND txn_type = 'C'"
            cmd = New OracleCommand(query, con)
            Dim plnParticipantsCount As String = cmd.ExecuteScalar.ToString

            If plnParticipantsCount = 0 And IDCardFlag = True Then
                retMsg = retMsg + "ALERT"
            Else
                retMsg = retMsg + "CONFIRM"
            End If

        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function

    ''Named routine was given by  Shankari
    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_plan_network(ByVal PlanId As String, ByVal pty_id As String, ByVal PlnNetID As String, ByVal Mode As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanNetquery As String = ""
        Dim l_Message As String = ""

        Try
            con.Open()
            If Mode = "INSERT" Then
                PlanNetquery = " BEGIN " & _
                                        " 	INSERT INTO " & _
                                        " 		plan_provider_networks ( " & _
                                        " 			pty_id " & _
                                        " 			, pln_id " & _
                                        " 			) " & _
                                        " 		SELECT " & _
                                        " 			pty_id " & _
                                        " 			, :P_PLN_ID " & _
                                        " 		FROM " & _
                                        " 			parties " & _
                                        " 		WHERE " & _
                                        " 			pty_id IN (" & pty_id & ") ; " & _
                                        " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                        " 	WHEN OTHERS THEN " & _
                                        " 		:P_MESSAGE := SQLERRM ; " & _
                                        " 		ROLLBACK ; " & _
                                        " END ; "

                cmd = New OracleCommand(PlanNetquery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = PlanId
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
                If ErrMsg.Value.ToString = "SUCCESS" Then
                    l_Message = "SUCCESS"
                Else
                    l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
                End If
            End If
            If Mode = "DELETE" Then
                PlanNetquery = "DELETE FROM plan_provider_networks WHERE pln_net_id=" & PlnNetID & ""
                cmd = New OracleCommand(PlanNetquery, con)
                cmd.ExecuteNonQuery()
                l_Message = "SUCCESS"
            End If

        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Message
    End Function

    ''Named routine was given by  Shankari
    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_plan_coverage(ByVal PlanId As String, ByVal cvg_typ_id As String, ByVal PlncvgId As String, ByVal mode As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanCvgquery As String = ""
        Dim l_Message As String = ""

        Try
            con.Open()
            If mode = "INSERT" Then
                PlanCvgquery = " BEGIN " & _
                                    " 	INSERT INTO " & _
                                    " 		plan_coverage_types  ( " & _
                                    " 			cvg_typ_id " & _
                                    " 			, pln_id " & _
                                    " 			) " & _
                                    " 		SELECT " & _
                                    " 			cvg_typ_id " & _
                                    " 			, :P_PLN_ID " & _
                                    " 		FROM " & _
                                    " 			coverage_types " & _
                                    " 		WHERE " & _
                                    " 			cvg_typ_id IN (" & cvg_typ_id & ") ; " & _
                                    " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                    " 	WHEN OTHERS THEN " & _
                                    " 		:P_MESSAGE := SQLERRM ; " & _
                                    " 		ROLLBACK ; " & _
                                    " END ; "


                cmd = New OracleCommand(PlanCvgquery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = PlanId
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
                If ErrMsg.Value.ToString = "SUCCESS" Then
                    l_Message = "SUCCESS"
                Else
                    l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
                End If

            End If

            If mode = "DELETE" Then
                PlanCvgquery = "DELETE FROM plan_coverage_types WHERE pln_cvg_id=" & PlncvgId & ""
                cmd = New OracleCommand(PlanCvgquery, con)
                cmd.ExecuteNonQuery()
                l_Message = "SUCCESS"
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Message
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_plan_carriers(ByVal PlanId As String, ByVal PtyId As String, ByVal car_typ_id As String, ByVal PlnCarId As String, ByVal EffDate As String, ByVal TermDate As String, ByVal mode As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""
        Dim PLN_CAR_ID As New OracleParameter
        Try

            con.Open()
            Dim PlaCarrierquery As String = " BEGIN " & _
                                      " IF  :P_MODE = 'INSERT' THEN " & _
                                          " INSERT INTO  " & _
                                                   " plan_carriers " & _
                                                   " ( " & _
                                                   " car_typ_id " & _
                                                   " , pty_id " & _
                                                   " , effective_date " & _
                                                   " , termination_date " & _
                                                   " , pln_id  " & _
                                                   " ) " & _
                                      "  VALUES " & _
                                                   " ( " & _
                                                   "   :P_CAR_TYP_ID " & _
                                                   " , :P_PTY_ID " & _
                                                   " , :P_EFFECTIVE_DATE " & _
                                                   " , :P_TERMINATION_DATE " & _
                                                   " , :P_PLN_ID " & _
                                                   " ) " & _
                                      " RETURNING  " & _
                                                    " PLN_CAR_ID " & _
                                                    " INTO " & _
                                                                " :P_PLN_CAR_ID ; " & _
                                     " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                          " UPDATE " & _
                                                    " plan_carriers " & _
                                          " SET " & _
                                               "  effective_date   = :P_EFFECTIVE_DATE " & _
                                               " , termination_date = :P_TERMINATION_DATE " & _
                                      " WHERE " & _
                                            " pln_car_id = :P_PLN_CAR_ID ; " & _
                                     " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                 " DELETE FROM plan_carriers WHERE pln_car_id = :P_PLN_CAR_ID ; " & _
                                     " END IF; " & _
                                              " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                              " :P_MESSAGE := SQLERRM  ; " & _
                                               " ROLLBACK ; " & _
                                    " END; "
            cmd = New OracleCommand(PlaCarrierquery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(PlanId = "", DBNull.Value, PlanId)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(PtyId = "", DBNull.Value, PtyId)
            cmd.Parameters.Add("P_CAR_TYP_ID", OracleType.Number, 10).Value = IIf(car_typ_id = "", DBNull.Value, car_typ_id)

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

            PLN_CAR_ID = New OracleParameter("P_PLN_CAR_ID", OracleType.Number, 10)
            PLN_CAR_ID.Direction = Data.ParameterDirection.InputOutput

            If PlnCarId = "" Then
                PLN_CAR_ID.Value = DBNull.Value
            Else
                PLN_CAR_ID.Value = PlnCarId
            End If

            cmd.Parameters.Add(PLN_CAR_ID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + PLN_CAR_ID.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_aca_coverages(ByVal PlanId As String, ByVal ACACvgId As String, ByVal PlnACACvgId As String, ByVal EffDate As String, ByVal TermDate As String, ByVal mode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanACACvgQuery As String = ""
        Dim l_Message As String = ""
        Dim PLN_ACA_COV_ID As New OracleParameter
        Try

            con.Open()
            PlanACACvgQuery = " BEGIN " & _
                                      " IF  :P_MODE = 'INSERT' THEN " & _
                                          " INSERT INTO  " & _
                                                   " plan_aca_coverages " & _
                                                   " ( " & _
                                                   " aca_cov_id " & _
                                                   " , effective_date " & _
                                                   " , termination_date " & _
                                                   " , pln_id  " & _
                                                   " ) " & _
                                      "  VALUES " & _
                                                   " ( " & _
                                                   "   :P_ACA_COV_ID " & _
                                                   " , :P_EFFECTIVE_DATE " & _
                                                   " , :P_TERMINATION_DATE " & _
                                                   " , :P_PLN_ID " & _
                                                   " ) " & _
                                      " RETURNING  " & _
                                                    " PLN_ACA_COV_ID " & _
                                                    " INTO " & _
                                                                " :P_PLN_ACA_COV_ID ; " & _
                                     " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                           " UPDATE " & _
                                                    " plan_aca_coverages " & _
                                              " SET " & _
                                                    "  effective_date   = :P_EFFECTIVE_DATE " & _
                                                    " , termination_date = :P_TERMINATION_DATE " & _
                                          " WHERE " & _
                                                " pln_aca_cov_id = :P_PLN_ACA_COV_ID ; " & _
                                     " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                 " DELETE FROM plan_aca_coverages WHERE pln_aca_cov_id = :P_PLN_ACA_COV_ID ; " & _
                                     " END IF; " & _
                                              " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                              " :P_MESSAGE := SQLERRM  ; " & _
                                              " ROLLBACK ; " & _
                                    " END; "
            cmd = New OracleCommand(PlanACACvgQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(PlanId = "", DBNull.Value, PlanId)
            cmd.Parameters.Add("P_ACA_COV_ID", OracleType.Number, 10).Value = IIf(ACACvgId = "", DBNull.Value, ACACvgId)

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

            PLN_ACA_COV_ID = New OracleParameter("P_PLN_ACA_COV_ID", OracleType.Number, 10)
            PLN_ACA_COV_ID.Direction = Data.ParameterDirection.InputOutput

            If PlnACACvgId = "" Then
                PLN_ACA_COV_ID.Value = DBNull.Value
            Else
                PLN_ACA_COV_ID.Value = PlnACACvgId
            End If

            cmd.Parameters.Add(PLN_ACA_COV_ID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + PLN_ACA_COV_ID.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_plan_contacts(ByVal PlanId As String, ByVal con_pty_Id As String, ByVal con_typ_id As String, ByVal ConId As String, ByVal EffDate As String, ByVal TermDate As String, ByVal mode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""
        Dim CON_ID As New OracleParameter
        Try

            con.Open()
            Dim PlanContactQry As String = " BEGIN " & _
                                      " IF  :P_MODE = 'INSERT' THEN " & _
                                          " INSERT INTO  " & _
                                                   " contacts " & _
                                                   " ( " & _
                                                   " con_typ_id " & _
                                                   " , contact_pty_id " & _
                                                   " , effective_date " & _
                                                   " , termination_date " & _
                                                   " , pln_id  " & _
                                                   " ) " & _
                                         "  VALUES " & _
                                                   " ( " & _
                                                   "   :P_CON_TYP_ID " & _
                                                   " , :P_CONTACT_PTY_ID " & _
                                                   " , :P_EFFECTIVE_DATE " & _
                                                   " , :P_TERMINATION_DATE " & _
                                                   " , :P_PLN_ID " & _
                                                   " ) " & _
                                      " RETURNING  " & _
                                                    " CON_ID " & _
                                                    " INTO " & _
                                                                " :P_CON_ID ; " & _
                                     " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                           " UPDATE " & _
                                                    " contacts " & _
                                              " SET " & _
                                                    "  effective_date   = :P_EFFECTIVE_DATE " & _
                                                    " , termination_date = :P_TERMINATION_DATE " & _
                                      " WHERE " & _
                                            " con_id = :P_CON_ID ; " & _
                                     " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                 " DELETE FROM contacts WHERE con_id = :P_CON_ID ; " & _
                                     " END IF; " & _
                                              " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                              " :P_MESSAGE := SQLERRM  ; " & _
                                              " ROLLBACK ; " & _
                                    " END; "
            cmd = New OracleCommand(PlanContactQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(PlanId = "", DBNull.Value, PlanId)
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

            CON_ID = New OracleParameter("P_CON_ID", OracleType.Number, 10)
            CON_ID.Direction = Data.ParameterDirection.InputOutput

            If ConId = "" Then
                CON_ID.Value = DBNull.Value
            Else
                CON_ID.Value = ConId
            End If

            cmd.Parameters.Add(CON_ID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()           ' Added by Manoharan on 15-apr-2020
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + CON_ID.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_plan_contact_info(ByVal ConId As String, ByVal con_info_Id As String, ByVal con_con_id As String, ByVal mode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, cont_cont_id As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""

        Try

            con.Open()
            Dim PlanContactInfoQry As String = " BEGIN " & _
                                      " IF  :P_MODE = 'INSERT' THEN " & _
                                          " INSERT INTO  " & _
                                                   " contact_contact_info " & _
                                                   " ( " & _
                                                   " con_inf_id " & _
                                                   " , con_id " & _
                                                   " ) " & _
                                      "  VALUES " & _
                                                   " ( " & _
                                                   "   :P_CON_INF_ID " & _
                                                   " , :P_CON_ID " & _
                                                   " ) " & _
                                      " RETURNING  " & _
                                                    " con_con_id " & _
                                                    " INTO " & _
                                                                " :P_CON_CON_ID ; " & _
                                     " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                 " DELETE FROM contact_contact_info WHERE con_con_id = :P_CON_CON_ID ; " & _
                                     " END IF; " & _
                                              " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                              " :P_MESSAGE := SQLERRM  ; " & _
                                              " ROLLBACK ; " & _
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

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + cont_cont_id.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_altkeys(ByVal ObjInsXml As String, ByVal pln_Id As String, ByVal ObjInsId As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, cont_cont_id As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""

        Try

            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(ObjInsXml)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim PlanAltKeysQry As String = " DECLARE " & _
                                                " l_clob               CLOB ; " & _
                                         " BEGIN " & _
                                                "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                                "   l_clob := :P_OBJ_INS_XML ; " & _
                                         " FOR rec IN " & _
                                                      " ( " & _
                                                " SELECT  " & _
                                                          "	TRIM(EXTRACTVALUE(VALUE(X),   '/AltKeys/EffectiveDate' )) 		effective_date " & _
                                                          "	, TRIM(EXTRACTVALUE(VALUE(X), '/AltKeys/ObjValId' ))		        obj_val_id " & _
                                                          "	, TRIM(EXTRACTVALUE(VALUE(X), '/AltKeys/TerminationDate'))	    termination_date " & _
                                                          "	, TRIM(EXTRACTVALUE(VALUE(X), '/AltKeys/Notes'))		        	notes " & _
                                                          "	, TRIM(EXTRACTVALUE(VALUE(X), '/AltKeys/ObjInsId'))		        obj_ins_id " & _
                                                          "	, TRIM(EXTRACTVALUE(VALUE(X), '/AltKeys/mode'))		            alt_mode " & _
                                                 "   FROM " & _
                                                          "	TABLE( XMLSEQUENCE ( XMLTYPE(l_clob). extract ('/Plans/AltKeys')))	X " & _
                                                         " ) " & _
                                            " LOOP " & _
                                      " IF  rec.alt_mode = 'INSERT' THEN " & _
                                          " INSERT INTO  " & _
                                                   " object_class_instances " & _
                                                   " ( " & _
                                                   " effective_date " & _
                                                   " , termination_date " & _
                                                   " , notes  " & _
                                                   " , pln_id  " & _
                                                   " , obj_val_id " & _
                                                   " ) " & _
                                      "  VALUES " & _
                                                   " ( " & _
                                                    " rec.effective_date " & _
                                                   " , rec.termination_date " & _
                                                   " , rec.notes  " & _
                                                   " , :P_PLN_ID  " & _
                                                   " , rec.obj_val_id " &
                                                   " ) ; " & _
                                     " ELSIF rec.alt_mode = 'UPDATE' THEN " & _
                                                  "  UPDATE  " & _
                                                             " object_class_instances " & _
                                                    "  SET  " & _
                                                            " effective_date = rec.effective_date " & _
                                                            "	, termination_date = rec.termination_date " & _
                                                            "	, notes = rec.notes " & _
                                                            "   , obj_val_id = rec.obj_val_id " & _
                                                    " WHERE " & _
                                                            "   obj_ins_id = rec.obj_ins_id ; " & _
                                     " ELSIF rec.alt_mode = 'DELETE' THEN " & _
                                                 " DELETE FROM object_class_instances WHERE obj_ins_id =:P_OBJ_INS_ID ; " & _
                                     " END IF ; " & _
                                     " END LOOP ;" & _
                                              " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                              " :P_MESSAGE := SQLERRM  ; " & _
                                              " ROLLBACK ; " & _
                                    " END; "
            cmd = New OracleCommand(PlanAltKeysQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(pln_Id = "", DBNull.Value, pln_Id)
            cmd.Parameters.Add("P_OBJ_INS_XML", OracleType.Clob).Value = templob
            cmd.Parameters.Add("P_OBJ_INS_ID", OracleType.Number, 10).Value = IIf(ObjInsId = "", DBNull.Value, ObjInsId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
            l_Message = ErrMsg.Value.ToString

        Catch ex As Exception
            l_Message = ex.Message.Replace("""", "'").ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return l_Message

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_flex_benefits(ByVal PlanId As String, ByVal flx_ben_id As String, ByVal max_amount As String, ByVal max_unit As String, ByVal flex_integration_flag As String, ByVal allow_diff_cycle_type_flag As String, ByVal auto_contribution_flag As String, ByVal allow_overdraft_flag As String, ByVal allow_rollover_flag As String, ByVal ext_dos_days As String, ByVal ext_submission_days As String, ByVal reconcile_method As String, ByVal debit_card_interface_flag As String, ByVal credit_card_payment_flag As String, ByVal accept_assignment As String, ByVal process_order As String, ByVal pln_flx_ben_id As String, ByVal Mode As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim PlanFlexBenQry As String = ""
        Dim l_Message As String = ""
        Dim P_PLN_FLX_BEN_ID As New OracleParameter

        Try
            con.Open()
            If Mode <> "DELETE" Then
                PlanFlexBenQry = " DECLARE " & _
                                           " 	l_count	NUMBER ; " & _
                                " BEGIN " & _
                                        " 	IF :P_MODE <> 'DELETE' THEN " & _
                                        " 		IF :P_DEBIT_CARD_INTERFACE_FLAG = 'Y' THEN  " & _
                                        " 			SELECT COUNT(*) INTO l_count FROM flex_benefit_types WHERE flx_ben_id = :P_FLX_BEN_ID AND mbi_plan_type IS NOT NULL ; " & _
                                        " 			IF l_count = 0 THEN " & _
                                        " 				:P_MESSAGE := 'Debit Card Interface does not exist for this flex benefit.' ; " & _
                                        " 				RETURN ; " & _
                                        " 			END IF ; " & _
                                        " 		END IF ; " & _
                                        "  " & _
                                        " 	    IF (NVL(:P_EXT_DOS_DAYS , 0) > 0 AND NVL (:P_EXT_SUBMISSION_DAYS, 0) <= 0) OR (NVL (:P_EXT_DOS_DAYS , 0) <= 0 AND NVL (:P_EXT_SUBMISSION_DAYS, 0) > 0) THEN " & _
                                        " 		    :P_MESSAGE := 'Please enter both extension days' ; " & _
                                        " 		    RETURN ; " & _
                                        " 	    END IF ; " & _
                                        "  " & _
                                        " 	END IF ; " & _
                                        " 	IF :P_MODE = 'INSERT' THEN " & _
                                        " 		INSERT INTO " & _
                                        " 			plan_flex_benefits ( " & _
                                        " 				max_amount " & _
                                        "               , max_unit " & _
                                        " 				, flex_integration_flag " & _
                                        " 				, allow_diff_cycle_type_flag " & _
                                        " 				, auto_contribution_flag " & _
                                        " 				, allow_overdraft_flag " & _
                                        " 				, pln_id " & _
                                        " 				, flx_ben_id " & _
                                        " 				, allow_rollover_flag " & _
                                        " 				, ext_dos_days " & _
                                        " 				, ext_submission_days " & _
                                        " 				, reconcile_method " & _
                                        " 				, debit_card_interface_flag " & _
                                        " 				, credit_card_payment_flag " & _
                                        " 				, accept_assignment " & _
                                        " 				, process_order " & _
                                        " 				) " & _
                                        " 			VALUES ( " & _
                                        " 				:P_MAX_AMOUNT " & _
                                        "               , :P_MAX_UNIT " & _
                                        " 				, :P_FLEX_INTEGRATION_FLAG " & _
                                        " 				, :P_ALLOW_DIFF_CYCLE_TYPE_FLAG " & _
                                        " 				, :P_AUTO_CONTRIBUTION_FLAG " & _
                                        " 				, :P_ALLOW_OVERDRAFT_FLAG " & _
                                        " 				, :P_PLN_ID " & _
                                        " 				, :P_FLX_BEN_ID " & _
                                        " 				, :P_ALLOW_ROLLOVER_FLAG " & _
                                        " 				, :P_EXT_DOS_DAYS " & _
                                        " 				, :P_EXT_SUBMISSION_DAYS " & _
                                        " 				, :P_RECONCILE_METHOD " & _
                                        " 				, :P_DEBIT_CARD_INTERFACE_FLAG " & _
                                        " 				, :P_CREDIT_CARD_PAYMENT_FLAG " & _
                                        " 				, :P_ACCEPT_ASSIGNMENT " & _
                                        " 				, :P_PROCESS_ORDER " & _
                                        " 				) " & _
                                        " RETURNING       " & _
                                                          " pln_flx_ben_id     " & _
                                        " INTO " & _
                                                          " :P_PLN_FLX_BEN_ID ; " & _
                                        " 	ELSIF :P_MODE = 'UPDATE' THEN " & _
                                        " 		UPDATE " & _
                                        " 			plan_flex_benefits " & _
                                        " 		SET " & _
                                        " 			max_amount = :P_MAX_AMOUNT " & _
                                        "           , max_unit = :P_MAX_UNIT " & _
                                        " 			, flex_integration_flag = :P_FLEX_INTEGRATION_FLAG " & _
                                        " 			, allow_diff_cycle_type_flag = :P_ALLOW_DIFF_CYCLE_TYPE_FLAG " & _
                                        " 			, auto_contribution_flag = :P_AUTO_CONTRIBUTION_FLAG " & _
                                        " 			, allow_overdraft_flag = :P_ALLOW_OVERDRAFT_FLAG " & _
                                        " 			, allow_rollover_flag = :P_ALLOW_ROLLOVER_FLAG " & _
                                        " 			, ext_dos_days = :P_EXT_DOS_DAYS " & _
                                        " 			, ext_submission_days = :P_EXT_SUBMISSION_DAYS " & _
                                        " 			, reconcile_method = :P_RECONCILE_METHOD " & _
                                        " 			, debit_card_interface_flag = :P_DEBIT_CARD_INTERFACE_FLAG " & _
                                        " 			, credit_card_payment_flag = :P_CREDIT_CARD_PAYMENT_FLAG " & _
                                        " 			, accept_assignment = :P_ACCEPT_ASSIGNMENT " & _
                                        " 			, process_order = :P_PROCESS_ORDER " & _
                                        " 		WHERE " & _
                                        " 			pln_flx_ben_id = :P_PLN_FLX_BEN_ID ; " & _
                                        " 	END IF ; " & _
                                        "       :P_MESSAGE := 'SUCCESS'; " & _
                                        " EXCEPTION " & _
                                        " 	WHEN OTHERS THEN " & _
                                        " 		:P_MESSAGE := SQLERRM ; " & _
                                        "       ROLLBACK ; " & _
                                " END ; "

                cmd = New OracleCommand(PlanFlexBenQry, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MAX_AMOUNT", OracleType.Number, 12).Value = IIf(max_amount = "", DBNull.Value, max_amount)
                cmd.Parameters.Add("P_MAX_UNIT", OracleType.VarChar, 20).Value = max_unit
                cmd.Parameters.Add("P_RECONCILE_METHOD", OracleType.VarChar, 20).Value = reconcile_method

                If flex_integration_flag <> "" Then
                    cmd.Parameters.Add("P_FLEX_INTEGRATION_FLAG", OracleType.VarChar, 1).Value = IIf(flex_integration_flag = True, "Y", "N")
                End If
                If allow_diff_cycle_type_flag <> "" Then
                    cmd.Parameters.Add("P_ALLOW_DIFF_CYCLE_TYPE_FLAG", OracleType.VarChar, 1).Value = IIf(allow_diff_cycle_type_flag = True, "Y", "N")
                End If

                If auto_contribution_flag <> "" Then
                    cmd.Parameters.Add("P_AUTO_CONTRIBUTION_FLAG", OracleType.VarChar, 1).Value = IIf(auto_contribution_flag = True, "Y", "N")
                End If

                If allow_overdraft_flag <> "" Then
                    cmd.Parameters.Add("P_ALLOW_OVERDRAFT_FLAG", OracleType.VarChar, 1).Value = IIf(allow_overdraft_flag = True, "Y", "N")
                End If

                If allow_rollover_flag <> "" Then
                    cmd.Parameters.Add("P_ALLOW_ROLLOVER_FLAG", OracleType.VarChar, 1).Value = IIf(allow_rollover_flag = True, "Y", "N")
                End If

                cmd.Parameters.Add("P_EXT_SUBMISSION_DAYS", OracleType.Number, 10).Value = IIf(ext_submission_days = "", DBNull.Value, ext_submission_days)
                cmd.Parameters.Add("P_EXT_DOS_DAYS", OracleType.Number, 10).Value = IIf(ext_dos_days = "", DBNull.Value, ext_dos_days)

                If debit_card_interface_flag <> "" Then
                    cmd.Parameters.Add("P_DEBIT_CARD_INTERFACE_FLAG", OracleType.VarChar, 1).Value = IIf(debit_card_interface_flag = True, "Y", "N")
                End If

                If credit_card_payment_flag <> "" Then
                    cmd.Parameters.Add("P_CREDIT_CARD_PAYMENT_FLAG", OracleType.VarChar, 1).Value = IIf(credit_card_payment_flag = True, "Y", "N")
                End If

                cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Number, 10).Value = IIf(flx_ben_id = "", DBNull.Value, flx_ben_id)
                cmd.Parameters.Add("P_ACCEPT_ASSIGNMENT", OracleType.VarChar, 1).Value = accept_assignment
                cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(PlanId = "", DBNull.Value, PlanId)
                cmd.Parameters.Add("P_PROCESS_ORDER", OracleType.Number, 10).Value = IIf(process_order = "", DBNull.Value, process_order)
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)

                P_PLN_FLX_BEN_ID = New OracleParameter("P_PLN_FLX_BEN_ID", OracleType.Number, 10)
                P_PLN_FLX_BEN_ID.Direction = Data.ParameterDirection.InputOutput
                If pln_flx_ben_id = "" Then
                    P_PLN_FLX_BEN_ID.Value = DBNull.Value
                Else
                    P_PLN_FLX_BEN_ID.Value = pln_flx_ben_id
                End If

                cmd.Parameters.Add(P_PLN_FLX_BEN_ID)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()           ' Added by Manoharan on 15-apr-2020
                If ErrMsg.Value.ToString = "SUCCESS" Then
                    l_Message = "SUCCESS" + "|" + P_PLN_FLX_BEN_ID.Value.ToString
                Else
                    l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
                End If

            End If

            If Mode = "DELETE" Then
                PlanFlexBenQry = "DELETE FROM plan_flex_benefits WHERE pln_flx_ben_id = " & pln_flx_ben_id
                cmd = New OracleCommand(PlanFlexBenQry, con)
                cmd.ExecuteNonQuery()
                l_Message = "SUCCESS"
            End If

        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Message
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_plan_types(ByVal pln_typ_id As String, ByVal allow_copay As String, ByVal allow_deductible As String, ByVal pln_flx_ben_id As String, ByVal flx_ben_typ_id As String, ByVal Mode As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""
        Dim P_FLX_BEN_TYP_ID As New OracleParameter

        Try
            con.Open()
            Dim PlanTypequery As String = " DECLARE " & _
                                                    " 	l_count	NUMBER ; " & _
                                            " BEGIN " & _
                                                    "  " & _
                                                    " 	IF :P_MODE = 'INSERT' THEN " & _
                                                    " 		INSERT INTO " & _
                                                    " 			flex_benefit_plan_types ( " & _
                                                    " 				allow_copay " & _
                                                    "               , allow_deductible " & _
                                                    " 				, pln_typ_id " & _
                                                    " 				, pln_flx_ben_id " & _
                                                    " 				) " & _
                                                    " 			VALUES ( " & _
                                                    " 				:P_ALLOW_COPAY " & _
                                                    "               , :P_ALLOW_DEDUCTIBLE " & _
                                                    " 				, :P_PLN_TYP_ID " & _
                                                    " 				, :P_PLN_FLX_BEN_ID " & _
                                                    " 				) " & _
                                                    " RETURNING       " & _
                                                                      " flx_ben_typ_id     " & _
                                                    " INTO " & _
                                                                      " :P_FLX_BEN_TYP_ID ; " & _
                                                    " 	ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                    " 		UPDATE " & _
                                                    " 			flex_benefit_plan_types " & _
                                                    " 		SET " & _
                                                    " 			allow_copay = :P_ALLOW_COPAY " & _
                                                    "           , allow_deductible = :P_ALLOW_DEDUCTIBLE " & _
                                                    " 		WHERE " & _
                                                    " 			flx_ben_typ_id = :P_FLX_BEN_TYP_ID ; " & _
                                                    " 	ELSIF :P_MODE = 'DELETE' THEN " & _
                                                    " 		DELETE FROM flex_benefit_plan_types WHERE flx_ben_typ_id = :P_FLX_BEN_TYP_ID ; " & _
                                                    " 	END IF ; " & _
                                                    "       :P_MESSAGE := 'SUCCESS'; " & _
                                                    " EXCEPTION " & _
                                                    " 	WHEN OTHERS THEN " & _
                                                    " 		:P_MESSAGE := SQLERRM ; " & _
                                                    "       ROLLBACK ; " & _
                                            " END ; "

            cmd = New OracleCommand(PlanTypequery, con)
            cmd.CommandType = Data.CommandType.Text
            If allow_copay <> "" Then
                cmd.Parameters.Add("P_ALLOW_COPAY", OracleType.VarChar, 1).Value = IIf(allow_copay = True, "Y", "N")
            Else
                cmd.Parameters.Add("P_ALLOW_COPAY", OracleType.VarChar, 1).Value = "Y"
            End If
            If allow_deductible <> "" Then
                cmd.Parameters.Add("P_ALLOW_DEDUCTIBLE", OracleType.VarChar, 1).Value = IIf(allow_deductible = True, "Y", "N")
            Else
                cmd.Parameters.Add("P_ALLOW_DEDUCTIBLE", OracleType.VarChar, 1).Value = "Y"
            End If

            cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number, 10).Value = IIf(pln_typ_id = "", DBNull.Value, pln_typ_id)
            cmd.Parameters.Add("P_PLN_FLX_BEN_ID", OracleType.Number, 10).Value = IIf(pln_flx_ben_id = "", DBNull.Value, pln_flx_ben_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            P_FLX_BEN_TYP_ID = New OracleParameter("P_FLX_BEN_TYP_ID", OracleType.Number, 10)
            P_FLX_BEN_TYP_ID.Direction = Data.ParameterDirection.InputOutput
            If flx_ben_typ_id = "" Then
                P_FLX_BEN_TYP_ID.Value = DBNull.Value
            Else
                P_FLX_BEN_TYP_ID.Value = flx_ben_typ_id
            End If

            cmd.Parameters.Add(P_FLX_BEN_TYP_ID)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()           ' Added by Manoharan on 15-apr-2020
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + P_FLX_BEN_TYP_ID.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Message
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_delete_inel_codes(ByVal ine_id As String, ByVal pln_flx_ben_id As String, ByVal flx_ine_id As String, ByVal Mode As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Message As String = ""
        Dim P_FLX_INE_ID As New OracleParameter

        Try
            con.Open()
            Dim InelCodequery As String = " BEGIN " & _
                                                    "  " & _
                                                    " 	IF :P_MODE = 'INSERT' THEN " & _
                                                    " 		INSERT INTO " & _
                                                    " 			flex_payable_inel_codes ( " & _
                                                    " 				 ine_id " & _
                                                    " 				, pln_flx_ben_id " & _
                                                    " 				) " & _
                                                    " 			VALUES ( " & _
                                                    " 				 :P_INE_ID  " & _
                                                    " 				, :P_PLN_FLX_BEN_ID " & _
                                                    " 				) " & _
                                                    "           RETURNING       " & _
                                                    "                 flx_ine_id   " & _
                                                    "           INTO " & _
                                                    "                 :P_FLX_INE_ID ; " & _
                                                    " 	ELSIF :P_MODE = 'DELETE' THEN " & _
                                                    " 		DELETE FROM flex_payable_inel_codes WHERE flx_ine_id = :P_FLX_INE_ID ; " & _
                                                    " 	END IF ; " & _
                                                    "       :P_MESSAGE := 'SUCCESS'; " & _
                                                    " EXCEPTION " & _
                                                    " 	WHEN OTHERS THEN " & _
                                                    " 		:P_MESSAGE := SQLERRM ; " & _
                                                    "       ROLLBACK ; " & _
                                            " END ; "

            cmd = New OracleCommand(InelCodequery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_INE_ID", OracleType.Number, 10).Value = IIf(ine_id = "", DBNull.Value, ine_id)
            cmd.Parameters.Add("P_PLN_FLX_BEN_ID", OracleType.Number, 10).Value = IIf(pln_flx_ben_id = "", DBNull.Value, pln_flx_ben_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            P_FLX_INE_ID = New OracleParameter("P_FLX_INE_ID", OracleType.Number, 10)
            P_FLX_INE_ID.Direction = Data.ParameterDirection.InputOutput
            If flx_ine_id = "" Then
                P_FLX_INE_ID.Value = DBNull.Value
            Else
                P_FLX_INE_ID.Value = flx_ine_id
            End If

            cmd.Parameters.Add(P_FLX_INE_ID)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()           ' Added by Manoharan on 15-apr-2020
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_Message = "SUCCESS" + "|" + P_FLX_INE_ID.Value.ToString
            Else
                l_Message = "ERROR" + "|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            l_Message = "ERROR" + "|" + ex.Message.Replace("""", "'").ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Message
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAltKeysValue(ByVal SortExpression As String, ByVal PlnID As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AltKeyValues)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAltKeyValue As New OracleDataAdapter
        Dim dsAltKeyValue As New DataSet
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim AltKeyValues As New AltKeyValues
        Dim AltKeyList As New System.Collections.Generic.List(Of AltKeyValues)

        If HttpContext.Current.Session("username") Is Nothing Then
            AltKeyValues = New AltKeyValues
            AltKeyValues.ErrMsg = "Session Expired"
            AltKeyList.Add(AltKeyValues)
            Return AltKeyList
        End If

        Try
            con.Open()
            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " effective_date desc, termination_date desc ", SortExpression)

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


            Dim query As String = "SELECT * FROM ( " & _
                                           "SELECT " & _
                                                        " q.* " & _
                                                            " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                            "FROM ( " & _
                                                " SELECT " & _
                                                            " oi.effective_date              effective_date " & _
                                                            " , ov.obj_val_id                  objValID" & _
                                                            " , oi.obj_ins_id                  objInsID " & _
                                                            " , oi.termination_date            termination_date" & _
                                                            " , oi.notes                       notes" & _
                                                            " , ov.obj_cls_value               objClsValue" & _
                                                            " , oc.obj_cls_id                  objClsId" & _
                                                            " , oc.name                        name" & _
                                                    " FROM " & _
                                                            " object_class_instances	oi " & _
                                                            " JOIN object_class_values	ov	ON (ov.obj_val_id = oi.obj_val_id) " & _
                                                            " JOIN object_classifications	oc	ON (oc.obj_cls_id = ov.obj_cls_id) " & _
                                                    " WHERE " & _
                                                            " oi.pln_id = " & PlnID & _
                                            " ) q  " & l_FilterExpresn.ToUpper & ")"


            cmd = New OracleCommand(query, con)
            daAltKeyValue.SelectCommand = cmd
            daAltKeyValue.Fill(dsAltKeyValue)

            For Each dr As DataRow In dsAltKeyValue.Tables(0).Rows
                AltKeyValues = New AltKeyValues
                If dr("effective_date").ToString <> "" Then
                    AltKeyValues.effective_date = Format(dr("effective_date"), "MM-dd-yyyy")
                End If
                If dr("termination_date").ToString <> "" Then
                    AltKeyValues.termination_date = Format(dr("termination_date"), "MM-dd-yyyy")
                Else
                    AltKeyValues.termination_date = " "
                End If
                If dr("notes") IsNot DBNull.Value Then
                    AltKeyValues.notes = dr("notes").ToString
                Else
                    AltKeyValues.notes = " "
                End If

                AltKeyValues.name = dr("name").ToString
                AltKeyValues.objInsID = dr("objInsID").ToString
                AltKeyValues.objClsValue = dr("objClsValue").ToString
                AltKeyValues.objValID = dr("objValID").ToString
                AltKeyValues.objClsID = dr("objClsId").ToString
                AltKeyValues.ErrMsg = "SUCCESS"
                AltKeyList.Add(AltKeyValues)
            Next
        Catch ex As Exception
            AltKeyValues = New AltKeyValues
            AltKeyValues.ErrMsg = ex.Message.Replace("""", "'")
            AltKeyList.Add(AltKeyValues)
        Finally
            dsAltKeyValue.Clear()
            daAltKeyValue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AltKeyList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanType(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        Dim query As String = " SELECT " & _
                                        "   pt.pln_typ_id " & _
                                        " , pt.pln_typ_code " & _
                                " FROM " & _
                                        "   plan_types  pt " & _
                                 " ORDER BY " & _
                                        "  pt.pln_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanType As New OracleDataAdapter(cmd)
        Dim dtPlanType As New DataTable()

        Try
            con.Open()
            daPlanType.Fill(dtPlanType)
            For Each dtRow As DataRow In dtPlanType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_typ_id").ToString()
                itemData.Text = dtRow("pln_typ_code").ToString()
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
            dtPlanType.Dispose()
            daPlanType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanFundType(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " & _
                                        "   pft.pln_fnd_id " & _
                                        " , pft.pln_fnd_typ_code " & _
                                " FROM " & _
                                        "   plan_funding_types  pft " & _
                                 " ORDER BY " & _
                                        "  pft.pln_fnd_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanFndType As New OracleDataAdapter(cmd)
        Dim dtPlanFndType As New DataTable()

        Try
            con.Open()
            daPlanFndType.Fill(dtPlanFndType)
            For Each dtRow As DataRow In dtPlanFndType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_fnd_id").ToString()
                itemData.Text = dtRow("pln_fnd_typ_code").ToString()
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
            dtPlanFndType.Dispose()
            daPlanFndType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNetworks(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " & _
                                        "   nw.pty_id " & _
                                        " , nw.pty_num " & _
                                " FROM " & _
                                        "   network_view  nw " & _
                                 " ORDER BY " & _
                                        "  nw.pty_num "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daNetwork As New OracleDataAdapter(cmd)
        Dim dtNetwork As New DataTable()

        Try
            con.Open()
            daNetwork.Fill(dtNetwork)
            For Each dtRow As DataRow In dtNetwork.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Text = dtRow("pty_num").ToString()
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
            dtNetwork.Dispose()
            daNetwork.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCoverages(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        Dim query As String = " SELECT " & _
                                        "   cvg_typ_code " & _
                                        " , cvg_typ_id " & _
                                " FROM " & _
                                        "   coverage_types   " & _
                                 " ORDER BY " & _
                                        "  cvg_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daCoverage As New OracleDataAdapter(cmd)
        Dim dtCoverage As New DataTable()

        Try
            con.Open()
            daCoverage.Fill(dtCoverage)
            For Each dtRow As DataRow In dtCoverage.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("cvg_typ_id").ToString()
                itemData.Text = dtRow("cvg_typ_code").ToString()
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
            dtCoverage.Dispose()
            daCoverage.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarriers(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " & _
                        "   car_typ_id " & _
                        " , car_typ_code " & _
                " FROM " & _
                        "   carrier_types   " & _
                 " ORDER BY " & _
                        "  car_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daCarriers As New OracleDataAdapter(cmd)
        Dim dtCarriers As New DataTable()

        Try
            con.Open()
            daCarriers.Fill(dtCarriers)
            For Each dtRow As DataRow In dtCarriers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("car_typ_id").ToString()
                itemData.Text = dtRow("car_typ_code").ToString()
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
            dtCarriers.Dispose()
            daCarriers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPartyNum(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        Dim query As String = " SELECT " & _
                                        "   pty.pty_id " & _
                                        " , pty.pty_num " & _
                                " FROM " & _
                                        "    Parties pty   " & _
                                        "  , Party_usages Pu  " & _
                                        "  , Party_types Pt   " & _
                              "  WHERE  " & _
                                        " pty.pty_id = Pu.pty_id  " & _
                                        " AND Pu.pty_typ_id=Pt.pty_typ_id  " & _
                                        " AND pt.pty_Typ_code = 'CAR'  " & _
                             " ORDER BY " & _
                                        "  pty.pty_num "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daParties As New OracleDataAdapter(cmd)
        Dim dsParties As New DataTable()

        Try
            con.Open()
            daParties.Fill(dsParties)
            For Each dtRow As DataRow In dsParties.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Text = dtRow("pty_num").ToString()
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
            dsParties.Dispose()
            daParties.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetACACvgType(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        Dim query As String = " SELECT " & _
                         "   aca_cov_id " & _
                         " , aca_cvg_typ_code " & _
                         " , exclude_report_flag " & _
                         " , description " & _
                 " FROM  " & _
                         "   aca_coverages   " & _
                "  WHERE " & _
                         "  display_flag='Y' " & _
                 " ORDER BY " & _
                        "  aca_cvg_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daACACvg As New OracleDataAdapter(cmd)
        Dim dtACACvg As New DataTable()

        Try
            con.Open()
            daACACvg.Fill(dtACACvg)
            For Each dtRow As DataRow In dtACACvg.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("aca_cov_id").ToString()
                itemData.Text = dtRow("aca_cvg_typ_code").ToString()
                itemData.Attributes("exclude_report_flag") = dtRow("exclude_report_flag").ToString()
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
            dtACACvg.Dispose()
            daACACvg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetContactTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        Dim query As String = " SELECT " & _
                                        "   con_typ_id " & _
                                        " , con_typ_code " & _
                                 " FROM " & _
                                        "   contact_types   " & _
                             " ORDER BY " & _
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAltKeyName(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        Dim query As String = " SELECT " & _
                                        "   oc.obj_cls_id " & _
                                        " , oc.name " & _
                                 " FROM " & _
                                        "  object_classifications	oc " & _
                                        "  JOIN object_types		ot	ON (ot.obj_typ_id = oc.obj_typ_id) " & _
                                " WHERE " & _
                                        "  ot.obj_typ_code = 'PLAN'" & _
                             " ORDER BY " & _
                                        "  oc.name "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daObjcls As New OracleDataAdapter(cmd)
        Dim dtObjcls As New DataTable()

        Try
            con.Open()
            daObjcls.Fill(dtObjcls)
            For Each dtRow As DataRow In dtObjcls.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("obj_cls_id").ToString()
                itemData.Text = dtRow("name").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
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
            dtObjcls.Dispose()
            daObjcls.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Public Class AltKeyValues
        Private _objInsID As Int32
        Private _notes As String
        Private _name As String
        Private _objClsID As Int32
        Private _objValID As Int32
        Private _objClsValue As String
        Private _effectivaDate As String
        Private _terminationDate As String
        Private _errMsg As String

        Public Property objInsID() As Int32
            Get
                Return Me._objInsID
            End Get
            Set(ByVal value As Int32)
                If Me._objInsID <> value Then
                    Me._objInsID = value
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

        Public Property objClsID() As Int32
            Get
                Return Me._objClsID
            End Get
            Set(ByVal value As Int32)
                If Me._objClsID <> value Then
                    Me._objClsID = value
                End If
            End Set
        End Property

        Public Property objValID() As Int32
            Get
                Return Me._objValID
            End Get
            Set(ByVal value As Int32)
                If Me._objValID <> value Then
                    Me._objValID = value
                End If
            End Set
        End Property

        Public Property objClsValue() As String
            Get
                Return Me._objClsValue
            End Get
            Set(ByVal value As String)
                If Me._objClsValue <> value Then
                    Me._objClsValue = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effectivaDate
            End Get
            Set(ByVal value As String)
                If Me._effectivaDate <> value Then
                    Me._effectivaDate = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCycleTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        query = " SELECT " & _
                        "   cyc_typ_id " & _
                        " , cyc_typ_code " & _
                        " , description " & _
                " FROM " & _
                        "   cycle_types   " & _
                 " ORDER BY " & _
                        "  cyc_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daCycTypes As New OracleDataAdapter(cmd)
        Dim dtCycTypes As New DataTable()

        Try
            con.Open()
            daCycTypes.Fill(dtCycTypes)
            For Each dtRow As DataRow In dtCycTypes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("cyc_typ_id").ToString()
                itemData.Text = dtRow("cyc_typ_code").ToString()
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
            dtCycTypes.Dispose()
            daCycTypes.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanFlexBenefitType(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " & _
                            "   flx_ben_id " & _
                            " , flx_ben_type " & _
                            " , description " & _
                    " FROM " & _
                            "   flex_benefit_types   " & _
                     " ORDER BY " & _
                            "  flx_ben_type "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanFndType As New OracleDataAdapter(cmd)
        Dim dtPlanFndType As New DataTable()

        Try
            con.Open()
            daPlanFndType.Fill(dtPlanFndType)
            For Each dtRow As DataRow In dtPlanFndType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("flx_ben_id").ToString()
                itemData.Text = dtRow("flx_ben_type").ToString()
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
            dtPlanFndType.Dispose()
            daPlanFndType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexPlanType(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " & _
                                        "   pln_typ_id " & _
                                        " , pln_typ_code " & _
                                        " , description " & _
                                " FROM " & _
                                        "   plan_types   " & _
                                " WHERE " & _
                                        " pln_typ_code <> 'FLEX' " & _
                                 " ORDER BY " & _
                                        "  pln_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanFndType As New OracleDataAdapter(cmd)
        Dim dtPlanFndType As New DataTable()

        Try
            con.Open()
            daPlanFndType.Fill(dtPlanFndType)
            For Each dtRow As DataRow In dtPlanFndType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_typ_id").ToString()
                itemData.Text = dtRow("pln_typ_code").ToString()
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
            dtPlanFndType.Dispose()
            daPlanFndType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetInelCode(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " & _
                                        "   ine_id " & _
                                        " , ine_code " & _
                                        " , ine_comment " & _
                                " FROM " & _
                                        "   ineligible_codes   " & _
                                 " ORDER BY " & _
                                        "  ine_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanFndType As New OracleDataAdapter(cmd)
        Dim dtPlanFndType As New DataTable()

        Try
            con.Open()
            daPlanFndType.Fill(dtPlanFndType)
            For Each dtRow As DataRow In dtPlanFndType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("ine_id").ToString()
                itemData.Text = dtRow("ine_code").ToString()
                itemData.Attributes("Comment") = dtRow("ine_comment").ToString()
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
            dtPlanFndType.Dispose()
            daPlanFndType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Named routine to save and update payroll cycle
    ''query given by Sridevi
    <WebMethod(EnableSession:=True)> _
    Public Shared Function payroll_transactions(ByVal pln_id As String, ByVal p_cycle_type_id As String, ByVal p_cycle_type_code As String, ByVal p_day_of_week As String, ByVal p_day_of_month As String, ByVal p_day_of_month_semi As String, ByVal p_pln_payrol_eff_date As String, ByVal p_pln_payrol_term_date As String, ByVal l_pln_eff_date As String, ByVal l_pln_term_date As String, ByVal pln_cyc_id As String, ByVal mode As String) As String
        Dim con As New OracleConnection
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim l_CleanUp As String = ""
        Dim pln_cycle_id As New OracleParameter

        Try
            con.Open()
            Dim PayrolCycleQuery As String = " DECLARE " & _
                                        " l_old_term_date   DATE ; " & _
                                    " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN	 " & _
                                              " /* validate cycle types */ " & _
                                            " pln_pkg.validate_cycle_types (" & _
                                                            " :P_CYC_TYP_CODE " & _
                                                            " , :P_DAY_OF_WEEK " & _
                                                            " , :P_DAY_OF_MONTH " & _
                                                            " , :P_DAY_OF_MONTH_SEMI );" & _
                                              " /* insert values */ " & _
                                            " INSERT INTO plan_payroll_cycles " & _
                                                        "  ( " & _
                                                            " termination_date " & _
                                                            " , day_of_week " & _
                                                            " , day_of_month " & _
                                                            " , pln_id		 " & _
                                                            " , effective_date " & _
                                                            " , day_of_month_semi " & _
                                                            " , cyc_typ_id " & _
                                                            " ) " & _
                                                " VALUES ( " & _
                                                            " :P_TERMINATION_DATE " & _
                                                            " , :P_DAY_OF_WEEK " & _
                                                            " , :P_DAY_OF_MONTH " & _
                                                            " , :P_PLN_ID		" & _
                                                            " , :P_EFFECTIVE_DATE " & _
                                                            " , :P_DAY_OF_MONTH_SEMI " & _
                                                            " , :P_CYC_TYP_ID " & _
                                                            " ) " & _
                                            "  RETURNING " & _
                                                            " pln_cyc_id " & _
                                            "  INTO " & _
                                                    " :P_PLN_CYC_ID ; " & _
                                                        "/* -- populate schedule */ " & _
                                            " flex_pkg.create_plan_pay_sch ( " & _
                                                                        " :P_PLN_CYC_ID " & _
                                                                        " , TRUNC(:P_EFFECTIVE_DATE)" & _
                                                                        " , TRUNC(NVL(:P_TERMINATION_DATE,:P_PLN_TERMINATION_DATE)) " & _
                                                                        " , :P_DAY_OF_WEEK " & _
                                                                        " , :P_DAY_OF_MONTH " & _
                                                                        " , :P_DAY_OF_MONTH_SEMI ) ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                         " /* validate cycle types */ " & _
                                            " pln_pkg.validate_cycle_types (" & _
                                                            " :P_CYC_TYP_CODE " & _
                                                            " , :P_DAY_OF_WEEK " & _
                                                            " , :P_DAY_OF_MONTH " & _
                                                            " , :P_DAY_OF_MONTH_SEMI );" & _
                                           " If :P_PLN_CYC_ID Is Not NULL Then " & _
                                                " /*-- get old term date */ " & _
                                                " SELECT termination_date INTO l_old_term_date FROM plan_payroll_cycles WHERE pln_cyc_id =:P_PLN_CYC_ID ;	" & _
                                           "  END IF;	" & _
                                                " UPDATE " & _
                                                    " Plan_payroll_cycles " & _
                                                " SET " & _
                                                    " termination_date=:P_TERMINATION_DATE " & _
                                                " WHERE " & _
                                                    " PLN_CYC_ID =:P_PLN_CYC_ID ; " & _
                                                  " /* Check if the termination date changed  */ " & _
                                                        " IF NVL(:P_TERMINATION_DATE, ecs_pkg.infinite_date) <>  NVL(l_old_term_date, ecs_pkg.infinite_date) THEN " & _
                                                            " /* Do not allow removing of a termination date  */ " & _
                                                            " IF :P_TERMINATION_DATE IS NULL THEN " & _
                                                                    " :P_MESSAGE :='Can not undo a termination date' ; " & _
                                                                    " ROLLBACK ; " & _
                                                                    " RETURN ; " & _
                                                            "  ELSE " & _
                                                                    " /* Delete all payroll contributions made after the term date  */ " & _
                                                                    " /* and any payroll schedules  */ " & _
                                                                    " DELETE FROM participant_contributions pc " & _
                                                                    " WHERE EXISTS(SELECT 1 FROM plan_payroll_schedules " & _
                                                                    " WHERE pln_pay_id = pc.pln_pay_id " & _
                                                                    " AND TRUNC(calendar_date) >= TRUNC(:P_TERMINATION_DATE) " & _
                                                                    " AND pln_cyc_id = :P_PLN_CYC_ID) ; " & _
                                                                    "/* Delete plan payroll schedules */" & _
                                                                    " DELETE FROM plan_payroll_schedules " & _
                                                                    " WHERE pln_cyc_id = :P_PLN_CYC_ID " & _
                                                                    " AND TRUNC(calendar_date) >= TRUNC(:P_TERMINATION_DATE) ; " & _
                                                            " END IF; " & _
                                                         " END IF; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN  " & _
                                            " DELETE FROM plan_payroll_cycles WHERE pln_cyc_id =:P_PLN_CYC_ID ;  " & _
                                         " END IF ;  " & _
                                         " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Error in saving plan payroll cycles - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END; "

            cmd = New OracleCommand(PayrolCycleQuery, con)
            cmd.CommandType = Data.CommandType.Text


            If p_pln_payrol_term_date = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(p_pln_payrol_term_date)
            End If

            If p_pln_payrol_eff_date <> "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(p_pln_payrol_eff_date)
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If l_pln_term_date <> "" Then
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = CDate(l_pln_term_date)
            Else
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_CYC_TYP_CODE", OracleType.VarChar, 10).Value = IIf(p_cycle_type_code = "", DBNull.Value, p_cycle_type_code)
            cmd.Parameters.Add("P_CYC_TYP_ID", OracleType.Number, 10).Value = IIf(p_cycle_type_id = "", DBNull.Value, p_cycle_type_id)
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(pln_id = "", DBNull.Value, pln_id)
            cmd.Parameters.Add("P_DAY_OF_WEEK", OracleType.VarChar, 10).Value = IIf(p_day_of_week = "", DBNull.Value, p_day_of_week)
            cmd.Parameters.Add("P_DAY_OF_MONTH", OracleType.Number, 10).Value = IIf(p_day_of_month = "", DBNull.Value, p_day_of_month)
            cmd.Parameters.Add("P_DAY_OF_MONTH_SEMI", OracleType.Number, 10).Value = IIf(p_day_of_month_semi = "", DBNull.Value, p_day_of_month_semi)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output

            cmd.Parameters.Add(ErrMsg)

            pln_cycle_id = New OracleParameter("P_PLN_CYC_ID", OracleType.Number, 10)
            pln_cycle_id.Direction = Data.ParameterDirection.InputOutput
            If pln_cyc_id = "" Then
                pln_cycle_id.Value = DBNull.Value
            Else
                pln_cycle_id.Value = pln_cyc_id
            End If

            cmd.Parameters.Add(pln_cycle_id)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()       ' Added by Manoharan on 15-apr-2020
            con.Close()

            l_CleanUp = ErrMsg.Value

        Catch ex As Exception
            l_CleanUp = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_CleanUp
    End Function


    Protected Sub rgAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAltKeys.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Alt Key"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")

        End If
    End Sub

    Protected Sub rgPlanCoverages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanCoverages.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Coverages"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCvgSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCvgSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If

    End Sub

    Protected Sub rgPlanNetworks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanNetworks.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Networks"
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibNetwkCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPlans_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlans.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Plans"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPlanCarriers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanCarriers.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Carriers"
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

    Protected Sub rgACACoverages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACACoverages.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "ACA Coverages"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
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

    Protected Sub rgPaidPlnTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPaidPlnTypes.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgPaidPlnTypes, "Paid Plan Types(Auto Integration)")
        End If
    End Sub

    Protected Sub rgPaidInelCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPaidInelCodes.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgPaidInelCodes, "Paid Inel Codes(Auto Integration)")
        End If
    End Sub

    Protected Sub rgPlanFlexBenefits_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanFlexBenefits.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgPlanFlexBenefits, "Flex Benefits")
        End If
    End Sub

    Protected Sub rgPlnPayrolCycle_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlnPayrolCycle.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgPlnPayrolCycle, "Payroll Cycles")
        End If

    End Sub

    Protected Sub rgContactsInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgContactsInfo.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgContactsInfo, "Contact Info")
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added by Karthika K K on 18-May-2020 for Copy Bulk ID changes - Begin
    Private Sub btnFrontHidden_Click(sender As Object, e As EventArgs) Handles btnFrontHidden.Click
        getFrontBackImage("FRONT_IMAGE")
    End Sub
    Private Sub btnBackHidden_Click(sender As Object, e As EventArgs) Handles btnBackHidden.Click
        getFrontBackImage("BACK_IMAGE")
    End Sub

    Protected Sub getFrontBackImage(senderID As String)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            If senderID = "FRONT_IMAGE" Then
                query = " SELECT " &
                                " 	 dict.id_card_front     front_image " &
                            " FROM " &
                                " 	digital_id_card_txns    dict " &
                            " WHERE " &
                                " 	dict.pln_id = " & hfPlans.Value
            ElseIf senderID = "BACK_IMAGE" Then
                query = " SELECT " &
                            " 	 dict.id_card_back      back_image " &
                        " FROM " &
                            " 	digital_id_card_txns    dict " &
                        " WHERE " &
                            " 	dict.pln_id = " & hfPlans.Value
            End If

            cmd = New OracleCommand(query, con)
            rbiImage.DataValue = cmd.ExecuteScalar
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub
    '' Added by Karthika K K on 18-May-2020 for Copy Bulk ID changes - End
End Class
