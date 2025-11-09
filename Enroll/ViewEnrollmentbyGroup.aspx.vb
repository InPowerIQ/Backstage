'=====================================================================================
'' Purpose : Enrollment
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar             04-Jan-2015           Initial
'' 
''  Kavikumar             12-Apr-2016          To Pass Employee Flag Value is Passed to Plans Grid
''
''  Arantxa               13-Sep-2016           Added Style Sheet
''
''  Balkis                02-Dec-2016           Allow row selection only through grid client select column (checkbox).
''
''  Balkis                20-Dec-2016           Allow row selection only through grid client select column in rgPlanParticipants grid.
''
''  Balkis                29-Mar-2017           Show all the columns in rgCoverages radgrid similar to enrollment as per sarita request.
''
''  Balkis                31-Mar-2017           Show additional columns and set paging for grid in employees tab.
''
''  Vignesh Babu.S.S      06-Apr-2017           To change the page to Client Side.
''  
''  Rajaganapathy         22-Sep-2017           Change OrderBy into partiesName(LastName) in GetPlanTabEmp(WebMethod),and Show Total no of employees Count(rgPlanParticipants).
'' 
'' Uma Maheswari K        03-Dec-2019           Added Member ID Column in rgEmployees,rgPlanParticipants,rgDepPlnParticipant Grid.
''
'' Roselin Monica J       07-Nov-2023           To add Benefit Reporting location and Payroll Reporting Location in Employee tab grid.
''
'' Theo,Karthi H          04-Apr-2024           Added census_location Column.

'' Sibiyarasu S,Karthi H  25-June-2024           Added Benefit Annual Salary Column in Employee tab grid.
'===================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic

Partial Class Enroll_ViewEnrollmentbyGroup
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.AutoPostBack = False
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Employee Tab ---------- Begin '' 

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmpCount(ByVal grpID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim drCount As OracleDataReader

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " SELECT                                                                                        " &
                    "       COUNT(*) total_count                                                                    " &
                    "       , (                                                                                     " &
                    "           SELECT                                                                              " &
                    "               COUNT(*)                                                                        " &
                    "           FROM                                                                                " &
                    "               group_insured                                                                   " &
                    "           WHERE                                                                               " &
                    "               grp_id = gi.grp_id                                                              " &
                    "               AND TRUNC(SYSDATE) BETWEEN hire_date AND NVL(termination_date, TRUNC(SYSDATE))  " &
                    "       ) active_count                                                                          " &
                    " FROM                                                                                          " &
                    "       group_insured gi                                                                        " &
                    " WHERE                                                                                         " &
                    "       gi.grp_id = " & grpID & "                                                               " &
                    " GROUP BY gi.grp_id                                                                            "

            cmd = New OracleCommand(query, con)
            drCount = cmd.ExecuteReader()
            If drCount.HasRows Then
                drCount.Read()
                result = result + "Active Employees : " + drCount("active_count").ToString
                result = result + "|Total no of Employees : " + drCount("total_count").ToString
                drCount.Close()
                drCount.Dispose()
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmployees(ByVal grp_id As String, ByVal activeEmp As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetEmployeesClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetEmployeesClass As New System.Collections.Generic.List(Of GetEmployeesClass)
        Dim l_GetEmployeesClass As New GetEmployeesClass
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetEmployeesClass.ErrMsg = "Session Expired"
            GetEmployeesClass.Add(l_GetEmployeesClass)
            Return GetEmployeesClass
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "hireDate" Or expression.FieldName = "termDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " name, grpInsID", sortExpression & ",grpInsID")

        If (activeEmp) Then
            activeEmp = " AND (	hireDate < SYSDATE 	AND ( termDate IS NULL OR termDate > SYSDATE ) ) "
        Else
            activeEmp = ""
        End If

        Try
            query = " SELECT * FROM (                                                                                                       " &
                    "                   SELECT                                                                                              " &
                    "                           q.*                                                                                         " &
                    "                           , COUNT(*) OVER() EmpRowCount                                                               " &
                    "                           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                         " &
                    "                   FROM (                                                                                              " &
                    "                           SELECT                                                                                      " &
                    " 	                            gi.grp_ins_id	            grpInsID                                                    " &
                    " 	                            , gi.grp_id		            grpID	                                                    " &
                    " 	                            , p.fid_ssn		            fidSSN                                                      " &
                    " 	                            , p.name	 	            name	                                                    " &
                    " 	                            , p.first_name	            firstName                                                   " &
                    " 	                            , gi.annual_salary	        annualSal                                                   " &
                    " 	                            , gi.hire_date	            hireDate                                                    " &
                    " 	                            , gi.termination_date      	termDate                                                    " &
                    " 	                            , ete.event_code	        eventCode                                                   " &
                    " 	                            , gi.cobra_flag	            cobraFlag                                                   " &
                    " 	                            , ete.description	        description                                                 " &
                    " 	                            , gi.portal_view_flag      	portalViewFlag                                              " &
                    " 	                            , bc.ben_class_code	        benClassCode                                                " &
                    " 	                            , bc.description	        benefitClassDesc                                            " &
                    " 	                            , cd.cls_code	            desigclsCode	                                            " &
                    "                               , p.member_id               member_id                                                   " &
                    "                               , repben.description        benDescription                                              " &
                    "                               , reppay.description        payDescription                                              " &
                    "                               , repben.rep_loc_id         benRepLocId                                                 " &
                    "                               , reppay.rep_loc_id         payRepLocId                                                 " &
                    "                               , gi.benefit_annual_salary  benAnnualSal                                                " &
                    "                           FROM                                                                                        " &
                    " 	                            group_insured                   gi                                                      " &
                    " 	                            JOIN parties                    p	    ON ( gi.pty_id = p.pty_id )                     " &
                    "                               LEFT JOIN reporting_locations   repben  ON ( gi.ben_rep_loc_id = repben.rep_loc_id )    " &
                    "                               LEFT JOIN reporting_locations   reppay  ON ( gi.pay_rep_loc_id = reppay.rep_loc_id )    " &
                    " 	                            LEFT JOIN enroll_term_events    ete	    ON ( gi.enr_trm_evt_id = ete.enr_trm_evt_id )   " &
                    " 	                            LEFT JOIN benefit_classes       bc 	    ON ( gi.ben_cls_id = bc.ben_cls_id )            " &
                    " 	                            LEFT JOIN class_designations    cd 	    ON ( gi.cls_des_id = cd.cls_des_id )	        " &
                    "                       ) q  WHERE 1=1 AND grpID = " & grp_id & activeEmp & l_filterExp.ToUpper &
                    "               ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetEmployeesClass = New GetEmployeesClass
                l_GetEmployeesClass.grpInsID = dr("grpInsID").ToString
                l_GetEmployeesClass.grpID = dr("grpID").ToString
                l_GetEmployeesClass.fidSSN = dr("fidSSN").ToString
                l_GetEmployeesClass.member_id = dr("member_id").ToString
                l_GetEmployeesClass.name = dr("name").ToString
                l_GetEmployeesClass.firstName = dr("firstName").ToString
                If (dr("annualSal").ToString <> "") Then
                    l_GetEmployeesClass.annualSal = String.Format("{0:n2}", dr("annualSal"))
                Else
                    l_GetEmployeesClass.annualSal = ""
                End If
                l_GetEmployeesClass.hireDate = Format(dr("hireDate"), "MM-dd-yyyy")
                If (dr("termDate").ToString <> "") Then
                    l_GetEmployeesClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                Else
                    l_GetEmployeesClass.termDate = ""
                End If
                l_GetEmployeesClass.eventCode = dr("eventCode").ToString
                l_GetEmployeesClass.cobraFlag = (dr("cobraFlag").ToString = "Y")
                l_GetEmployeesClass.description = dr("description").ToString
                l_GetEmployeesClass.portalViewFlag = (dr("portalViewFlag").ToString = "Y")
                l_GetEmployeesClass.benClassCode = dr("benClassCode").ToString
                l_GetEmployeesClass.benefitClassDesc = dr("benefitClassDesc").ToString
                l_GetEmployeesClass.desigClsCode = dr("desigclsCode").ToString
                l_GetEmployeesClass.benDescription = dr("benDescription").ToString
                l_GetEmployeesClass.payDescription = dr("payDescription").ToString
                l_GetEmployeesClass.benRepLocID = dr("benRepLocID").ToString
                l_GetEmployeesClass.payRepLocID = dr("payRepLocID").ToString
                l_GetEmployeesClass.empRowCount = dr("empRowCount").ToString
                If (dr("benAnnualSal").ToString <> "") Then
                    l_GetEmployeesClass.benAnnualSal = String.Format("{0:n2}", dr("benAnnualSal"))
                Else
                    l_GetEmployeesClass.benAnnualSal = ""
                End If
                l_GetEmployeesClass.ErrMsg = "SUCCESS"
                GetEmployeesClass.Add(l_GetEmployeesClass)
            Next

        Catch ex As Exception
            l_GetEmployeesClass = New GetEmployeesClass
            l_GetEmployeesClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetEmployeesClass.Add(l_GetEmployeesClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetEmployeesClass
    End Function

    Public Class GetEmployeesClass
        Private _grpInsID As Int32
        Private _grpID As Int32
        Private _fidSSN As String
        Private _member_id As String
        Private _name As String
        Private _firstName As String
        Private _annualSal As String
        Private _hireDate As String
        Private _termDate As String
        Private _eventCode As String
        Private _cobraFlag As Boolean
        Private _description As String
        Private _portalViewFlag As Boolean
        Private _benClassCode As String
        Private _benefitClassDesc As String
        Private _desigClsCode As String
        Private _benDescription As String
        Private _payDescription As String
        Private _benRepLocID As String
        Private _payRepLocID As String
        Private _empRowCount As Integer
        Private _ErrMsg As String
        Private _benAnnualSal As String

        Public Property grpInsID As Int32
            Get
                Return _grpInsID
            End Get
            Set(ByVal value As Int32)
                If Me._grpInsID <> value Then
                    Me._grpInsID = value
                End If
            End Set
        End Property

        Public Property grpID As Int32
            Get
                Return _grpID
            End Get
            Set(ByVal value As Int32)
                If Me._grpID <> value Then
                    Me._grpID = value
                End If
            End Set
        End Property

        Public Property fidSSN As String
            Get
                Return Me._fidSSN
            End Get
            Set(ByVal value As String)
                If Me._fidSSN <> value Then
                    Me._fidSSN = value
                End If
            End Set
        End Property
        Public Property member_id As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property firstName As String
            Get
                Return Me._firstName
            End Get
            Set(ByVal value As String)
                If Me._firstName <> value Then
                    Me._firstName = value
                End If
            End Set
        End Property

        Public Property annualSal As String
            Get
                Return Me._annualSal
            End Get
            Set(ByVal value As String)
                If Me._annualSal <> value Then
                    Me._annualSal = value
                End If
            End Set
        End Property

        Public Property benAnnualSal As String
            Get
                Return Me._benAnnualSal
            End Get
            Set(ByVal value As String)
                If Me._benAnnualSal <> value Then
                    Me._benAnnualSal = value
                End If
            End Set
        End Property

        Public Property hireDate As String
            Get
                Return Me._hireDate
            End Get
            Set(ByVal value As String)
                If Me._hireDate <> value Then
                    Me._hireDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property

        Public Property eventCode As String
            Get
                Return Me._eventCode
            End Get
            Set(ByVal value As String)
                If Me._eventCode <> value Then
                    Me._eventCode = value
                End If
            End Set
        End Property

        Public Property cobraFlag As Boolean
            Get
                Return Me._cobraFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._cobraFlag <> value Then
                    Me._cobraFlag = value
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

        Public Property portalViewFlag As Boolean
            Get
                Return Me._portalViewFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._portalViewFlag <> value Then
                    Me._portalViewFlag = value
                End If
            End Set
        End Property

        Public Property benClassCode As String
            Get
                Return Me._benClassCode
            End Get
            Set(ByVal value As String)
                If Me._benClassCode <> value Then
                    Me._benClassCode = value
                End If
            End Set
        End Property

        Public Property benefitClassDesc As String
            Get
                Return Me._benefitClassDesc
            End Get
            Set(ByVal value As String)
                If Me._benefitClassDesc <> value Then
                    Me._benefitClassDesc = value
                End If
            End Set
        End Property

        Public Property desigClsCode As String
            Get
                Return Me._desigClsCode
            End Get
            Set(ByVal value As String)
                If Me._desigClsCode <> value Then
                    Me._desigClsCode = value
                End If
            End Set
        End Property
        Public Property benDescription As String
            Get
                Return _benDescription
            End Get
            Set(ByVal value As String)
                If Me._benDescription <> value Then
                    Me._benDescription = value
                End If
            End Set
        End Property
        Public Property payDescription As String
            Get
                Return _payDescription
            End Get
            Set(ByVal value As String)
                If Me._payDescription <> value Then
                    Me._payDescription = value
                End If
            End Set
        End Property
        Public Property benRepLocID As String
            Get
                Return _benRepLocID
            End Get
            Set(ByVal value As String)
                If Me._benRepLocID <> value Then
                    Me._benRepLocID = value
                End If
            End Set
        End Property
        Public Property payRepLocID As String
            Get
                Return _payRepLocID
            End Get
            Set(ByVal value As String)
                If Me._payRepLocID <> value Then
                    Me._payRepLocID = value
                End If
            End Set
        End Property

        Public Property empRowCount As Integer
            Get
                Return Me._empRowCount
            End Get
            Set(ByVal value As Integer)
                If Me._empRowCount <> value Then
                    Me._empRowCount = value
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

    '' Employee Tab ---------- End ''

    '' Plans Tab ----------- Begin ''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlans(ByVal grp_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetPlansClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetPlansClass As New System.Collections.Generic.List(Of GetPlansClass)
        Dim l_GetPlansClass As New GetPlansClass
        Dim l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetPlansClass.ErrMsg = "Session Expired"
            GetPlansClass.Add(l_GetPlansClass)
            Return GetPlansClass
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "effDate" Or expression.FieldName = "termDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "effDate DESC", sortExpression)
        Try
            query = "   SELECT * FROM (                                                                 " & _
                    "           SELECT                                                                  " & _
                    " 	            p.pln_id                        plnID                               " & _
                    " 	            , pt.pln_typ_code 	            plnTypeCode                         " & _
                    " 	            , p.pln_num                     plnNum                              " & _
                    " 	            , pft.pln_fnd_typ_code          plnFundTypeCode                     " & _
                    " 	            , p.description                 description                         " & _
                    " 	            , p.grand_fathered_plan_flag    grandFathPlnFlag                    " & _
                    " 	            , p.effective_date              effDate                             " & _
                    " 	            , p.termination_date            termDate                            " & _
                    " 	            , p.non_billable_flag           nonBillFlag                         " & _
                    " 	            , p.grp_id                      grp_id                              " & _
                    "           FROM                                                                    " & _
                    " 	            plans p                                                             " & _
                    " 	            JOIN plan_funding_types   pft ON (p.pln_fnd_id = pft.pln_fnd_id )   " & _
                    " 	            JOIN plan_types            pt  ON (p.pln_typ_id = pt.pln_typ_id))   " & _
                    "   WHERE  grp_id = " & grp_id & l_filterExp.ToUpper & sortExpression




            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetPlansClass = New GetPlansClass
                l_GetPlansClass.plnID = dr("plnID").ToString
                l_GetPlansClass.plnTypeCode = dr("plnTypeCode").ToString
                l_GetPlansClass.plnNum = dr("plnNum").ToString
                l_GetPlansClass.plnFundTypeCode = dr("plnFundTypeCode").ToString
                l_GetPlansClass.description = dr("description").ToString
                l_GetPlansClass.grandFathPlnFlag = (dr("grandFathPlnFlag").ToString = "Y")
                l_GetPlansClass.effDate = Format(dr("effDate"), "MM-dd-yyyy")
                l_GetPlansClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                l_GetPlansClass.nonBillFlag = (dr("nonBillFlag").ToString = "Y")
                l_GetPlansClass.ErrMsg = "SUCCESS"
                GetPlansClass.Add(l_GetPlansClass)
            Next

        Catch ex As Exception
            l_GetPlansClass = New GetPlansClass
            l_GetPlansClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetPlansClass.Add(l_GetPlansClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPlansClass
    End Function

    Public Class GetPlansClass
        Private _plnID As Int32
        Private _plnTypeCode As String
        Private _plnNum As String
        Private _plnFundTypeCode As String
        Private _description As String
        Private _grandFathPlnFlag As Boolean
        Private _effDate As String
        Private _termDate As String
        Private _nonBillFlag As Boolean
        Private _ErrMsg As String

        Public Property plnID As Int32
            Get
                Return Me._plnID
            End Get
            Set(ByVal value As Int32)
                If Me._plnID <> value Then
                    Me._plnID = value
                End If
            End Set
        End Property

        Public Property plnTypeCode As String
            Get
                Return Me._plnTypeCode
            End Get
            Set(ByVal value As String)
                If Me._plnTypeCode <> value Then
                    Me._plnTypeCode = value
                End If
            End Set
        End Property

        Public Property plnNum As String
            Get
                Return Me._plnNum
            End Get
            Set(ByVal value As String)
                If Me._plnNum <> value Then
                    Me._plnNum = value
                End If
            End Set
        End Property

        Public Property plnFundTypeCode As String
            Get
                Return Me._plnFundTypeCode
            End Get
            Set(ByVal value As String)
                If Me._plnFundTypeCode <> value Then
                    Me._plnFundTypeCode = value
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

        Public Property grandFathPlnFlag As Boolean
            Get
                Return Me._grandFathPlnFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._grandFathPlnFlag <> value Then
                    Me._grandFathPlnFlag = value
                End If
            End Set
        End Property

        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property

        Public Property nonBillFlag As Boolean
            Get
                Return Me._nonBillFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._nonBillFlag <> value Then
                    Me._nonBillFlag = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTabEmp(ByVal pln_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetEmpClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetEmpClass As New System.Collections.Generic.List(Of GetEmpClass)
        Dim l_GetEmpClass As New GetEmpClass
        Dim l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetEmpClass.ErrMsg = "Session Expired"
            GetEmpClass.Add(l_GetEmpClass)
            Return GetEmpClass
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "effDate" Or expression.FieldName = "termDate" Or expression.FieldName = "lastUpdatedDate" Or expression.FieldName = "creationDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "partiesName, effDate DESC,termDate DESC", sortExpression)
        Try
            query = "   SELECT  count(*) OVER() EmpCnt ,  q.* FROM (                                     " & _
                    "       SELECT                                                                       " & _
                    "             pp.pln_prt_id          plnPrtID                                        " & _
                    "           , pp.pty_id              plnPrtPtyId                                     " & _
                    "           , pp.pln_id		         plnID                                           " & _
                    "           , prts.fid_ssn 	         fidSSN                                          " & _
                    "           , pp.effective_date	     effDate                                         " & _
                    "           , pp.termination_date 	 termDate                                        " & _
                    "  		    , prts.name		         partiesName                                     " & _
                    "           , prts.first_name	     partiesFirstName                                " & _
                    "           , etv.event_code	     eventCode                                       " & _
                    "           , etv.description	     description                                     " & _
                    "           , pp.created_by	         createdBy                                       " & _
                    "  		    , pp.creation_date	     creationDate                                    " & _
                    "           , pp.last_updated_by	 lastUpdatedBy		                             " & _
                    "           , pp.last_update_date	 lastUpdatedDate		                         " & _
                    "           , pln.rate_schedule_type RateScheduleType                                " & _
                    "           , pp.employee_flag       empFlag                                         " & _
                    "           , pp.billable_flag       billFlag                                        " & _
                    "           , prts.member_id         member_id                               " & _
                    "       FROM                                                                         " & _
                    "           plan_participants pp                                                     " & _
                    "           JOIN parties            prts ON (pp.pty_id = prts.pty_id)                " & _
                    "           LEFT JOIN enroll_term_events etv  ON (pp.enr_trm_evt_id = etv.enr_trm_evt_id)" & _
                    "           JOIN plans              pln      ON    ( pln.pln_id = pp.pln_id )) q " & _
                    "   WHERE  empFlag = 'Y' AND billFlag = 'Y' AND plnID = " & pln_id & l_filterExp.ToUpper & sortExpression



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetEmpClass = New GetEmpClass
                l_GetEmpClass.plnPrtID = dr("plnPrtID").ToString
                l_GetEmpClass.plnPrtPtyId = dr("plnPrtPtyId").ToString
                l_GetEmpClass.plnID = dr("plnID").ToString
                l_GetEmpClass.fidSSN = dr("fidSSN").ToString
                l_GetEmpClass.member_id = dr("member_id").ToString
                l_GetEmpClass.effDate = Format(dr("effDate"), "MM-dd-yyyy")
                If (dr("termDate").ToString <> "") Then
                    l_GetEmpClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                Else
                    l_GetEmpClass.termDate = ""
                End If
                l_GetEmpClass.partiesName = dr("partiesName").ToString
                l_GetEmpClass.partiesFirstName = dr("partiesFirstName").ToString
                l_GetEmpClass.eventCode = dr("eventCode").ToString
                l_GetEmpClass.description = dr("description").ToString
                l_GetEmpClass.createdBy = dr("createdBy").ToString
                l_GetEmpClass.creationDate = Format(dr("creationDate"), "MM-dd-yyyy")
                l_GetEmpClass.lastUpdatedBy = dr("lastUpdatedBy").ToString
                l_GetEmpClass.lastUpdatedDate = Format(dr("lastUpdatedDate"), "MM-dd-yyyy")
                l_GetEmpClass.RateScheduleType = dr("RateScheduleType").ToString
                l_GetEmpClass.eventCode = dr("eventCode").ToString

                l_GetEmpClass.EmpCnt = dr("EmpCnt").ToString
                l_GetEmpClass.ErrMsg = "SUCCESS"
                GetEmpClass.Add(l_GetEmpClass)
            Next

        Catch ex As Exception
            l_GetEmpClass = New GetEmpClass
            l_GetEmpClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetEmpClass.Add(l_GetEmpClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetEmpClass
    End Function

    Public Class GetEmpClass
        Private _plnPrtID As Int32
        Private _plnPrtPtyId As Int32
        Private _plnID As Int32
        Private _fidSSN As String
        Private _member_id As String
        Private _effDate As String
        Private _termDate As String
        Private _partiesName As String
        Private _partiesFirstName As String
        Private _eventCode As String
        Private _description As String
        Private _createdBy As String
        Private _creationDate As String
        Private _lastUpdatedBy As String
        Private _lastUpdatedDate As String
        Private _RateScheduleType As String
        Private _EmpCnt As String
        Private _ErrMsg As String
        Public Property EmpCnt As String
            Get
                Return Me._EmpCnt
            End Get
            Set(ByVal value As String)
                If Me._EmpCnt <> value Then
                    Me._EmpCnt = value
                End If
            End Set
        End Property
        Public Property plnPrtID As Int32
            Get
                Return Me._plnPrtID
            End Get
            Set(ByVal value As Int32)
                If Me._plnPrtID <> value Then
                    Me._plnPrtID = value
                End If
            End Set
        End Property

        Public Property plnPrtPtyId As Int32
            Get
                Return Me._plnPrtPtyId
            End Get
            Set(ByVal value As Int32)
                If Me._plnPrtPtyId <> value Then
                    Me._plnPrtPtyId = value
                End If
            End Set
        End Property

        Public Property plnID As Int32
            Get
                Return Me._plnID
            End Get
            Set(ByVal value As Int32)
                If Me._plnID <> value Then
                    Me._plnID = value
                End If
            End Set
        End Property

        Public Property fidSSN As String
            Get
                Return Me._fidSSN
            End Get
            Set(ByVal value As String)
                If Me._fidSSN <> value Then
                    Me._fidSSN = value
                End If
            End Set
        End Property
        Public Property member_id As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property

        Public Property partiesName As String
            Get
                Return Me._partiesName
            End Get
            Set(ByVal value As String)
                If Me._partiesName <> value Then
                    Me._partiesName = value
                End If
            End Set
        End Property

        Public Property partiesFirstName As String
            Get
                Return Me._partiesFirstName
            End Get
            Set(ByVal value As String)
                If Me._partiesFirstName <> value Then
                    Me._partiesFirstName = value
                End If
            End Set
        End Property

        Public Property eventCode As String
            Get
                Return Me._eventCode
            End Get
            Set(ByVal value As String)
                If Me._eventCode <> value Then
                    Me._eventCode = value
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

        Public Property createdBy As String
            Get
                Return Me._createdBy
            End Get
            Set(ByVal value As String)
                If Me._createdBy <> value Then
                    Me._createdBy = value
                End If
            End Set
        End Property

        Public Property creationDate As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If Me._creationDate <> value Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property lastUpdatedBy As String
            Get
                Return Me._lastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._lastUpdatedBy <> value Then
                    Me._lastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property lastUpdatedDate As String
            Get
                Return Me._lastUpdatedDate
            End Get
            Set(ByVal value As String)
                If Me._lastUpdatedDate <> value Then
                    Me._lastUpdatedDate = value
                End If
            End Set
        End Property

        Public Property RateScheduleType As String
            Get
                Return Me._RateScheduleType
            End Get
            Set(ByVal value As String)
                If Me._RateScheduleType <> value Then
                    Me._RateScheduleType = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTabLoc(ByVal plnPrtID As String) As System.Collections.Generic.IList(Of GetPlanTabLocClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetPlanTabLocClass As New System.Collections.Generic.List(Of GetPlanTabLocClass)
        Dim l_GetPlanTabLocClass As New GetPlanTabLocClass
        Dim query As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetPlanTabLocClass.ErrMsg = "Session Expired"
            GetPlanTabLocClass.Add(l_GetPlanTabLocClass)
            Return GetPlanTabLocClass
        End If

        Try
            query = " SELECT * FROM (                                                       " &
                    "   SELECT                                                              " &
                    "       prt.prt_loc_id          prtLocID                                " &
                    " 	    , prt.effective_date    effDate                                 " &
                    " 	    , prt.termination_date	termDate                                " &
                    " 	    , prt.rep_loc_id        repLocID                                " &
                    " 	    , prt.pln_prt_id        prt_pln_prt_id                          " &
                    " 	    , rl.rep_loc_code       repLocCode                              " &
                    "       , rl.rep_loc_id         rl_rep_loc_id                           " &
                    " 	    , rl.created_by         createdBy                               " &
                    " 	    , rl.creation_date      creationDate                            " &
                    " 	    , rl.last_update_date	lastUpdateDate                          " &
                    " 	    , rl.last_updated_by    lastUpdatedBy                           " &
                    " 	    , rlc.rep_loc_id        census_rep_loc_id                       " &
                    " 	    , rlc.rep_loc_code      census_location                         " &
                    "   FROM                                                                " &
                    " 	    reporting_locations            rl                               " &
                    " 	    JOIN part_reporting_locations prt ON (rl.rep_loc_id = prt.rep_loc_id) " &
                    " 	    LEFT JOIN reporting_locations rlc ON (prt.census_rep_loc_id = rlc.rep_loc_id)) " &
                    " WHERE                                                                 " &
                    "   prt_pln_prt_id = " & plnPrtID &
                    " ORDER BY                                                              " &
                    " 	effDate	desc, termDate	desc                                        "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetPlanTabLocClass = New GetPlanTabLocClass
                l_GetPlanTabLocClass.prtLocID = dr("prtLocID").ToString
                l_GetPlanTabLocClass.repLocID = dr("repLocID").ToString
                l_GetPlanTabLocClass.repLocCode = dr("repLocCode").ToString
                l_GetPlanTabLocClass.effDate = Format(dr("effDate"), "MM-dd-yyyy")
                If (dr("termDate").ToString <> "") Then
                    l_GetPlanTabLocClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                Else
                    l_GetPlanTabLocClass.termDate = ""
                End If
                l_GetPlanTabLocClass.census_location = dr("census_location").ToString
                l_GetPlanTabLocClass.createdBy = dr("createdBy").ToString
                l_GetPlanTabLocClass.creationDate = Format(dr("creationDate"), "MM-dd-yyyy")
                l_GetPlanTabLocClass.lastUpdatedBy = dr("lastUpdatedBy").ToString
                l_GetPlanTabLocClass.lastUpdateDate = Format(dr("lastUpdateDate"), "MM-dd-yyyy")
                l_GetPlanTabLocClass.ErrMsg = "SUCCESS"
                GetPlanTabLocClass.Add(l_GetPlanTabLocClass)
            Next

        Catch ex As Exception
            l_GetPlanTabLocClass = New GetPlanTabLocClass
            l_GetPlanTabLocClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetPlanTabLocClass.Add(l_GetPlanTabLocClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPlanTabLocClass
    End Function

    Public Class GetPlanTabLocClass
        Private _prtLocID As Int32
        Private _repLocID As Int32
        Private _repLocCode As String
        Private _effDate As String
        Private _termDate As String
        Private _censusLocation As String
        Private _createdBy As String
        Private _creationDate As String
        Private _lastUpdatedBy As String
        Private _lastUpdateDate As String
        Private _ErrMsg As String

        Public Property prtLocID As Int32
            Get
                Return Me._prtLocID
            End Get
            Set(ByVal value As Int32)
                If Me._prtLocID <> value Then
                    Me._prtLocID = value
                End If
            End Set
        End Property

        Public Property repLocID As Int32
            Get
                Return Me._repLocID
            End Get
            Set(ByVal value As Int32)
                If Me._repLocID <> value Then
                    Me._repLocID = value
                End If
            End Set
        End Property

        Public Property repLocCode As String
            Get
                Return Me._repLocCode
            End Get
            Set(ByVal value As String)
                If Me._repLocCode <> value Then
                    Me._repLocCode = value
                End If
            End Set
        End Property

        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property
        Public Property census_location As String
            Get
                Return Me._censusLocation
            End Get
            Set(ByVal value As String)
                If Me._censusLocation <> value Then
                    Me._censusLocation = value
                End If
            End Set
        End Property
        Public Property createdBy As String
            Get
                Return Me._createdBy
            End Get
            Set(ByVal value As String)
                If Me._createdBy <> value Then
                    Me._createdBy = value
                End If
            End Set
        End Property

        Public Property creationDate As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If Me._creationDate <> value Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property lastUpdatedBy As String
            Get
                Return Me._lastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._lastUpdatedBy <> value Then
                    Me._lastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property lastUpdateDate As String
            Get
                Return Me._lastUpdateDate
            End Get
            Set(ByVal value As String)
                If Me._lastUpdateDate <> value Then
                    Me._lastUpdateDate = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTabNet(ByVal plnPrtID As String) As System.Collections.Generic.IList(Of GetPlanTabNetClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetPlanTabNetClass As New System.Collections.Generic.List(Of GetPlanTabNetClass)
        Dim l_GetPlanTabNetClass As New GetPlanTabNetClass
        Dim query As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetPlanTabNetClass.ErrMsg = "Session Expired"
            GetPlanTabNetClass.Add(l_GetPlanTabNetClass)
            Return GetPlanTabNetClass
        End If

        Try
            query = " SELECT * FROM (                                                           " & _
                    "   SELECT                                                                  " & _
                    " 	    ppn.prt_net_id	        prtNetID                                    " & _
                    " 	    , ppn.effective_date	effDate                                     " & _
                    " 	    , ppn.termination_date  termDate                                    " & _
                    " 	    , p.pty_num	            ptyNum 		                                " & _
                    " 	    , ppn.pln_net_id                                                    " & _
                    " 	    , ppn.pln_prt_id        ppn_pln_prt_id                              " & _
                    " 	    , ppn.created_by        createdBy                                   " & _
                    " 	    , ppn.creation_date     creationDate                                " & _
                    " 	    , ppn.last_update_date	lastUpdateDate                              " & _
                    " 	    , ppn.last_updated_by   lastUpdatedBy                               " & _
                    "   FROM                                                                    " & _
                    " 	    part_provider_networks ppn                                          " & _
                    " 	    JOIN plan_provider_networks pn ON(ppn.pln_net_id = pn.pln_net_id)   " & _
                    " 	    JOIN parties	p		ON(pn.pty_id = p.pty_id))                   " & _
                    " WHERE                                                                     " & _
                    " 	ppn_pln_prt_id =  " & plnPrtID &
                    " ORDER BY                                                                  " & _
                    " 	effDate	desc , termDate	desc                                            "


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetPlanTabNetClass = New GetPlanTabNetClass
                l_GetPlanTabNetClass.prtNetID = dr("prtNetID").ToString
                l_GetPlanTabNetClass.ptyNum = dr("ptyNum").ToString
                l_GetPlanTabNetClass.effDate = Format(dr("effDate"), "MM-dd-yyyy")
                If (dr("termDate").ToString <> "") Then
                    l_GetPlanTabNetClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                Else
                    l_GetPlanTabNetClass.termDate = ""
                End If
                l_GetPlanTabNetClass.createdBy = dr("createdBy").ToString
                l_GetPlanTabNetClass.creationDate = Format(dr("creationDate"), "MM-dd-yyyy")
                l_GetPlanTabNetClass.lastUpdatedBy = dr("lastUpdatedBy").ToString
                l_GetPlanTabNetClass.lastUpdateDate = Format(dr("lastUpdateDate"), "MM-dd-yyyy")
                l_GetPlanTabNetClass.ErrMsg = "SUCCESS"
                GetPlanTabNetClass.Add(l_GetPlanTabNetClass)
            Next

        Catch ex As Exception
            l_GetPlanTabNetClass = New GetPlanTabNetClass
            l_GetPlanTabNetClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetPlanTabNetClass.Add(l_GetPlanTabNetClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPlanTabNetClass
    End Function

    Public Class GetPlanTabNetClass
        Private _prtNetID As Int32
        Private _ptyNum As String
        Private _effDate As String
        Private _termDate As String
        Private _createdBy As String
        Private _creationDate As String
        Private _lastUpdatedBy As String
        Private _lastUpdateDate As String
        Private _ErrMsg As String

        Public Property prtNetID As Int32
            Get
                Return Me._prtNetID
            End Get
            Set(ByVal value As Int32)
                If Me._prtNetID <> value Then
                    Me._prtNetID = value
                End If
            End Set
        End Property

        Public Property ptyNum As String
            Get
                Return Me._ptyNum
            End Get
            Set(ByVal value As String)
                If Me._ptyNum <> value Then
                    Me._ptyNum = value
                End If
            End Set
        End Property

        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property

        Public Property createdBy As String
            Get
                Return Me._createdBy
            End Get
            Set(ByVal value As String)
                If Me._createdBy <> value Then
                    Me._createdBy = value
                End If
            End Set
        End Property

        Public Property creationDate As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If Me._creationDate <> value Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property lastUpdatedBy As String
            Get
                Return Me._lastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._lastUpdatedBy <> value Then
                    Me._lastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property lastUpdateDate As String
            Get
                Return Me._lastUpdateDate
            End Get
            Set(ByVal value As String)
                If Me._lastUpdateDate <> value Then
                    Me._lastUpdateDate = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTabCov(ByVal plnPrtID As String) As System.Collections.Generic.IList(Of GetPlanTabCovClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetPlanTabCovClass As New System.Collections.Generic.List(Of GetPlanTabCovClass)
        Dim l_GetPlanTabCovClass As New GetPlanTabCovClass
        Dim query As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetPlanTabCovClass.ErrMsg = "Session Expired"
            GetPlanTabCovClass.Add(l_GetPlanTabCovClass)
            Return GetPlanTabCovClass
        End If

        Try
            query = " SELECT * FROM (                                   " & _
                    "   SELECT                                          " & _
                    " 	    ppc.pln_prt_id          ppc_pln_prt_id	    " & _
                    " 	    , ppc.prt_cvg_id	    prtCvgID	        " & _
                    " 	    , ppc.pln_cvg_id	    plnCvgID	        " & _
                    " 	    , ct.cvg_typ_code	    cvgTypeCode         " & _
                    " 	    , ppc.effective_date	effDate             " & _
                    " 	    , ppc.termination_date	termDate            " & _
                    " 	    , ppc.voluntary_volume	volume              " & _
                    " 	    , ppc.ancillary_rate	rate                " & _
                    " 	    , ppc.created_by        createdBy           " & _
                    " 	    , ppc.creation_date     creationDate        " & _
                    " 	    , ppc.last_update_date	lastUpdateDate      " & _
                    " 	    , ppc.last_updated_by   lastUpdatedBy       " & _
                    " 	    , ppc.cvg_dependents    cvgDependents       " & _
                    "   FROM                                            " & _
                    " 	    plan_participant_coverages  ppc             " & _
                    " 	    JOIN plan_coverage_types    pct	ON(ppc.pln_cvg_id = pct.pln_cvg_id) " & _
                    " 	    JOIN coverage_types         ct	ON(pct.cvg_typ_id = ct.cvg_typ_id)) " & _
                    " WHERE	                                            " & _
                    " 	    ppc_pln_prt_id = " & plnPrtID &
                    " ORDER BY                                          " & _
                    " 	    effDate	desc ,termDate desc                 "


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetPlanTabCovClass = New GetPlanTabCovClass
                l_GetPlanTabCovClass.prtCvgID = dr("prtCvgID").ToString
                l_GetPlanTabCovClass.plnCvgID = dr("plnCvgID").ToString
                l_GetPlanTabCovClass.cvgTypeCode = dr("cvgTypeCode").ToString
                l_GetPlanTabCovClass.effDate = Format(dr("effDate"), "MM-dd-yyyy")
                If (dr("termDate").ToString <> "") Then
                    l_GetPlanTabCovClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                Else
                    l_GetPlanTabCovClass.termDate = ""
                End If
                l_GetPlanTabCovClass.volume = String.Format("{0:n2}", dr("volume"))
                l_GetPlanTabCovClass.rate = String.Format("{0:n2}", dr("rate"))
                l_GetPlanTabCovClass.createdBy = dr("createdBy").ToString
                l_GetPlanTabCovClass.creationDate = Format(dr("creationDate"), "MM-dd-yyyy")
                l_GetPlanTabCovClass.lastUpdatedBy = dr("lastUpdatedBy").ToString
                l_GetPlanTabCovClass.lastUpdateDate = Format(dr("lastUpdateDate"), "MM-dd-yyyy")
                l_GetPlanTabCovClass.cvgDependents = dr("cvgDependents").ToString
                l_GetPlanTabCovClass.ErrMsg = "SUCCESS"
                GetPlanTabCovClass.Add(l_GetPlanTabCovClass)
            Next

        Catch ex As Exception
            l_GetPlanTabCovClass = New GetPlanTabCovClass
            l_GetPlanTabCovClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetPlanTabCovClass.Add(l_GetPlanTabCovClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPlanTabCovClass
    End Function

    Public Class GetPlanTabCovClass
        Private _prtCvgID As Int32
        Private _plnCvgID As Int32
        Private _cvgTypeCode As String
        Private _effDate As String
        Private _termDate As String
        Private _volume As String
        Private _rate As String
        Private _createdBy As String
        Private _creationDate As String
        Private _lastUpdatedBy As String
        Private _lastUpdateDate As String
        Private _cvgDependents As String
        Private _ErrMsg As String

        Public Property prtCvgID As Int32
            Get
                Return Me._prtCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._prtCvgID <> value Then
                    Me._prtCvgID = value
                End If
            End Set
        End Property

        Public Property plnCvgID As Int32
            Get
                Return Me._plnCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._plnCvgID <> value Then
                    Me._plnCvgID = value
                End If
            End Set
        End Property

        Public Property cvgTypeCode As String
            Get
                Return Me._cvgTypeCode
            End Get
            Set(ByVal value As String)
                If Me._cvgTypeCode <> value Then
                    Me._cvgTypeCode = value
                End If
            End Set
        End Property

        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property

        Public Property volume As String
            Get
                Return Me._volume
            End Get
            Set(ByVal value As String)
                If Me._volume <> value Then
                    Me._volume = value
                End If
            End Set
        End Property

        Public Property rate As String
            Get
                Return Me._rate
            End Get
            Set(ByVal value As String)
                If Me._rate <> value Then
                    Me._rate = value
                End If
            End Set
        End Property

        Public Property createdBy As String
            Get
                Return Me._createdBy
            End Get
            Set(ByVal value As String)
                If Me._createdBy <> value Then
                    Me._createdBy = value
                End If
            End Set
        End Property

        Public Property creationDate As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If Me._creationDate <> value Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property lastUpdatedBy As String
            Get
                Return Me._lastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._lastUpdatedBy <> value Then
                    Me._lastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property lastUpdateDate As String
            Get
                Return Me._lastUpdateDate
            End Get
            Set(ByVal value As String)
                If Me._lastUpdateDate <> value Then
                    Me._lastUpdateDate = value
                End If
            End Set
        End Property

        Public Property cvgDependents As String
            Get
                Return Me._cvgDependents
            End Get
            Set(ByVal value As String)
                If Me._cvgDependents <> value Then
                    Me._cvgDependents = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexContribution(ByVal pln_prt_id As Int32) As System.Collections.Generic.IList(Of FlexContribution)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFlxCon As New OracleDataAdapter
        Dim dsFlxCon As New DataSet()
        Dim FlexContributionList As New System.Collections.Generic.List(Of FlexContribution)
        Dim l_FlexContribution As New FlexContribution
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlexContribution = New FlexContribution
            l_FlexContribution.ErrMsg = "Session Expired"
            FlexContributionList.Add(l_FlexContribution)
        End If

        Try
            query = " SELECT                                " & _
                                " pca.prt_con_amt_id        " & _
                                " , pca.amount              " & _
                                " , pca.effective_date      " & _
                                " , pca.termination_date    " & _
                                " , pca.remarks             " & _
                                " , pca.pln_prt_id          " & _
                                " , pca.flx_ben_id          " & _
                                " , fbt.flx_ben_type        " & _
                " FROM                                      " & _
                                " part_contribution_amounts pca                                     " & _
                                " JOIN flex_benefit_types fbt ON ( fbt.flx_ben_id = pca.flx_ben_id ) " & _
                " WHERE                                             " & _
                                " pca.pln_prt_id = :P_PLN_PRT_ID    " & _
                " ORDER BY                                          " & _
                                " pca.effective_date DESC, pca.termination_date DESC "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = pln_prt_id
            daFlxCon.SelectCommand = cmd
            daFlxCon.Fill(dsFlxCon)

            For Each drFlxcon As DataRow In dsFlxCon.Tables(0).Rows
                l_FlexContribution = New FlexContribution
                l_FlexContribution.prt_con_amt_id = drFlxcon("prt_con_amt_id").ToString
                l_FlexContribution.amount = String.Format("{0:n}", drFlxcon("amount"))
                If drFlxcon("effective_date").ToString <> "" Then
                    l_FlexContribution.effective_date = Format(drFlxcon("effective_date"), "MM-dd-yyyy")
                Else
                    l_FlexContribution.effective_date = ""
                End If
                If drFlxcon("termination_date").ToString <> "" Then
                    l_FlexContribution.termination_date = Format(drFlxcon("termination_date"), "MM-dd-yyyy")
                Else
                    l_FlexContribution.termination_date = ""
                End If
                l_FlexContribution.remarks = drFlxcon("remarks").ToString
                l_FlexContribution.pln_prt_id = drFlxcon("pln_prt_id").ToString
                l_FlexContribution.flx_ben_id = drFlxcon("flx_ben_id").ToString
                l_FlexContribution.flx_ben_type = drFlxcon("flx_ben_type").ToString
                l_FlexContribution.ErrMsg = "SUCCESS"
                FlexContributionList.Add(l_FlexContribution)
            Next
        Catch ex As Exception
            l_FlexContribution = New FlexContribution
            l_FlexContribution.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FlexContributionList.Add(l_FlexContribution)
        Finally
            dsFlxCon.Clear()
            daFlxCon.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlexContributionList
    End Function

    Public Class FlexContribution
        Private _prt_con_amt_id As String
        Private _amount As String
        Private _effective_date As String
        Private _termination_date As String
        Private _remarks As String
        Private _pln_prt_id As String
        Private _flx_ben_id As String
        Private _flx_ben_type As String
        Private _errMsg As String

        Public Property prt_con_amt_id() As String
            Get
                Return Me._prt_con_amt_id
            End Get
            Set(ByVal value As String)
                If Me._prt_con_amt_id <> value Then
                    Me._prt_con_amt_id = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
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

        Public Property remarks() As String
            Get
                Return Me._remarks
            End Get
            Set(ByVal value As String)
                If Me._remarks <> value Then
                    Me._remarks = value
                End If
            End Set
        End Property

        Public Property pln_prt_id() As String
            Get
                Return Me._pln_prt_id
            End Get
            Set(ByVal value As String)
                If Me._pln_prt_id <> value Then
                    Me._pln_prt_id = value
                End If
            End Set
        End Property

        Public Property flx_ben_id() As String
            Get
                Return Me._flx_ben_id
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_id <> value Then
                    Me._flx_ben_id = value
                End If
            End Set
        End Property

        Public Property flx_ben_type() As String
            Get
                Return Me._flx_ben_type
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_type <> value Then
                    Me._flx_ben_type = value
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
    Public Shared Function GetFlexConPrt(ByVal pln_prt_id As Int32) As System.Collections.Generic.IList(Of FlexConPrt)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFlxConPrt As New OracleDataAdapter
        Dim dsFlxConPrt As New DataSet()
        Dim FlexConPrtList As New System.Collections.Generic.List(Of FlexConPrt)
        Dim l_FlexConPrt As New FlexConPrt
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlexConPrt = New FlexConPrt
            l_FlexConPrt.ErrMsg = "Session Expired"
            FlexConPrtList.Add(l_FlexConPrt)
        End If


        Try
            query = " SELECT * FROM (                               " & _
                    "   SELECT                                      " & _
                    "       q.*                                     " & _
                    "       , rownum row_num                        " & _
                    "       FROM (                                  " & _
                    "           SELECT                              " & _
                    "               pc.prt_con_id                   " & _
                    "               , pc.pln_prt_id                 " & _
                    "               , pc.pln_pay_id                 " & _
                    "               , pc.flx_ben_id                 " & _
                    "               , pc.contribution_date          " & _
                    "               , pc.amount                     " & _
                    "               , pc.memo                       " & _
                    "               , pc.auto_generated_flag        " & _
                    "               , fbt.flx_ben_type              " & _
                    "           FROM                                " & _
                    "               participant_contributions pc    " & _
                    "               JOIN flex_benefit_types fbt ON ( fbt.flx_ben_id = pc.flx_ben_id  " & " ) " & _
                    "           WHERE                               " & _
                    "               pc.pln_prt_id = :P_PLN_PRT_ID   " & _
                    "           ORDER BY                            " & _
                    "               pc.contribution_date            " & _
                    "           ) q                                 " & _
                    "   ) "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number).Value = pln_prt_id
            daFlxConPrt.SelectCommand = cmd
            daFlxConPrt.Fill(dsFlxConPrt)

            For Each drFlxcon As DataRow In dsFlxConPrt.Tables(0).Rows
                l_FlexConPrt = New FlexConPrt
                l_FlexConPrt.prt_con_id = drFlxcon("prt_con_id").ToString
                l_FlexConPrt.pln_prt_id = drFlxcon("pln_prt_id").ToString
                l_FlexConPrt.pln_pay_id = drFlxcon("pln_pay_id").ToString
                l_FlexConPrt.flx_ben_id = drFlxcon("flx_ben_id").ToString
                If drFlxcon("contribution_date").ToString <> "" Then
                    l_FlexConPrt.contribution_date = Format(drFlxcon("contribution_date"), "MM-dd-yyyy")
                End If
                l_FlexConPrt.amount = String.Format("{0:n}", drFlxcon("amount"))
                l_FlexConPrt.memo = drFlxcon("memo").ToString
                l_FlexConPrt.auto_generated_flag = (drFlxcon("auto_generated_flag").ToString = "Y")
                l_FlexConPrt.flx_ben_type = drFlxcon("flx_ben_type").ToString
                l_FlexConPrt.row_num = drFlxcon("row_num").ToString
                l_FlexConPrt.ErrMsg = "SUCCESS"
                FlexConPrtList.Add(l_FlexConPrt)
            Next
        Catch ex As Exception
            l_FlexConPrt = New FlexConPrt
            l_FlexConPrt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FlexConPrtList.Add(l_FlexConPrt)
        Finally
            dsFlxConPrt.Clear()
            daFlxConPrt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlexConPrtList
    End Function

    Public Class FlexConPrt
        Private _prt_con_id As String
        Private _pln_prt_id As String
        Private _pln_pay_id As String
        Private _flx_ben_id As String
        Private _contribution_date As String
        Private _amount As String
        Private _memo As String
        Private _auto_generated_flag As Boolean
        Private _flx_ben_type As String
        Private _row_num As String
        Private _errMsg As String

        Public Property prt_con_id() As String
            Get
                Return Me._prt_con_id
            End Get
            Set(ByVal value As String)
                If Me._prt_con_id <> value Then
                    Me._prt_con_id = value
                End If
            End Set
        End Property

        Public Property pln_prt_id() As String
            Get
                Return Me._pln_prt_id
            End Get
            Set(ByVal value As String)
                If Me._pln_prt_id <> value Then
                    Me._pln_prt_id = value
                End If
            End Set
        End Property

        Public Property pln_pay_id() As String
            Get
                Return Me._pln_pay_id
            End Get
            Set(ByVal value As String)
                If Me._pln_pay_id <> value Then
                    Me._pln_pay_id = value
                End If
            End Set
        End Property

        Public Property flx_ben_id() As String
            Get
                Return Me._flx_ben_id
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_id <> value Then
                    Me._flx_ben_id = value
                End If
            End Set
        End Property

        Public Property contribution_date() As String
            Get
                Return Me._contribution_date
            End Get
            Set(ByVal value As String)
                If Me._contribution_date <> value Then
                    Me._contribution_date = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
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

        Public Property auto_generated_flag() As Boolean
            Get
                Return Me._auto_generated_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._auto_generated_flag <> value Then
                    Me._auto_generated_flag = value
                End If
            End Set
        End Property

        Public Property flx_ben_type() As String
            Get
                Return Me._flx_ben_type
            End Get
            Set(ByVal value As String)
                If Me._flx_ben_type <> value Then
                    Me._flx_ben_type = value
                End If
            End Set
        End Property

        Public Property row_num() As String
            Get
                Return Me._row_num
            End Get
            Set(ByVal value As String)
                If Me._row_num <> value Then
                    Me._row_num = value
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
    Public Shared Function GetBeneficiaries(ByVal prtBnfID As String, ByVal plnPrtID As String, ByVal selectMode As String) As System.Collections.Generic.IList(Of Beneficiaries)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAltKeyValue As New OracleDataAdapter
        Dim dsAltKeyValue As New DataSet
        Dim Beneficiaries As New Beneficiaries
        Dim query As String = String.Empty
        Dim BeneficiariesList As New System.Collections.Generic.List(Of Beneficiaries)

        If HttpContext.Current.Session("username") Is Nothing Then
            Beneficiaries = New Beneficiaries
            Beneficiaries.ErrMsg = "Session Expired"
            BeneficiariesList.Add(Beneficiaries)
        End If

        Try
            con.Open()

            If selectMode = "Select" Then

                query = " SELECT " & _
                                        "   prt_bnf_id                            prtBnfID" & _
                                        " , primary_beneficiary_flag              primaryBenFlag" & _
                                        " , relation                              relation" & _
                                        " , percentage                            percentage" & _
                                        " , title                                 title" & _
                                        " , last_name                             LastName" & _
                                        " , middle_initial                        middleInitial" & _
                                        " , first_name                            firstName" & _
                                        " , gender                                gender" & _
                                        " , birth_date                            birthDate" & _
                                        " , birth_date                            birth_date" & _
                                        " , addr_line_1                           addrLine1" & _
                                        " , addr_line_2                           addrLine2" & _
                                        " , city                                  city" & _
                                        " , state                                 state" & _
                                        " , zip                                   zip" & _
                                        " , home_phone_num                        homePhoNum" & _
                                        " , work_phone_num                        workPhoNum" & _
                                        " , cell_phone_num                        cellPhoNum" & _
                                        " , email                                 email" & _
                        " FROM " & _
                                        " part_beneficiaries " & _
                        " WHERE " & _
                                        "  pln_prt_id = " & plnPrtID
            End If

            cmd = New OracleCommand(query, con)
            daAltKeyValue.SelectCommand = cmd
            daAltKeyValue.Fill(dsAltKeyValue)

            For Each dr As DataRow In dsAltKeyValue.Tables(0).Rows
                Beneficiaries = New Beneficiaries

                Beneficiaries.prtBnfID = dr("prtBnfID").ToString
                Beneficiaries.primaryBenFlag = dr("primaryBenFlag").ToString
                Beneficiaries.relation = dr("relation").ToString
                Beneficiaries.percentage = dr("percentage").ToString
                Beneficiaries.title = dr("title").ToString
                Beneficiaries.LastName = dr("LastName").ToString
                Beneficiaries.middleInitial = dr("middleInitial").ToString
                Beneficiaries.firstName = dr("firstName").ToString
                Beneficiaries.gender = dr("gender").ToString
                If dr("birthDate").ToString <> "" Then
                    Beneficiaries.birthDate = Format(dr("birthDate"), "MM-dd-yyyy")
                End If
                Beneficiaries.addrLine1 = dr("addrLine1").ToString
                Beneficiaries.addrLine2 = dr("addrLine2").ToString
                Beneficiaries.city = dr("city").ToString
                Beneficiaries.state = dr("state").ToString
                Beneficiaries.zip = dr("zip").ToString
                Beneficiaries.homePhoNum = dr("homePhoNum").ToString
                Beneficiaries.workPhoNum = dr("workPhoNum").ToString
                Beneficiaries.cellPhoNum = dr("cellPhoNum").ToString
                Beneficiaries.email = dr("email").ToString
                Beneficiaries.ErrMsg = "SUCCESS"
                BeneficiariesList.Add(Beneficiaries)
            Next
        Catch ex As Exception
            Beneficiaries = New Beneficiaries
            Beneficiaries.ErrMsg = ex.Message.Replace("""", "'")
            BeneficiariesList.Add(Beneficiaries)
        Finally
            dsAltKeyValue.Clear()
            daAltKeyValue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BeneficiariesList
    End Function

    Public Class Beneficiaries
        Private _prtBnfID As Int32
        Private _primaryBenFlag As String
        Private _relation As String
        Private _title As String
        Private _LastName As String
        Private _middleInitial As String
        Private _firstName As String
        Private _percentage As String
        Private _gender As String
        Private _addrLine1 As String
        Private _addrLine2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _homePhoNum As String
        Private _workPhoNum As String
        Private _cellPhoNum As String
        Private _email As String
        Private _birthDate As String
        Private _errMsg As String

        Public Property prtBnfID() As Int32
            Get
                Return Me._prtBnfID
            End Get
            Set(ByVal value As Int32)
                If Me._prtBnfID <> value Then
                    Me._prtBnfID = value
                End If
            End Set
        End Property

        Public Property primaryBenFlag() As String
            Get
                Return Me._primaryBenFlag
            End Get
            Set(ByVal value As String)
                If Me._primaryBenFlag <> value Then
                    Me._primaryBenFlag = value
                End If
            End Set
        End Property

        Public Property relation() As String
            Get
                Return Me._relation
            End Get
            Set(ByVal value As String)
                If Me._relation <> value Then
                    Me._relation = value
                End If
            End Set
        End Property

        Public Property title() As String
            Get
                Return Me._title
            End Get
            Set(ByVal value As String)
                If Me._title <> value Then
                    Me._title = value
                End If
            End Set
        End Property

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property middleInitial() As String
            Get
                Return Me._middleInitial
            End Get
            Set(ByVal value As String)
                If Me._middleInitial <> value Then
                    Me._middleInitial = value
                End If
            End Set
        End Property

        Public Property firstName() As String
            Get
                Return Me._firstName
            End Get
            Set(ByVal value As String)
                If Me._firstName <> value Then
                    Me._firstName = value
                End If
            End Set
        End Property

        Public Property percentage() As String
            Get
                Return Me._percentage
            End Get
            Set(ByVal value As String)
                If Me._percentage <> value Then
                    Me._percentage = value
                End If
            End Set
        End Property

        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property addrLine1() As String
            Get
                Return Me._addrLine1
            End Get
            Set(ByVal value As String)
                If Me._addrLine1 <> value Then
                    Me._addrLine1 = value
                End If
            End Set
        End Property

        Public Property addrLine2() As String
            Get
                Return Me._addrLine2
            End Get
            Set(ByVal value As String)
                If Me._addrLine2 <> value Then
                    Me._addrLine2 = value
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

        Public Property homePhoNum() As String
            Get
                Return Me._homePhoNum
            End Get
            Set(ByVal value As String)
                If Me._homePhoNum <> value Then
                    Me._homePhoNum = value
                End If
            End Set
        End Property

        Public Property workPhoNum() As String
            Get
                Return Me._workPhoNum
            End Get
            Set(ByVal value As String)
                If Me._workPhoNum <> value Then
                    Me._workPhoNum = value
                End If
            End Set
        End Property

        Public Property cellPhoNum() As String
            Get
                Return Me._cellPhoNum
            End Get
            Set(ByVal value As String)
                If Me._cellPhoNum <> value Then
                    Me._cellPhoNum = value
                End If
            End Set
        End Property

        Public Property email() As String
            Get
                Return Me._email
            End Get
            Set(ByVal value As String)
                If Me._email <> value Then
                    Me._email = value
                End If
            End Set
        End Property

        Public Property birthDate() As String
            Get
                Return Me._birthDate
            End Get
            Set(ByVal value As String)
                If Me._birthDate <> value Then
                    Me._birthDate = value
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
    Public Shared Function GetPlanTabDepPlnPart(ByVal plnIDParam As String, ByVal plnPrtIDParam As String) As System.Collections.Generic.IList(Of GetPlanTabDepPlanPrtClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetPlanTabDepPlanPrtClass As New System.Collections.Generic.List(Of GetPlanTabDepPlanPrtClass)
        Dim l_GetPlanTabDepPlanPrtClass As New GetPlanTabDepPlanPrtClass
        Dim query As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetPlanTabDepPlanPrtClass.ErrMsg = "Session Expired"
            GetPlanTabDepPlanPrtClass.Add(l_GetPlanTabDepPlanPrtClass)
            Return GetPlanTabDepPlanPrtClass
        End If

        Try
            query = " SELECT * FROM (                                                                               " & _
                    "           SELECT                                                                              " & _
                    " 	            prt.Effective_date          effDate                                             " & _
                    " 	            , prt.Termination_date      termDate                                            " & _
                    " 	            , prt.pln_prt_id            plnPrtID                                            " & _
                    " 	            , prt.pty_id                ptyID                                               " & _
                    " 	            , (select  pty_pkg.get_rel_code(" & plnPrtIDParam & ", prt.pty_id) from dual) relationShip  " & _
                    " 	            , prt.pln_id                plnID                                               " & _
                    " 	            , prt.grp_ins_id            grpInsID                                            " & _
                    " 	            , prt.employee_flag                                                             " & _
                    " 	            , prt.billable_flag                                                             " & _
                    " 	            , pty.fid_ssn               fidSSN                                              " & _
                    " 	            , pty.dep_id                depID                                               " & _
                    " 	            , pty.first_name            firstName                                           " & _
                    "               , pty.middle_initial        midInitial                                          " & _
                    "               , pty.name                  name                                                " & _
                    "               , pty.suffix                suffix                                              " & _
                    "               , pty.dependent_ssn         depSSN                                              " & _
                    " 	            , DECODE (pty.gender , 'M' ,'Male','F','Female')     gender                     " & _
                    " 	            , pty.Birth_date            birthDate                                           " & _
                    "               , pty.date_of_death         dateOfDeath                                         " & _
                    "               , pty.member_id               member_id                              " & _
                    "           FROM                                                                                " & _
                    " 	            Plan_participants prt                                                           " & _
                    " 	            JOIN  Parties pty  ON(pty.pty_id = prt.pty_id))                                 " & _
                    " WHERE	                                            " & _
                    " 	    plnID = " & plnIDParam & " AND pty_pkg.pty_is_dependant(ptyID) = 'TRUE' AND pty_pkg.pty_dependant_of(" & plnPrtIDParam & ", ptyID) = 'TRUE' "



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetPlanTabDepPlanPrtClass = New GetPlanTabDepPlanPrtClass
                l_GetPlanTabDepPlanPrtClass.PlnPrtID = dr("PlnPrtID").ToString
                l_GetPlanTabDepPlanPrtClass.relationship = dr("relationship").ToString
                l_GetPlanTabDepPlanPrtClass.fidSSN = dr("fidSSN").ToString
                l_GetPlanTabDepPlanPrtClass.member_id = dr("member_id").ToString
                l_GetPlanTabDepPlanPrtClass.depID = dr("depID").ToString
                l_GetPlanTabDepPlanPrtClass.effDate = Format(dr("effDate"), "MM-dd-yyyy")
                If (dr("termDate").ToString <> "") Then
                    l_GetPlanTabDepPlanPrtClass.termDate = Format(dr("termDate"), "MM-dd-yyyy")
                Else
                    l_GetPlanTabDepPlanPrtClass.termDate = ""
                End If
                l_GetPlanTabDepPlanPrtClass.firstName = dr("firstName").ToString
                l_GetPlanTabDepPlanPrtClass.midInitial = dr("midInitial").ToString
                l_GetPlanTabDepPlanPrtClass.name = dr("name").ToString
                l_GetPlanTabDepPlanPrtClass.suffix = dr("suffix").ToString
                l_GetPlanTabDepPlanPrtClass.depSSN = dr("depSSN").ToString
                l_GetPlanTabDepPlanPrtClass.gender = dr("gender").ToString
                If (dr("birthDate").ToString <> "") Then
                    l_GetPlanTabDepPlanPrtClass.birthDate = Format(dr("birthDate"), "MM-dd-yyyy")
                Else
                    l_GetPlanTabDepPlanPrtClass.birthDate = ""
                End If
                If (dr("dateOfDeath").ToString <> "") Then
                    l_GetPlanTabDepPlanPrtClass.dateOfDeath = Format(dr("dateOfDeath"), "MM-dd-yyyy")
                Else
                    l_GetPlanTabDepPlanPrtClass.dateOfDeath = ""
                End If
                l_GetPlanTabDepPlanPrtClass.ErrMsg = "SUCCESS"
                GetPlanTabDepPlanPrtClass.Add(l_GetPlanTabDepPlanPrtClass)
            Next

        Catch ex As Exception
            l_GetPlanTabDepPlanPrtClass = New GetPlanTabDepPlanPrtClass
            l_GetPlanTabDepPlanPrtClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetPlanTabDepPlanPrtClass.Add(l_GetPlanTabDepPlanPrtClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPlanTabDepPlanPrtClass
    End Function

    Public Class GetPlanTabDepPlanPrtClass
        Private _PlnPrtID As Int32
        Private _relationship As String
        Private _fidSSN As String
        Private _member_id As String
        Private _depID As String
        Private _effDate As String
        Private _termDate As String
        Private _firstName As String
        Private _midInitial As String
        Private _name As String
        Private _suffix As String
        Private _depSSN As String
        Private _gender As String
        Private _birthDate As String
        Private _dateOfDeath As String
        Private _ErrMsg As String

        Public Property PlnPrtID As Int32
            Get
                Return Me._PlnPrtID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnPrtID <> value Then
                    Me._PlnPrtID = value
                End If
            End Set
        End Property

        Public Property relationship As String
            Get
                Return Me._relationship
            End Get
            Set(ByVal value As String)
                If Me._relationship <> value Then
                    Me._relationship = value
                End If
            End Set
        End Property

        Public Property fidSSN As String
            Get
                Return Me._fidSSN
            End Get
            Set(ByVal value As String)
                If Me._fidSSN <> value Then
                    Me._fidSSN = value
                End If
            End Set
        End Property
        Public Property member_id As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property depID As String
            Get
                Return Me._depID
            End Get
            Set(ByVal value As String)
                If Me._depID <> value Then
                    Me._depID = value
                End If
            End Set
        End Property

        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property termDate As String
            Get
                Return Me._termDate
            End Get
            Set(ByVal value As String)
                If Me._termDate <> value Then
                    Me._termDate = value
                End If
            End Set
        End Property

        Public Property firstName As String
            Get
                Return Me._firstName
            End Get
            Set(ByVal value As String)
                If Me._firstName <> value Then
                    Me._firstName = value
                End If
            End Set
        End Property

        Public Property midInitial As String
            Get
                Return Me._midInitial
            End Get
            Set(ByVal value As String)
                If Me._midInitial <> value Then
                    Me._midInitial = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property suffix As String
            Get
                Return Me._suffix
            End Get
            Set(ByVal value As String)
                If Me._suffix <> value Then
                    Me._suffix = value
                End If
            End Set
        End Property

        Public Property depSSN As String
            Get
                Return Me._depSSN
            End Get
            Set(ByVal value As String)
                If Me._depSSN <> value Then
                    Me._depSSN = value
                End If
            End Set
        End Property

        Public Property gender As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property birthDate As String
            Get
                Return Me._birthDate
            End Get
            Set(ByVal value As String)
                If Me._birthDate <> value Then
                    Me._birthDate = value
                End If
            End Set
        End Property

        Public Property dateOfDeath As String
            Get
                Return Me._dateOfDeath
            End Get
            Set(ByVal value As String)
                If Me._dateOfDeath <> value Then
                    Me._dateOfDeath = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetVolDepList(ByVal PrtCvgID As Int32) As System.Collections.Generic.IList(Of VolDepList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daVolDep As New OracleDataAdapter
        Dim dsVolDep As New DataSet()
        Dim VolDepList As New System.Collections.Generic.List(Of VolDepList)
        Dim l_vol_dep As New VolDepList
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_vol_dep = New VolDepList
            l_vol_dep.ErrMsg = "Session Expired"
            VolDepList.Add(l_vol_dep)
            Return VolDepList
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " & _
                            " vdc.vol_dep_cvg_id                            VolDepCvgID" & _
                            " , vdc.prt_cvg_id                              PrtCvgID " & _
                            " , vdc.pln_cvg_id                              PlnCvgID " & _
                            " , ct.cvg_typ_code                             CvgTypCode " & _
                            " , vdc.vol_relationship                        VolRel " & _
                            " , TO_CHAR(vdc.vol_birth_date,'MM-dd-rrrr')    BirthDate " & _
                            " , TO_CHAR(vdc.vol_volume,'999,999,999.99')    VolVolume " & _
                    " FROM " & _
                            " voluntary_dep_coverages       vdc " & _
                            " JOIN plan_coverage_types      pct  ON  (pct.pln_cvg_id = vdc.pln_cvg_id) " & _
                            " JOIN coverage_types           ct   ON  (ct.cvg_typ_id=pct.cvg_typ_id) " & _
                    " WHERE " & _
                            " vdc.prt_cvg_id = :P_PRT_CVG_ID "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PRT_CVG_ID", OracleType.Number).Value = PrtCvgID
            daVolDep.SelectCommand = cmd
            daVolDep.Fill(dsVolDep)

            For Each drVolDep As DataRow In dsVolDep.Tables(0).Rows
                l_vol_dep = New VolDepList
                l_vol_dep.VolDepCovID = drVolDep("VolDepCvgID").ToString
                l_vol_dep.PrtCvgID = drVolDep("PrtCvgID").ToString
                l_vol_dep.PlnCvgID = drVolDep("PlnCvgID").ToString
                l_vol_dep.CvgTypCode = drVolDep("CvgTypCode").ToString
                l_vol_dep.VolRel = drVolDep("VolRel").ToString
                l_vol_dep.BirthDate = drVolDep("BirthDate").ToString
                l_vol_dep.VolVolume = drVolDep("VolVolume").ToString
                l_vol_dep.ErrMsg = "SUCCESS"
                VolDepList.Add(l_vol_dep)
            Next
        Catch ex As Exception
            l_vol_dep = New VolDepList
            l_vol_dep.ErrMsg = ex.Message.ToString.Replace("""", "'")
            VolDepList.Add(l_vol_dep)
        Finally
            dsVolDep.Clear()
            daVolDep.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return VolDepList
    End Function

    Public Class VolDepList
        Private _VolDepCovID As Int32
        Private _PrtCvgID As Int32
        Private _PlnCvgID As Int32
        Private _CvgTypCode As String
        Private _VolRel As String
        Private _BirthDate As String
        Private _VolVolume As String
        Private _errMsg As String

        Public Property VolDepCovID As Int32
            Get
                Return _VolDepCovID
            End Get
            Set(ByVal value As Int32)
                If Me._VolDepCovID <> value Then
                    Me._VolDepCovID = value
                End If
            End Set
        End Property

        Public Property PrtCvgID As Int32
            Get
                Return _PrtCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._PrtCvgID <> value Then
                    Me._PrtCvgID = value
                End If
            End Set
        End Property

        Public Property PlnCvgID As Int32
            Get
                Return _PlnCvgID
            End Get
            Set(ByVal value As Int32)
                If Me._PlnCvgID <> value Then
                    Me._PlnCvgID = value
                End If
            End Set
        End Property

        Public Property CvgTypCode As String
            Get
                Return Me._CvgTypCode
            End Get
            Set(ByVal value As String)
                If Me._CvgTypCode <> value Then
                    Me._CvgTypCode = value
                End If
            End Set
        End Property

        Public Property VolRel As String
            Get
                Return Me._VolRel
            End Get
            Set(ByVal value As String)
                If Me._VolRel <> value Then
                    Me._VolRel = value
                End If
            End Set
        End Property

        Public Property BirthDate As String
            Get
                Return Me._BirthDate
            End Get
            Set(ByVal value As String)
                If Me._BirthDate <> value Then
                    Me._BirthDate = value
                End If
            End Set
        End Property

        Public Property VolVolume As String
            Get
                Return Me._VolVolume
            End Get
            Set(ByVal value As String)
                If Me._VolVolume <> value Then
                    Me._VolVolume = value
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

    '' Plans Tab ----------- End ''

End Class
