'' Who                  When            What  
'' ----------           -----------     -------
'' Vigneshwari          01-May-2015     Added GetCarriersList
''
'' Kumar                05-Nov-2015     Fixed Payroll report issue by adding additional condition in RunReport function
''                                      Added new webmethod ShowBlobDirFile
''
'' Karthik              30-Oct-2015     Added GetComboBankAccounts
'' Anandhi              16-Feb-2016     Added salary_required_flag in getPlans and GetPlanDetails function
'' Anandhi              23-Feb-2016     Added mbi_grp_num and removed amd_office_key columns in GetGroups function
''Siddharth             25-Mar-2016     In  GetAccrualTransactions, GetAccumulatorQueryValue function additionally implemented the filter condition
''Siddharth             06-Apr-2016     In GetPartyList, changed the addtional restriction for ucPartySearch.ascx. 
'' Yogesh               22-Apr-2016     Modified the query in GetPortalUserLocation function.
''Siddharth             10-May-2016     Added GetNotes, GetNotTypes, NotesEntry, UpdateNotes.
''Siddharth             16-Jun-2016     Added  UpdateAttachment, GetAttachmentType, RemoveAttachment, GetAttachment.
''Siddharth             17-Jun-2016     In GetNotes function,While no record i asigned the window title. And Get Accrualtransaction function changed the JOINs
''Siddharth             28-Jun-2016     In GetNotes function chnaged the Order by.
''Siddharth             01-Jul-2016     GetpartyList changed the where conditions.
''
''Ramsekar.K            07-Jul-2016     Change FilterCondition in GetPortalUserLocation function.
'' Anandhi.V            11-Jul-2016     To fix search issue when dob is given
''Saranya. A            20-Jul-2016     Added GetReportFileName for reportpages
''Santhi                01-Aug-2016     Change OrderBy in GetPlans function and Modify the query for passing Where Condition in GetPlanDetails function.
''
''Remalin,            09-Aug-2016     Changed query in GetPartyList function, Added RunTelerikReportWithButtonOff function.
''Saravanan
''
''Malathi               10-Aug-2016     Changed birth_date condition in matching_records function, format changed in Partydetails
''
'' Kumar                 23-Aug-2016     Added functions for ucInsuranceInfoClient user controls.
'', Jaiyanthi
'', Prasanna
''
'' Jaiyanthi            02-Sep-2016     For ucInsuranceInfoClient.ascx to save flipped images added updateFlippedImages().
''
'' Jaiyanthi            07-Sep-2016     For ucInsuranceInfoClient.ascx added to update Complete status in NEXT_DOC_SCANS in UpdateInsuranceInfo(),InsertInsuranceInfo().
''
'' Vijayalakshmi.R.S    07-Sep-2016     Added GetLetterList for preview letter in Notes
''
'' Jaiyanthi            14-Sep-2016     Added recognized_by_carrier Column in getStuInsuranceInfo().
''
'' Arantxa              15-Sep-2016     Modified OrderBy in the Function GetTrialBillGenerate()
''
'' Malathy              06-Oct-2016     Added GetAttachmentImage, GetAttachmentEDIImage Functions.
''
'' Karthik              07-Oct-2016     Added ToString function to windowTitle function in GetAttachment.
''
'' Surendar             17-Oct-2016     Added Attributes in the Function GetBillGenerate().
''
'' Karthik              20-Oct-2016     Added GetServerCurrentDate function.
''
'' Saranya. A           21-Oct-2016     Changed Blob Directory type in GetReportFileName and RunReport.
''
'' Surendar.R           18-Nov-2016     Added session expired Attributes in the function GetGroups().
''
'' Santhi               21-Nov-2016     Check expression.FieldValue <> "" Condition for all cases in GetFilterExpression function.
''
'' Vijayalakshmi.R.S    12-Dec-2016     Added EDIButtonValue in GetAttachment()
''
'' M.Ushanandhini       30-Dec-2016     New Column MPI_C_Code added ,replace "\'" into "''" in GrpNum and Name textbox in the function GetGrpList()
''
''Surendar.R            03-Jan-2017     Change Error message in the function GetGrpList and change the To char format in GetHistory.
''                                      
''M.Ushanandhini        05-Jan-2017     TRUNC the last_update_date and creation_date in GetAccumulatorQueryValue function.
''
'' Karthik              16-Jan-2017     Modified matching_records function to fetch principal_pty_id.
''
'' Poorna K             05-Jan-2017     Added GrpName,locationCode,locationDesc columns in GetPortalUserLocation Query
''
'' Jusmitha K           21-Apr-2017     Added Description as an attribute in GetBillGenerate.
''
'' Sridevi K R          20-Jul-2017     Added replace function for Password sending to Run rdf Report ( changed in RunReport function)
''
'' Karthik              15-Nov-2017     Removed if condition for four filter functions in GetFilterExpression method.
''
'' Sridevi K R          26-Mar-2018     Added replace function for Password sending to Run rdf Report ( changed in RunReport, GetReportFileName function)
''
'' Nathiya              29-Mar-2018     Removed restriction of binding only 15 records in Location description combobox in GetBillGenerate method.
''
'' Balkis               23-Apr-2018      Modified query in getStuBillPayOption to get the self pay reason id and reason.
''                                                     Added new parameter 'P_SELFPAY_REA_ID' in updStuBillPayOption.
''                                                     Added new webmethod 'GetSelfPayReasons'.''
''
'' Kavitha              04-Sep-2018    Added  P_WF_TASK_TXN_DTL_ID in GetAttachment() for Onboard Attachment
''
'' Anuranjana           08-Oct-2018    Added P_WF_RESP_ID in GetAttachment()
''
'' Malathy              05-Dec-2018    changed pln Id from interger to varchar param in GetAttachment()
''
'' Malathy              01-Feb-2019    Added notes paramter in InsertInsuranceInfo() and UpdateInsuranceInfo()
''
'' Rajaganapathy P      18-Feb-2019    Added  P_ADS_PRE_AUT_QUE_TXN_ID in GetAttachment() for InjuryPreAuth Attachment
''
'' Yohapriyadharshni S  18-Feb-2019    Added  P_ADH_INV_HDR_ID in GetAttachment() for Generate Invoice Attachment
''
'' Sathish Kumar S      26-Sep-2019    Added  P_REPR_RECP_ID in GetAttachment() for RepricingInvoiceReceipts Attachment
''
'' Uma Maheswari K       25-Sep-2019     Added P_ADH_REC_ID in GetAttachment() for Adhoc Invoice Receipts Attachment
''
'' Pavithra D           10-Dec-2019      Attachment changes based on latest response type
''
'' Priyadharshini P,
''  Suganya R           21-Jan-2020     Added DX Code and Procedure code description in customer service tab
''
'' Sathish S            10-Dec-2019    Added member_id column in GetAccrualTransactions() for Member ID changes.
''
'' Sahimeenal K         02-Jan-2020    Added member_id column in party_details(),GetPartyList(),GetPartyInfo()
''
'' Santhi               20-Jan-2020   Added GetMembersList function for getting Employee and Dependents in Enrollment-> RX Cards and changed GetRXCardTransactions, RequestRxCard
''                                      function for Member ID changes.
''
'' Balkis               23-Jan-2020    Made changes in matching_records webmethod
''
'' K. Jusmitha          03-Apr-2020    Cloud Migration - Changed Varchar as char(with size 2000/ doubled the size)
''
'' Vijaya Vaishnavi J M 28-Apr-2020    v$instance changes in GetReportFileName and RunReport function.
''
'' Yohapriya S,     05-Aug-2020      Added Trdx Report Calling in GetAttachmentEDIImage().
'' Sathish Kumar
''
''Sathish Kumar S       07-Oct-2020     Added Trdx Report Calling in GetAttachmentEDIImage() for EdiUb92Clm report.
''
'' Mahalakshmi C       29-Aug-2022      Added where condition for reduce the records in GetStudents webmethod.
''
'' Mahalakshmi C       31-Aug-2022      Reverted the changes back to changeset #13781.
''
'' Mahalakshmi C,      29-Aug-2022      Added  GetStudentNameList webmethod for search students.
'' Prema Latha R  
''
'' Mahalakshmi C       08-Sep-2022      Added alias name in GetStudentNameList.
''
'' Nandini R           28-Oct-2022      Made changes in GetAttachment() for ACH Agreements.
''=================================================================================================================================================================
Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.Services
Imports System.IO
Imports wsTelerikReport
' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsBackStage
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    '' Modified by Prasanna - Begin
    '' ModIfied by Anandhi  on 15-May-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("grpUniversity").ToString = "Y" Then
            whereCond = "AND g.school_flag='Y'"
        ElseIf context("Corporate").ToString = "Y" Then
            whereCond = "AND g.corporate_flag='Y'"
        End If
        '' Added by Karthik on 29-Dec-15
        If context.ContainsKey("additionalWhere") Then
            If context("additionalWhere").ToString <> "" Then
                whereCond = whereCond + context("additionalWhere").ToString
            End If
        End If

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " g.grp_num || ' (' || g.name || ') '  grpName " &
                             " , g.grp_id " &
                             " , g.grp_num " &
                             " , g.name " &
                             " , g.aca_report_basis" &
                             " , g.mbi_grp_num" &
                      " FROM " &
                             " groups g " &
                     " WHERE " &
                            EnterKeyCond &
                              whereCond &
                  " ORDER BY " &
                             " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("aca_report_basis") = dtRow("aca_report_basis").ToString()
                    itemData.Attributes("mbi_grp_num") = dtRow("mbi_grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    'Added By Bala on 04-Sep-2015- Bill Generate Info
    <WebMethod(EnableSession:=True)>
    Public Function GetBillGenerate(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""
        Dim whereCond As String = ""


        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" AND (UPPER(rl.description) LIKE UPPER('{0}') OR UPPER(g.grp_num) LIKE UPPER('{0}')) AND rl.rep_loc_id NOT IN (SELECT rep_loc_id FROM bill_gen_info)  ", match)
        End If


        If whereCond <> "" Then
            query = " SELECT " &
                                " rl.rep_loc_id " &
                                " , rl.rep_loc_code " &
                                " , rl.description " &
                                " , g.grp_id " &
                                " , g.grp_num " &
                                " , g.name " &
                     " FROM " &
                                " reporting_locations 	rl " &
                                " JOIN groups	        g	ON ( g.grp_id = rl.grp_id ) " &
                    " WHERE " &
                                 " rl.billable_flag = 'Y' " &
                                 whereCond &
                    " ORDER BY " &
                                " g.grp_num Asc,rl.rep_loc_code Asc "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBillGen As New OracleDataAdapter(cmd)
            Dim dtBillGen As New DataTable()

            Try
                con.Open()
                daBillGen.Fill(dtBillGen)
                For Each dtRow As DataRow In dtBillGen.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes.Add("grp_num", dtRow("grp_num").ToString())
                    itemData.Attributes.Add("name", dtRow("name").ToString())
                    itemData.Attributes.Add("description", dtRow("description").ToString())
                    itemData.Attributes.Add("rep_loc_code", dtRow("rep_loc_code").ToString())
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBillGen.Dispose()
                daBillGen.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    'Added By Revathy on 04-Sep-2015- Trial Bill
    <WebMethod(EnableSession:=True)>
    Public Function GetTrialBillGenerate(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim MatchCond As String = ""
        Dim match As String
        Dim whereCond As String = ""


        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"

            whereCond = " WHERE " &
                         " EXISTS ( " &
                        " SELECT " &
                            " rep_loc_id  " &
                        " FROM " &
                            " reporting_locations " &
                        " WHERE " &
                            " rep_loc_id = rl.rep_loc_id " &
                            "AND billable_flag = 'Y' " &
                              " ) "
            MatchCond = String.Format(" AND g.grp_num LIKE '{0}'", match)
        End If

        If whereCond <> "" Then
            query = " SELECT " &
                                " rl.rep_loc_id " &
                                " , rl.rep_loc_code " &
                                " , rl.description " &
                                " , g.grp_id " &
                                " , g.grp_num " &
                                " , g.name " &
                                " , rl.Bil_rate_break " &
                                " , rl.bil_census_break " &
                     " FROM " &
                                " reporting_locations 	rl " &
                                " JOIN groups	        g	ON ( g.grp_id = rl.grp_id ) " &
                                whereCond &
                                MatchCond &
                 " ORDER BY " &
                                " g.grp_num Asc,rl.rep_loc_code Asc "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBillGen As New OracleDataAdapter(cmd)
            Dim dtBillGen As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daBillGen.Fill(dtBillGen)

                If endOffset > dtBillGen.Rows.Count Then
                    endOffset = dtBillGen.Rows.Count
                End If

                If endOffset = dtBillGen.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtBillGen.Rows(DataItem)("grp_num").ToString()
                    itemData.Value = dtBillGen.Rows(DataItem)("rep_loc_id").ToString()
                    itemData.Attributes.Add("grp_id", dtBillGen.Rows(DataItem)("grp_id").ToString())
                    itemData.Attributes.Add("rep_loc_id", dtBillGen.Rows(DataItem)("rep_loc_id").ToString())
                    itemData.Attributes.Add("grp_num", dtBillGen.Rows(DataItem)("grp_num").ToString())
                    itemData.Attributes.Add("description", dtBillGen.Rows(DataItem)("description").ToString())
                    itemData.Attributes.Add("name", dtBillGen.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("rep_loc_code", dtBillGen.Rows(DataItem)("rep_loc_code").ToString())
                    itemData.Attributes.Add("Bil_rate_break", dtBillGen.Rows(DataItem)("Bil_rate_break").ToString())
                    itemData.Attributes.Add("bil_census_break", dtBillGen.Rows(DataItem)("bil_census_break").ToString())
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
                dtBillGen.Dispose()
                daBillGen.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetTreatyList(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Treaties)
        Dim Trtycon As New OracleConnection
        Dim Trtycmd As New OracleCommand
        Dim daTrty As New OracleDataAdapter
        Dim dsTrty As New DataSet()
        Dim TrtyList As New System.Collections.Generic.List(Of Treaties)
        Dim Treaties As New Treaties
        Dim TreatQry As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""
        Trtycon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If filterExpressionlist.Count = 0 Then
            l_filterExpression = filterExpressions
        End If
        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY effective_date DESC, termination_date DESC "
        End If

        Try
            Trtycon.Open()
            TreatQry = "SELECT * FROM ( " &
                                                     "SELECT " &
                                                                     " q.* " &
                                                                         " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                         " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                      " FROM ( " &
                                                                              "SELECT" &
                                                                                                 " t.description            Description " &
                                                                                                 ", t.effective_date " &
                                                                                                 ", t.termination_date " &
                                                                                                 ",TO_CHAR(t.effective_date,'mm-dd-yyyy')  EffDate" &
                                                                                                 ",TO_CHAR(t.termination_date,'mm-dd-yyyy') TermDate" &
                                                                                                 ", t.try_id           TryID " &
                                                                                         " FROM " &
                                                                                                 " treaties t " &
                                                                     " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                 " ) "


            Trtycmd = New OracleCommand(TreatQry, Trtycon)
            daTrty.SelectCommand = Trtycmd
            daTrty.Fill(dsTrty)

            For Each drTrty As DataRow In dsTrty.Tables(0).Rows
                Treaties = New Treaties
                Treaties.Description = drTrty("Description").ToString
                Treaties.EffDate = drTrty("EffDate").ToString
                Treaties.TermDate = drTrty("TermDate").ToString
                Treaties.TrtyId = drTrty("TryID").ToString
                Treaties.RowCount = dsTrty.Tables(0).Rows.Count
                Treaties.ErrMsg = "SUCCESS"
                TrtyList.Add(Treaties)
            Next
        Catch ex As Exception
            Treaties = New Treaties
            Treaties.ErrMsg = "Problem in retrieving Treaties List. Please contact Administrator"
            TrtyList.Add(Treaties)
        Finally
            dsTrty.Clear()
            daTrty.Dispose()
            Trtycmd.Dispose()
            Trtycon.Close()
        End Try

        Return TrtyList
    End Function

    Public Class Treaties
        Private _Description As String
        Private _EffDate As String
        Private _TermDate As String
        Private _TrtyID As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property TrtyId() As String
            Get
                Return Me._TrtyID
            End Get
            Set(ByVal value As String)
                If Me._TrtyID <> value Then
                    Me._TrtyID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    '' Added by Shahithya on 19-Aug-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetOrgUsers(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of OrgUsers)
        Dim conOrgUsr As New OracleConnection
        conOrgUsr.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdOrgUsr As New OracleCommand
        Dim daOrgUsr As New OracleDataAdapter
        Dim dsOrgUsr As New DataSet()
        Dim OrgUsers As New System.Collections.Generic.List(Of OrgUsers)
        Dim l_OrgUsr As New OrgUsers
        Dim query As String = String.Empty
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " UserName ", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                            " SELECT " &
                                                " ou.username     UserName " &
                                                " , ou.last_name      Lastname " &
                                                " , ou.first_name   FirstName " &
                                                " , ou.middle_initial   MI " &
                                                " , ou.Audit_percent  AuditPercent " &
                                                " , ou.Audit_dollar_threshold        AuditDollarThreshold " &
                                                " , ou.org_usr_id         OrgUsrID " &
                                            " FROM " &
                                                " organization_users ou " &
                                            " ORDER BY " &
                                                " UserName " &
                                                " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                        " ) "

                cmdOrgUsr = New OracleCommand(query, conOrgUsr)
                daOrgUsr.SelectCommand = cmdOrgUsr
                daOrgUsr.Fill(dsOrgUsr)

                For Each drOrgUsr As DataRow In dsOrgUsr.Tables(0).Rows
                    l_OrgUsr = New OrgUsers
                    l_OrgUsr.UserName = drOrgUsr("UserName").ToString
                    l_OrgUsr.LastName = drOrgUsr("LastName").ToString
                    l_OrgUsr.FirstName = drOrgUsr("FirstName").ToString
                    l_OrgUsr.MI = drOrgUsr("MI").ToString
                    l_OrgUsr.AuditPercent = drOrgUsr("AuditPercent").ToString
                    l_OrgUsr.AuditDollarThreshold = drOrgUsr("AuditDollarThreshold").ToString
                    l_OrgUsr.OrgUsrID = drOrgUsr("OrgUsrID").ToString

                    l_OrgUsr.RowCount = drOrgUsr("rows_count")
                    l_OrgUsr.ErrMsg = "SUCCESS"
                    OrgUsers.Add(l_OrgUsr)
                Next

            Catch ex As Exception
                l_OrgUsr = New OrgUsers
                l_OrgUsr.ErrMsg = "Problem in retrieving Organization User List. Please contact Administrator"
                OrgUsers.Add(l_OrgUsr)
            Finally
                dsOrgUsr.Clear()
                daOrgUsr.Dispose()
                cmdOrgUsr.Dispose()
                conOrgUsr.Close()
            End Try
        End If
        Return OrgUsers
    End Function

    Public Class OrgUsers
        Private _UserName As String
        Private _LastName As String
        Private _FirstName As String
        Private _MI As String
        Private _AuditPercent As String
        Private _AuditDollarThreshold As String
        Private _OrgUsrID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property UserName() As String
            Get
                Return Me._UserName
            End Get
            Set(ByVal value As String)
                If Me._UserName <> value Then
                    Me._UserName = value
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

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property AuditPercent() As String
            Get
                Return Me._AuditPercent
            End Get
            Set(ByVal value As String)
                If Me._AuditPercent <> value Then
                    Me._AuditPercent = value
                End If
            End Set
        End Property

        Public Property AuditDollarThreshold() As String
            Get
                Return Me._AuditDollarThreshold
            End Get
            Set(ByVal value As String)
                If Me._AuditDollarThreshold <> value Then
                    Me._AuditDollarThreshold = value
                End If
            End Set
        End Property

        Public Property OrgUsrID() As String
            Get
                Return Me._OrgUsrID
            End Get
            Set(ByVal value As String)
                If Me._OrgUsrID <> value Then
                    Me._OrgUsrID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    'Added by Balkis on 09-Oct-2014 - To bind groups in the grid
    'Added By Bala on 20-Apr-2015- Where condition in Function
    'Added by Anandhi on 06-May-2015 -New Column TaxId in Filter Condition
    'Added by M.Ushanandhini on 30-Dec-2016 - New Column MPI_C_Code added , replace "\'" into "''" in GrpNum and Name textbox
    'Added by Surendar on 03-Jan-2017 -Change the error message.
    <WebMethod(EnableSession:=True)>
    Public Function GetGrpList(ByVal whereCond As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Group)
        Dim conGrp As New OracleConnection
        Dim cmdGrp As New OracleCommand
        Dim daGrp As New OracleDataAdapter
        Dim dsGrp As New DataSet()
        Dim GrpList As New System.Collections.Generic.List(Of Group)
        Dim Group As New Group
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""
        If whereCond <> "" Then
            whereCondition = " WHERE " + whereCond
        End If

        If HttpContext.Current.Session("username") Is Nothing Then
            Group = New Group
            Group.ErrMsg = "Session Expired"
            GrpList.Add(Group)
            Return GrpList
        End If

        conGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.ColumnUniqueName = "Name" Or expression.ColumnUniqueName = "GrpNum" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = expression.FieldValue.Replace("\'", "''")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY GrpNum "
        End If

        Try
            conGrp.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                                 "SELECT" &
                                                                                                    " g.grp_num           GrpNum " &
                                                                                                    ", g.name             Name " &
                                                                                                    ", g.grp_id           GrpID " &
                                                                                                    ", g.tax_id           TaxID " &
                                                                                                    ", g.mpi_c_code       MPI_C_Code " &
                                                                                                    ", g.aca_report_basis AcaReportBasis" &
                                                                                " FROM " &
                                                                                                    " groups g " &
                                                                                                    whereCondition &
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                    " ) "

            cmdGrp = New OracleCommand(query, conGrp)
            daGrp.SelectCommand = cmdGrp
            daGrp.Fill(dsGrp)

            For Each drGrp As DataRow In dsGrp.Tables(0).Rows
                Group = New Group
                Group.GrpNum = drGrp("GrpNum").ToString
                Group.Name = drGrp("Name").ToString
                Group.GrpID = drGrp("GrpID").ToString
                Group.TaxID = drGrp("TaxID").ToString
                Group.MPI_C_Code = drGrp("MPI_C_Code").ToString
                Group.AcaReportBasis = drGrp("AcaReportBasis").ToString
                Group.RowCount = dsGrp.Tables(0).Rows.Count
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

    'Added by Balkis on 09-0ct-2014 - To filter records based on the filter expression
    'Added by Santhi on 21-Nov-2016 - Check expression.FieldValue <> "" Condition in all cases
    <WebMethod()>
    Public Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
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

    <WebMethod(EnableSession:=True)>
    Public Function GetPartyList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal grp_id As String, ByVal showall_party As String) As System.Collections.Generic.IList(Of Party)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim WhereCondition As String = ""
        Dim SelectQuery As String
        If grp_id <> "" Then
            WhereCondition = "AND grp_id = " & grp_id
        Else
            WhereCondition = "AND max_grp_ins_flag = 'Y'"
        End If
        If showall_party = "N" Then
            WhereCondition = WhereCondition + " AND employee_flag = 'Y'"
        End If
        SelectQuery = " SELECT DISTINCT " &
                            " last_name                 LastName " &
                            " , first_name              FirstName " &
                            " , fid_ssn                 SSN " &
                            " , member_id               member_id" &
                            " , middle_initial          MI " &
                            " , suffix " &
                            " , birth_date              DOB " &
                            " , pty_id                  PtyID " &
                            " , student_flag " &
                            " , student_id " &
                            " , stu_id " &
                            " , grp_num " &
                            " , grp_name                name " &
                    " FROM " &
                            " vw_party_search " &
                    " WHERE " &
                            " 1 = 1 " & WhereCondition

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        If (filterExpression <> "" Or grp_id <> "") Then

            Try


                conParty.Open()
                query = " SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                SelectQuery &
                                                                " ORDER BY " &
                                                                         " LastName, FirstName " &
                                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                  " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)
                cmdParty.Dispose()


                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New Party
                    l_party.LastName = drParty("LastName").ToString
                    l_party.FirstName = drParty("FirstName").ToString
                    l_party.SSN = drParty("SSN").ToString
                    l_party.member_id = drParty("member_id").ToString
                    l_party.MI = drParty("MI").ToString
                    l_party.Suffix = drParty("Suffix").ToString
                    If drParty("DOB").ToString <> "" Then
                        l_party.DOB = Format(drParty("DOB"), "MM-dd-yyyy")
                    End If
                    l_party.PtyID = drParty("PtyID").ToString
                    l_party.Stu_Flag = drParty("student_flag").ToString
                    l_party.stu_id = drParty("stu_id").ToString
                    l_party.Student_id = drParty("student_id").ToString
                    l_party.grp_num = drParty("grp_num").ToString
                    l_party.name = drParty("name").ToString
                    l_party.RowCount = drParty("rows_count").ToString
                    l_party.ErrMsg = "SUCCESS"
                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New Party
                l_party.ErrMsg = ex.Message.Replace("""", "'")
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If

        Return partyList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetPartyInfo(ByVal ptyID As String) As String
        Dim l_partyInfo As String = ""
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim drParty As OracleDataReader

        Try
            Dim query As String = String.Format(" SELECT " &
                                                         " fid_ssn	SSN " &
                                                         " , first_name FirstName " &
                                                         " , middle_initial	MI " &
                                                         " , name	LastName " &
                                                         " , suffix	Suffix " &
                                                         " , gender " &
                                                         " , TO_CHAR(birth_date, 'MM/dd/yyyy')		DOB " &
                                                         " , marital_status " &
                                                         " , member_id      member_id" &
                                            " FROM " &
                                                     " parties " &
                                            " WHERE " &
                                                     " pty_id = {0} ", ptyID)

            conParty.Open()
            cmdParty = New OracleCommand(query, conParty)
            drParty = cmdParty.ExecuteReader()

            If drParty.HasRows Then
                drParty.Read()
                l_partyInfo = String.Format("{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}", drParty("SSN").ToString, drParty("FirstName").ToString, drParty("MI").ToString, drParty("LastName").ToString _
                                        , drParty("Suffix").ToString, drParty("gender").ToString, drParty("DOB").ToString, drParty("marital_status").ToString, drParty("member_id").ToString)
                drParty.Close()
            End If
            drParty.Dispose()
        Catch ex As Exception
            l_partyInfo = "Error"
        Finally
            cmdParty.Dispose()
            conParty.Close()
        End Try

        Return l_partyInfo
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function RunReport(ByVal filename As String, ByVal destformat As String, ByVal paramlist As String) As String

        Server.ScriptTimeout = 3600
        ' Connection Open string
        Dim constr As New OracleConnection
        Dim cmdquery As New OracleCommand
        Dim dr As OracleDataReader
        Dim query As String = String.Empty
        Dim _FileName As String
        ' Local Variables for forming the URL
        Dim rptservername As String
        Dim rptserverip As String
        Dim rptlocalservername As String = ""
        Dim rptconnstring As String = ""
        Dim rptdestformat As String = ""
        Dim rptfileextension As String = ""
        Dim l_att_dir As String = ""
        Dim path As String
        Dim retmsg As String = "Success"
        Dim desname As String
        Dim fs As FileStream
        constr.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        ' Get the Connection String
        If Session("UserName") Is Nothing And Session("blob_dir") Is Nothing Then
            Server.Transfer("~/WelcomeScreen.aspx")
        Else
            rptconnstring = Session("UserName") + "/" + RemoveSpecialChar(Session("login_pwd")) + "@" + Session("login_db")
        End If

        ' Get the Local Host Name
        Try
            constr.Open()
            query = "SELECT LOWER(SYS_CONTEXT('USERENV', 'SERVER_HOST'))       host_name" &
                            ", cla_port_rep_seq.nextval     random_num" &
                            ", ecs_pkg.get_blob_dir('RDF_REPORT') att_dir" &
                    " FROM DUAL "
            cmdquery = New OracleCommand(query, constr)
            dr = cmdquery.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                rptlocalservername = dr("host_name").ToString
                desname = filename + dr("random_num").ToString
                l_att_dir = dr("att_dir").ToString
            End If

        Catch ex As Exception
            retmsg = "Problem in loading report. Please contact Administrator"
        Finally
            dr.Close()
            cmdquery.Dispose()
            constr.Close()
        End Try

        ' Get the Report Server Name
        If Session("login_db").ToString.ToUpper = "ECSDEV" Then
            rptservername = "reports.inpoweriq.com"
            rptserverip = "10.0.13.4"
        ElseIf Session("login_db").ToString.ToUpper = "ECSP" And rptlocalservername = "reports.inpoweriq.com" Then
            rptservername = "reports.inpoweriq.com"
            rptserverip = "10.0.13.4"
        ElseIf Session("login_db").ToString.ToUpper = "ECSDEMO" Or Session("login_db").ToString.ToUpper = "ECSP" Then
            rptservername = "reports.inpoweriq.com"
            rptserverip = "10.0.13.4"
        End If

        ' Check the delimited format
        If destformat = "DELIMITEDDATA" Then
            rptdestformat = "DELIMITED+DELIMITED_HDR=YES"
            rptfileextension = ".xls"
        ElseIf destformat = "EXCEL" Then
            rptdestformat = "delimiteddata+mimetype=application/vnd.ms-excel"
            rptfileextension = ".xls"
        ElseIf destformat = "PDF" Then
            rptdestformat = "PDF"
            rptfileextension = ".pdf"
        ElseIf destformat = "DELIMITEDDATA+DELIMITED_HDR=NO" Then
            rptdestformat = "DELIMITEDDATA+DELIMITED_HDR=NO"
            rptfileextension = ".xls"
        ElseIf destformat = "DELIMITEDDATA_ONLY" Then
            rptdestformat = "DELIMITEDDATA"
            rptfileextension = ".xls"
        End If

        'Forming the URL
        path = "http://" + rptserverip + "/reports/rwservlet?report=" + filename + ".rdf+server=" + rptservername + "+userid=" + rptconnstring + "+destype=FILE" + "+desformat=" + rptdestformat + "+desname=" + l_att_dir + desname + rptfileextension + paramlist

        ' Run the Job
        Dim mess As New OracleParameter
        Try
            constr.Open()
            query = " DECLARE " &
                    "   l_http_req  UTL_HTTP.REQ ; " &
                    "   l_http_resp UTL_HTTP.RESP ; " &
                    " BEGIN " &
                    "   UTL_HTTP.SET_TRANSFER_TIMEOUT(3600) ; " &
                    "   l_http_req := UTL_HTTP.BEGIN_REQUEST('" & path & "') ; " &
                    "   l_http_resp := UTL_HTTP.GET_RESPONSE(l_http_req) ; " &
                    "   IF l_http_resp.status_code <> '200' THEN " &
                    "       :P_MESSAGE := 'Status - ' || l_http_resp.status_code || ' Reason - ' || l_http_resp.reason_phrase ;" &
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" &
                    "       RETURN ; " &
                    "   END IF ;" &
                    "   UTL_HTTP.END_RESPONSE(l_http_resp) ;" &
                    "   :P_MESSAGE := 'SUCCESS' ;" &
                    " EXCEPTION " &
                    "   WHEN OTHERS THEN " &
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" &
                    "       :P_MESSAGE := SQLERRM ;" &
                    " END ; "

            cmdquery = New OracleCommand(query, constr)
            mess = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            mess.Direction = ParameterDirection.Output
            cmdquery.Parameters.Add(mess)
            cmdquery.ExecuteNonQuery()
            mess.Value = mess.Value.ToString().Trim()

            If mess.Value <> "SUCCESS" Then
                retmsg = mess.Value.ToString.Replace("""", "'")
                Return retmsg
            End If
        Catch ex As Exception
            retmsg = "Problem in Server Request.Please contact Administrator."
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try
        ' Read from blob directory
        Dim filepath As String = Session("blob_dir") + desname + rptfileextension
        If File.Exists(filepath) Then
            _FileName = filepath
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        HttpContext.Current.Response.Clear()
        HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & desname & rptfileextension)

        If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(desname, 4) = ".PDF") Then
            HttpContext.Current.Response.ContentType = "application/pdf"
        Else
            HttpContext.Current.Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(filepath) Then
            HttpContext.Current.Response.TransmitFile(filepath)
        End If

        HttpContext.Current.Response.End()

        Return retmsg
    End Function


    '' Added by Saranya. A to get file for report pages
    <WebMethod(EnableSession:=True)>
    Public Function GetReportFileName(ByVal filename As String, ByVal destformat As String, ByVal paramlist As String) As String

        Server.ScriptTimeout = 3600
        ' Connection Open string
        Dim constr As New OracleConnection
        Dim cmdquery As New OracleCommand
        Dim dr As OracleDataReader
        Dim query As String = String.Empty
        Dim _FileName As String
        ' Local Variables for forming the URL
        Dim rptservername As String
        Dim rptserverip As String
        Dim rptlocalservername As String = ""
        Dim rptconnstring As String = ""
        Dim rptdestformat As String = ""
        Dim rptfileextension As String = ""
        Dim l_att_dir As String = ""
        Dim path As String
        Dim retmsg As String = "SUCCESS"
        Dim desname As String
        Dim fs As FileStream
        Dim retval As String = ""
        constr.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        ' Get the Connection String
        If Session("UserName") Is Nothing And Session("blob_dir") Is Nothing Then
            Server.Transfer("~/WelcomeScreen.aspx")
        Else
            rptconnstring = Session("UserName") + "/" + RemoveSpecialChar(Session("login_pwd")) + "@" + Session("login_db")
        End If

        ' Get the Local Host Name
        Try
            constr.Open()
            query = "SELECT LOWER(SYS_CONTEXT('USERENV', 'SERVER_HOST'))    host_name" &
                            ", cla_port_rep_seq.nextval     random_num" &
                            ", ecs_pkg.get_blob_dir('RDF_REPORT') att_dir" &
                    " FROM DUAL "
            cmdquery = New OracleCommand(query, constr)
            dr = cmdquery.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                rptlocalservername = dr("host_name").ToString
                desname = filename + dr("random_num").ToString
                l_att_dir = dr("att_dir").ToString
            End If

        Catch ex As Exception
            retmsg = "Problem in loading report. Please contact Administrator"
        Finally
            dr.Close()
            cmdquery.Dispose()
            constr.Close()
        End Try

        ' Get the Report Server Name
        If Session("login_db").ToString.ToUpper = "ECSDEV" Then
            '' Modified by Kavikumar
            rptservername = "_YourServerName"
            rptserverip = "_YourServerIP:8888"
        ElseIf Session("login_db").ToString.ToUpper = "ECSP" And rptlocalservername = "SPONGEBOB" Then
            rptservername = "_YourServerName"
            rptserverip = "_YourServerIP:8888"
        ElseIf Session("login_db").ToString.ToUpper = "ECSDEMO" Or Session("login_db").ToString.ToUpper = "ECSP" Then
            rptservername = "_YourServerName"
            rptserverip = "_YourServerIP:8888"
        End If

        ' Check the delimited format
        If destformat = "DELIMITEDDATA" Then
            rptdestformat = "DELIMITED+DELIMITED_HDR=YES"
            rptfileextension = ".xls"
        ElseIf destformat = "EXCEL" Then
            rptdestformat = "delimiteddata+mimetype=application/vnd.ms-excel"
            rptfileextension = ".xls"
        ElseIf destformat = "PDF" Then
            rptdestformat = "PDF"
            rptfileextension = ".pdf"
        ElseIf destformat = "DELIMITEDDATA+DELIMITED_HDR=NO" Then
            rptdestformat = "DELIMITEDDATA+DELIMITED_HDR=NO"
            rptfileextension = ".xls"
        ElseIf destformat = "DELIMITEDDATA_ONLY" Then
            rptdestformat = "DELIMITEDDATA"
            rptfileextension = ".xls"
        End If

        'Forming the URL
        path = "http://" + rptserverip + "/reports/rwservlet?report=" + filename + ".rdf+server=" + rptservername + "+userid=" + rptconnstring + "+destype=FILE" + "+desformat=" + rptdestformat + "+desname=" + l_att_dir + desname + rptfileextension + paramlist

        ' Run the Job
        Dim mess As New OracleParameter
        Try
            constr.Open()
            query = " DECLARE " &
                    "   l_http_req  UTL_HTTP.REQ ; " &
                    "   l_http_resp UTL_HTTP.RESP ; " &
                    " BEGIN " &
                    "   UTL_HTTP.SET_TRANSFER_TIMEOUT(3600) ; " &
                    "   l_http_req := UTL_HTTP.BEGIN_REQUEST('" & path & "') ; " &
                    "   l_http_resp := UTL_HTTP.GET_RESPONSE(l_http_req) ; " &
                    "   IF l_http_resp.status_code <> '200' THEN " &
                    "       :P_MESSAGE := 'Status - ' || l_http_resp.status_code || ' Reason - ' || l_http_resp.reason_phrase ;" &
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" &
                    "       RETURN ; " &
                    "   END IF ;" &
                    "   UTL_HTTP.END_RESPONSE(l_http_resp) ;" &
                    "   :P_MESSAGE := 'SUCCESS' ;" &
                    " EXCEPTION " &
                    "   WHEN OTHERS THEN " &
                    "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" &
                    "       :P_MESSAGE := SQLERRM ;" &
                    " END ; "

            cmdquery = New OracleCommand(query, constr)
            mess = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            mess.Direction = ParameterDirection.Output
            cmdquery.Parameters.Add(mess)
            cmdquery.ExecuteNonQuery()
            mess.Value = mess.Value.ToString().Trim()
            If mess.Value <> "SUCCESS" Then
                retmsg = mess.Value.ToString.Replace("""", "'")
                Return retmsg
            End If
        Catch ex As Exception
            retmsg = ex.Message.Replace("""", "'")
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try

        '' Read from blob directory
        Dim filepath As String = Session("blob_dir") + desname + rptfileextension
        If File.Exists(filepath) Then
            _FileName = desname + rptfileextension
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If
        retval = String.Format("{0}|{1}", retmsg, _FileName)

        Return retval
    End Function

    '' Webmethod to show any file from Blob directory to browser
    <WebMethod(EnableSession:=True)>
    Public Sub ShowBlobDirFile(ByVal fileNameWithExt As String)
        ' Read from blob directory
        Dim filepath As String = Session("blob_dir") & fileNameWithExt

        If File.Exists(filepath) = False Then
            filepath = Server.MapPath("EmptyFile.txt")
        End If

        HttpContext.Current.Response.Clear()
        HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & fileNameWithExt)

        If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(filepath, 4) = ".PDF") Then
            HttpContext.Current.Response.ContentType = "application/pdf"
        Else
            HttpContext.Current.Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(filepath) Then
            HttpContext.Current.Response.TransmitFile(filepath)
        End If

        HttpContext.Current.Response.End()
    End Sub

    <WebMethod(True)>
    Public Function checkSSOaccess() As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ErrMsg As OracleParameter
        Dim msg As String = "Failure"
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand("SELECT username FROM organization_users WHERE username='" & HttpContext.Current.Session("UserName").ToString.ToUpper & "' AND sso_active_flag='Y' ", con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count = 1 Then
                Dim ssoKey As String
                ssoKey = "bs" + Today.Year.ToString + Today.Month.ToString + Today.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString + "_" + New Random(DateTime.Now.Millisecond).Next.ToString
                'cmd = New OracleCommand("UPDATE organization_users SET sso_key='" & ssoKey.Trim & "' WHERE username='" & HttpContext.Current.Session("UserName").ToString.ToUpper.Trim & "'", con)
                'cmd.ExecuteNonQuery()
                If con.State = ConnectionState.Closed Then
                    con.Open()
                End If

                cmd = New OracleCommand("backstage_pkg.mng_sso_txns", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = "INSERT"
                cmd.Parameters.Add("P_FAILURE_MESSAGE", OracleType.VarChar, 10).Value = ""
                cmd.Parameters.Add("P_SSO_TXN_ID", OracleType.VarChar, 10).Value = ""
                cmd.Parameters.Add("P_SSO_KEY", OracleType.VarChar, 80).Value = ssoKey
                cmd.Parameters.Add("P_ORG_USR_ID", OracleType.VarChar, 10).Value = Session("org_usr_id")
                cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = ""
                cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 10).Value = ""
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                con.Close()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                msg = ssoKey
            ElseIf ds.Tables(0).Rows.Count = 0 Then
                msg = "NotCreated"
            Else
                msg = "Failure"
            End If
            'HttpContext.Current.Session.Timeout = HttpContext.Current.Session.Timeout
        Catch ex As Exception
            msg = "Failure"
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return msg
    End Function

    <WebMethod(True)>
    Public Function confirmNotes(ByVal NotesId As String, ByVal NotesContextSeq As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim Result As String = "SUCCESS"
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("not_pkg.create_confirmations", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_NOT_ID", OracleType.VarChar, 10).Value = NotesId
            cmd.Parameters.Add("P_CONF_CONTEXT_SEQ_ID", OracleType.VarChar, 10).Value = NotesContextSeq
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            Result = "FAILURE"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function
    ' Class to get the Combobox Items
    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    Public Class Group
        Private _GrpNum As String
        Private _AcaReportBasis As String
        Private _Name As String
        Private _GrpID As String
        Private _TaxID As String
        Private _MPI_C_Code As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property TaxID() As String
            Get
                Return Me._TaxID
            End Get
            Set(ByVal value As String)
                If Me._TaxID <> value Then
                    Me._TaxID = value
                End If
            End Set
        End Property

        Public Property MPI_C_Code() As String
            Get
                Return Me._MPI_C_Code
            End Get
            Set(ByVal value As String)
                If Me._MPI_C_Code <> value Then
                    Me._MPI_C_Code = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property AcaReportBasis() As String
            Get
                Return Me._AcaReportBasis
            End Get
            Set(ByVal value As String)
                If Me._AcaReportBasis <> value Then
                    Me._AcaReportBasis = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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


    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _member_id As String
        Private _MI As String
        Private _Suffix As String
        Private _DOB As String
        Private _ptyID As String
        Private _stu_flag As String
        Private _STU_ID As String
        Private _StudentId As String
        Private _RowCount As Integer
        Private _errMsg As String
        Private _grp_num As String
        Private _name As String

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

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property Stu_Flag() As String
            Get
                Return Me._stu_flag
            End Get
            Set(ByVal value As String)
                If Me._stu_flag <> value Then
                    Me._stu_flag = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._STU_ID
            End Get
            Set(ByVal value As String)
                If Me._STU_ID <> value Then
                    Me._STU_ID = value
                End If
            End Set
        End Property

        Public Property Student_id() As String
            Get
                Return Me._StudentId
            End Get
            Set(ByVal value As String)
                If Me._StudentId <> value Then
                    Me._StudentId = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
    End Class

    Public Class Plans
        Private _PlanNum As String
        Private _EffDate As String
        Private _TermDate As String
        Private _Description As String
        Private _FundingType As String
        Private _NotBill As String
        Private _rows_count As String
        Private _SalaryReqFlag As String
        Private _RateScheduleType As String
        Private _errMsg As String
        Private _pln_id As String
        Private _pln_fnd_id As String

        Public Property Pln_Num As String
            Get
                Return Me._PlanNum
            End Get
            Set(ByVal value As String)
                If Me._PlanNum <> value Then
                    Me._PlanNum = value
                End If
            End Set
        End Property

        Public Property Effective_Date() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property Termination_date() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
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

        Public Property Pln_fnd_typ_code() As String
            Get
                Return Me._FundingType
            End Get
            Set(ByVal value As String)
                If Me._FundingType <> value Then
                    Me._FundingType = value
                End If
            End Set
        End Property

        Public Property Non_Billable_flag() As String
            Get
                Return Me._NotBill

            End Get
            Set(ByVal value As String)
                If Me._NotBill <> value Then
                    Me._NotBill = value
                End If
            End Set

        End Property

        Public Property SalaryReqFlag() As String
            Get
                Return Me._SalaryReqFlag
            End Get
            Set(ByVal value As String)
                If Me._SalaryReqFlag <> value Then
                    Me._SalaryReqFlag = value
                End If
            End Set
        End Property

        Public Property RateScheduleType() As String
            Get
                Return Me._RateScheduleType
            End Get
            Set(ByVal value As String)
                If Me._RateScheduleType <> value Then
                    Me._RateScheduleType = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As Integer)
                If (Me._rows_count <> value) Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property PLN_ID() As String
            Get
                Return _pln_id
            End Get
            Set(ByVal value As String)
                If Me._pln_id <> value Then
                    Me._pln_id = value
                End If
            End Set
        End Property

        Public Property Pln_fnd_id() As String
            Get
                Return _pln_fnd_id
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_id <> value Then
                    Me._pln_fnd_id = value
                End If
            End Set
        End Property
    End Class

    ' Modified by Kavikumar on 11-Feb-2016 to add salary_required_flag\
    ' Remmove join condition on 01-Apr-2016 - Balkis
    ' Added Order By for Effective Date and Termination Date on 01-Aug-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetPlans(ByVal grpID As String, ByVal sortExperssion As String, ByVal filterExperssion As String) As System.Collections.Generic.IList(Of Plans)
        Dim conPlans As New OracleConnection
        conPlans.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPlans As New OracleCommand
        Dim daPlans As New OracleDataAdapter
        Dim dsplans As New DataSet()
        Dim PlansDetails As New System.Collections.Generic.List(Of Plans)
        Dim l_plans As New Plans
        Dim query As String = String.Empty

        sortExperssion = " ORDER BY " & If(sortExperssion = String.Empty, "Effective_date Desc, Termination_date Desc, pln_num", sortExperssion)
        If grpID <> "" Then
            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExperssion & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                               "SELECT " &
                                                                      " pp.pln_num" &
                                                                      " , pp.pln_id " &
                                                                      " , pp.Description " &
                                                                      " , pp.Effective_date " &
                                                                      " , pp.Termination_date " &
                                                                      " , pp.Non_billable_flag " &
                                                                      " , pp.pln_fnd_id" &
                                                                      " , pp.salary_required_flag" &
                                                                      " , pp.rate_schedule_type" &
                                                                " FROM " &
                                                                         " Plans pp" &
                                                                " WHERE " &
                                                                        " pp.grp_id = {0} " &
                                                            " ) q   WHERE  1 = 1 " & filterExperssion.ToUpper &
                                  " ) ", grpID)

                cmdPlans = New OracleCommand(query, conPlans)
                daPlans.SelectCommand = cmdPlans
                daPlans.Fill(dsplans)

                For Each drPlans As DataRow In dsplans.Tables(0).Rows
                    l_plans = New Plans
                    l_plans.Pln_Num = drPlans("Pln_Num").ToString
                    l_plans.Description = drPlans("Description").ToString
                    l_plans.Effective_Date = Format(Convert.ToDateTime(drPlans("Effective_Date")), "MM-dd-yyyy")
                    l_plans.Termination_date = Format(Convert.ToDateTime(drPlans("Termination_date")), "MM-dd-yyyy")
                    l_plans.Non_Billable_flag = drPlans("Non_billable_flag").ToString
                    l_plans.PLN_ID = drPlans("pln_id").ToString
                    l_plans.Pln_fnd_id = drPlans("Pln_fnd_id").ToString
                    l_plans.SalaryReqFlag = drPlans("salary_required_flag").ToString
                    l_plans.RateScheduleType = drPlans("rate_schedule_type").ToString
                    l_plans.RowCount = drPlans("rows_count").ToString
                    l_plans.ErrMsg = "SUCCESS"
                    PlansDetails.Add(l_plans)
                Next
            Catch ex As Exception
                l_plans = New Plans
                l_plans.ErrMsg = "Problem in retrieving Plan List. Please contact Administrator"
                PlansDetails.Add(l_plans)
            Finally
                dsplans.Clear()
                daPlans.Dispose()
                cmdPlans.Dispose()
                conPlans.Close()
            End Try
        End If
        Return PlansDetails

    End Function

    Public Class FlexProvider
        Private _addid As String
        Private _pty_id As String
        Private _pty_name As String
        Private _fid_ssn As String
        Private _address As String
        Private _effectivedate As String
        Private _terminationDate As String
        Private _addresstype As String
        Private __rows_count As String
        Private _ErrMsg As String

        Public Property Add_id() As String
            Get
                Return _addid
            End Get
            Set(ByVal value As String)
                If Me._addid <> value Then
                    Me._addid = value
                End If
            End Set
        End Property

        Public Property Pty_id() As String
            Get
                Return _pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property pty_name() As String
            Get
                Return _pty_name

            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return _fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property Address() As String
            Get
                Return _address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property

        Public Property Effective_date() As String
            Get
                Return _effectivedate
            End Get
            Set(ByVal value As String)
                If Me._effectivedate <> value Then
                    Me._effectivedate = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return _terminationDate
            End Get
            Set(ByVal value As String)
                If Me._terminationDate <> value Then
                    Me._terminationDate = value
                End If
            End Set
        End Property

        Public Property Address_type() As String
            Get
                Return _addresstype
            End Get
            Set(ByVal value As String)
                If Me._addresstype <> value Then
                    Me._addresstype = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me.__rows_count
            End Get
            Set(ByVal value As Integer)
                If (Me.__rows_count <> value) Then
                    Me.__rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetFLexProvider(ByVal sortExperssion As String, ByVal filterExperssion As String) As System.Collections.Generic.IList(Of FlexProvider)
        Dim ConProvider As New OracleConnection
        ConProvider.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim CmdProvider As New OracleCommand
        Dim daProvider As New OracleDataAdapter
        Dim dsProvider As New DataSet()
        Dim FlexProviderslist As New System.Collections.Generic.List(Of FlexProvider)
        Dim l_provider As New FlexProvider
        Dim query As String = String.Empty

        sortExperssion = " ORDER BY " & If(sortExperssion = String.Empty, "FID_SSN", sortExperssion)

        Try
            query = String.Format(" SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExperssion & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                           "SELECT " &
                                                                  " pav.pty_id" &
                                                                  " , pav.add_id " &
                                                                  " , pav.fid_ssn " &
                                                                  " , pav.pty_name " &
                                                                  " , pav.address " &
                                                                  " , pav.effective_date " &
                                                                  " , pav.termination_date" &
                                                                  " , pav.address_type" &
                                                            " FROM " &
                                                                     " party_address_view  pav" &
                                                           " WHERE " &
                                                                    " EXISTS " &
                                                                    "( SELECT " &
                                                                              " 1 " &
                                                                    " FROM " &
                                                                            "party_usages       pu " &
                                                                            "JOIN  party_types	pt	ON	( pt.pty_typ_id = pu.pty_typ_id )" &
                                                                    " WHERE " &
                                                                            " pu.pty_id = pav.pty_id " &
                                                                            " AND pt.pty_typ_code = 'PRO'  ) " &
                                                                   " ) q   WHERE  1 = 1 " & filterExperssion.ToUpper &
                                                                    " ) ")



            CmdProvider = New OracleCommand(query, ConProvider)
            daProvider.SelectCommand = CmdProvider
            daProvider.Fill(dsProvider)

            For Each drProvider As DataRow In dsProvider.Tables(0).Rows
                l_provider = New FlexProvider
                l_provider.Pty_id = drProvider("Pty_id").ToString
                l_provider.Add_id = drProvider("Add_id").ToString
                l_provider.fid_ssn = drProvider("fid_ssn").ToString
                l_provider.pty_name = drProvider("pty_name").ToString
                l_provider.Address = drProvider("Address").ToString
                l_provider.Effective_date = Format(Convert.ToDateTime(drProvider("Effective_date")), "MM-dd-yyyy")
                l_provider.termination_date = Format(Convert.ToDateTime(drProvider("termination_date")), "MM-dd-yyyy")
                l_provider.Address_type = drProvider("Address_type")
                l_provider.RowCount = drProvider("rows_count").ToString
                l_provider.ErrMsg = "SUCCESS"
                FlexProviderslist.Add(l_provider)
            Next
        Catch ex As Exception
            l_provider = New FlexProvider
            l_provider.ErrMsg = "Problem in reterieving Provider List. Please contact Administrator"
            FlexProviderslist.Add(l_provider)
        Finally
            dsProvider.Clear()
            daProvider.Dispose()
            CmdProvider.Dispose()
            ConProvider.Close()
        End Try

        Return FlexProviderslist

    End Function

    ' Created by siddharth '
    <WebMethod(EnableSession:=True)>
    Public Function GetNoteConfirmation(ByVal l_not_id As String) As Generic.List(Of GetNotelistConfirmation)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim daNoteConf As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsNoteConf As New Data.DataSet
        Dim NotesConfirmation As New Generic.List(Of GetNotelistConfirmation)()
        Dim NotesData As New GetNotelistConfirmation
        Try
            Dim NotesConfirmationQuery As String
            NotesConfirmationQuery = " SELECT " &
                                              "  not_conf_id " &
                                              " , not_id " &
                                              " , created_by " &
                                              " , TO_CHAR(creation_date, 'MM-DD-RRRR') creation_date " &
                                       " FROM " &
                                              "notes_confirmations nc " &
                                      " WHERE " &
                                              " nc.not_id =" & l_not_id &
                                   " ORDER BY " &
                                              " creation_date DESC, created_by "

            cmd = New OracleCommand(NotesConfirmationQuery, con)
            con.Open()
            daNoteConf = New OracleDataAdapter(cmd)
            daNoteConf.Fill(dsNoteConf)

            Dim i As Integer = 0
            For Each drNoteConfirmation As DataRow In dsNoteConf.Tables(0).Rows
                NotesData = New GetNotelistConfirmation()
                NotesData.Created_by = drNoteConfirmation.Item("created_by").ToString
                NotesData.Creation_date = drNoteConfirmation.Item("creation_date").ToString
                NotesData.not_conf_id = drNoteConfirmation.Item("not_conf_id").ToString
                NotesData.not_id = drNoteConfirmation.Item("not_id").ToString
                NotesData.Err_msg = "SUCCESS"
                NotesConfirmation.Add(NotesData)
            Next

            If NotesConfirmation.Count = 0 Then
                NotesData = New GetNotelistConfirmation
                NotesData.Err_msg = "NO RECORD"
                NotesConfirmation.Add(NotesData)
            End If
        Catch ex As Exception
            NotesData = New GetNotelistConfirmation()
            NotesData.Err_msg = "Problem in Retrieving Notes Confirmation. Please Contact Administrator"
            NotesConfirmation.Add(NotesData)

            If CBool(con.State) Then
                dsNoteConf.Dispose()
                daNoteConf.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                daNoteConf.Dispose()
                dsNoteConf.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return NotesConfirmation
    End Function

    ' Created by siddharth '
    Public Class GetNotelistConfirmation
        Private _not_conf_id, _not_id, _created_by, _creation_date, _Error_msg As String
        Public Sub New()
        End Sub
        Public Property not_conf_id As String
            Get
                Return Me._not_conf_id
            End Get
            Set(ByVal value As String)
                If (Me._not_conf_id <> value) Then
                    Me._not_conf_id = value
                End If
            End Set
        End Property

        Public Property not_id As String
            Get
                Return Me._not_id
            End Get
            Set(ByVal value As String)
                If (Me._not_id <> value) Then
                    Me._not_id = value
                End If
            End Set
        End Property

        Public Property Created_by As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If (Me._created_by <> value) Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property Creation_date As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If (Me._creation_date <> value) Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property Err_msg As String
            Get
                Return Me._Error_msg
            End Get
            Set(ByVal value As String)
                If (Me._Error_msg <> value) Then
                    Me._Error_msg = value
                End If
            End Set
        End Property
    End Class

    ' Created by siddharth '
    ' M.Ushanandhini added on 01-05-2017 for TRUNC the last_update_date and creation_date
    <WebMethod(EnableSession:=True)>
    Public Function GetAccumulatorQueryValue(ByVal l_PtyId As String, ByVal l_CoIns As String, ByVal l_CoPay As String, ByVal sortExpressions As String, ByVal filterExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As Generic.List(Of GetAccumulatorQueryListValue)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim daAccumBucket As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsAccumBuckt As New Data.DataSet
        Dim AccumulatorList As New Generic.List(Of GetAccumulatorQueryListValue)()
        Dim AccumulatorData As New GetAccumulatorQueryListValue
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""


        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "EffectiveDate" Or expression.FieldName = "Termdate" Or expression.FieldName = "lastUpdateDate" Or expression.FieldName = "creationdate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "accum_type, q.effective_date DESC, q.termination_date DESC", sortExpressions)

        Try

            Dim AccumulatorBucketQry As String

            AccumulatorBucketQry = "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                     " SELECT  " &
                                             "  ab.acc_buc_id " &
                                             " , at.acc_typ_id " &
                                             " , at.description                                                                            AccumulatorType " &
                                             " , a.acc_id " &
                                             " , a.acc_code                                                                                AccumulatorCode " &
                                             " , a.description                                                                             Description " &
                                             " , aat.accr_typ_id  " &
                                             " , aat.accr_typ_code                                                                         AccrualTypCode " &
                                             " , CASE WHEN ab.ind_accr_unit > 0 OR ab.fam_accr_unit > 0  THEN " &
                                                            " ab.ind_accr_unit ELSE ab.ind_accr_amt " &
                                                " END                                                                                   IndivAccrUnitAmt " &
                                             " , acm_pkg.get_accr_bucket_for (ab.acc_buc_id)                                             BucketFor " &
                                             " , CASE WHEN ab.ind_accr_unit > 0 OR ab.fam_accr_unit > 0 THEN " &
                                                            "  ab.fam_accr_unit ELSE ab.fam_accr_amt " &
                                                " END                                                                                   FamAccrUnitAmt " &
                                             " , ab.effective_date                                                                      EffectiveDate " &
                                             " , ab.termination_date                                                                    Termdate     " &
                                             " , ab.last_updated_by                                                                        lastUpdatedBy " &
                                             " , TRUNC(ab.last_update_date)                                                                        lastupdateDate   " &
                                             " , ab.created_by                                                                            createdBy " &
                                             " , TRUNC(ab.creation_date)                                                                      creationdate " &
                                             " , acm_pkg.get_accum_typ_desc(ab.acc_buc_id)             accum_type " &
                                             " , ab.effective_date " &
                                             " , ab.termination_date " &
                                  " FROM     " &
                                             " accum_buckets ab " &
                                             " JOIN  accumulators          a	ON (a.acc_id = ab.acc_id) " &
                                             " JOIN  accumulator_types   	at	ON (at.acc_typ_id = a.acc_typ_id) " &
                                             " JOIN  accum_accrual_types 	aat	ON (aat.accr_typ_id = ab.accr_typ_id) " &
                                  " WHERE    " &
                                             " ab.PTY_ID = " & l_PtyId & " " &
                                             " AND  a.acc_typ_id IN " &
                                             " ( " &
                                                " Select " &
                                                        " aa.acc_typ_id " &
                                                  " FROM " &
                                                        " accumulators aa " &
                                                 " minus " &
                                                " SELECT " &
                                                        "	acm_pkg.get_coin_acc_typ_id " &
                                                " FROM  " &
                                                        " 	dual " &
                                                " WHERE '" & l_CoIns & "' = 'N' " &
                                                " minus " &
                                                " SELECT" &
                                                        "	acm_pkg.get_copay_acc_typ_id " &
                                                " FROM  " &
                                                        "  dual " &
                                                " WHERE '" & l_CoPay & "' = 'N' " &
                                                " ) ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(AccumulatorBucketQry, con)

            con.Open()
            daAccumBucket = New OracleDataAdapter(cmd)
            daAccumBucket.Fill(dsAccumBuckt)
            Dim i As Integer = 0

            For Each drAccumBucket As DataRow In dsAccumBuckt.Tables(0).Rows
                AccumulatorData = New GetAccumulatorQueryListValue()
                AccumulatorData.AccBucId = drAccumBucket.Item("acc_buc_id").ToString
                AccumulatorData.AccId = drAccumBucket.Item("acc_id").ToString
                AccumulatorData.AccTypeId = drAccumBucket.Item("acc_typ_id").ToString
                AccumulatorData.AccrualTypeId = drAccumBucket.Item("accr_typ_id").ToString
                AccumulatorData.AccrualTypCode = drAccumBucket.Item("AccrualTypCode").ToString
                AccumulatorData.AccumulatorType = drAccumBucket.Item("AccumulatorType").ToString
                AccumulatorData.AccumulatorCode = drAccumBucket.Item("AccumulatorCode").ToString
                AccumulatorData.IndivAccrUnitAmt = drAccumBucket("IndivAccrUnitAmt").ToString
                AccumulatorData.BucketFor = drAccumBucket.Item("BucketFor").ToString
                AccumulatorData.FamAccrUnitAmt = drAccumBucket("FamAccrUnitAmt").ToString
                If drAccumBucket.Item("EffectiveDate").ToString <> "" Then
                    AccumulatorData.EffectiveDate = Format(drAccumBucket.Item("EffectiveDate"), "MM-dd-yyyy")
                End If
                If drAccumBucket.Item("Termdate").ToString <> "" Then
                    AccumulatorData.Termdate = Format(drAccumBucket.Item("Termdate"), "MM-dd-yyyy")
                End If
                AccumulatorData.lastUpdatedBy = drAccumBucket.Item("lastUpdatedBy").ToString
                If drAccumBucket.Item("lastUpdateDate").ToString <> "" Then
                    AccumulatorData.lastUpdateDate = Format(drAccumBucket.Item("lastUpdateDate"), "MM-dd-yyyy")
                End If
                AccumulatorData.createdBy = drAccumBucket.Item("createdBy").ToString
                If drAccumBucket.Item("creationdate").ToString <> "" Then
                    AccumulatorData.creationdate = Format(drAccumBucket.Item("creationdate"), "MM-dd-yyyy")
                End If
                AccumulatorData.Description = drAccumBucket.Item("description").ToString
                AccumulatorData.ErrMsg = "SUCCESS"
                AccumulatorList.Add(AccumulatorData)
            Next

        Catch ex As Exception
            AccumulatorData = New GetAccumulatorQueryListValue()
            AccumulatorData.ErrMsg = ex.Message.Replace("""", "'")
            AccumulatorList.Add(AccumulatorData)

            If CBool(con.State) Then
                dsAccumBuckt.Dispose()
                daAccumBucket.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally

            If CBool(con.State) Then
                daAccumBucket.Dispose()
                dsAccumBuckt.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return AccumulatorList
    End Function

    ' Created by siddharth '
    Public Class GetAccumulatorQueryListValue
        Private _acc_buc_id, _acc_typ_id, _AccumulatorType, _acc_id, _AccumulatorCode, _accr_typ_id, _AccrualTypCode, _IndivAccrUnitAmt, _BucketFor, _FamAccrUnitAmt, _EffectiveDate, _Termdate, _last_updated_by, _last_updated_date, _createdBy, _creationDate, _description, _ErrorMsg As String

        Public Sub New()
        End Sub
        Public Property AccBucId() As String
            Get
                Return Me._acc_buc_id
            End Get
            Set(ByVal value As String)
                If (Me._acc_buc_id <> value) Then
                    Me._acc_buc_id = value
                End If
            End Set
        End Property

        Public Property AccTypeId() As String
            Get
                Return Me._acc_typ_id
            End Get
            Set(ByVal value As String)
                If (Me._acc_typ_id <> value) Then
                    Me._acc_typ_id = value
                End If
            End Set
        End Property

        Public Property AccrualTypeId() As String
            Get
                Return Me._accr_typ_id
            End Get
            Set(ByVal value As String)
                If (Me._accr_typ_id <> value) Then
                    Me._accr_typ_id = value
                End If
            End Set
        End Property

        Public Property AccumulatorType() As String
            Get
                Return Me._AccumulatorType
            End Get
            Set(ByVal value As String)
                If (Me._AccumulatorType <> value) Then
                    Me._AccumulatorType = value
                End If
            End Set
        End Property

        Public Property AccId() As String
            Get
                Return Me._acc_id
            End Get
            Set(ByVal value As String)
                If (Me._acc_id <> value) Then
                    Me._acc_id = value
                End If
            End Set
        End Property

        Public Property AccumulatorCode() As String
            Get
                Return Me._AccumulatorCode
            End Get
            Set(ByVal value As String)
                If (Me._AccumulatorCode <> value) Then
                    Me._AccumulatorCode = value
                End If
            End Set
        End Property

        Public Property AccrualTypCode() As String
            Get
                Return Me._AccrualTypCode
            End Get
            Set(ByVal value As String)
                If (Me._AccrualTypCode <> value) Then
                    Me._AccrualTypCode = value
                End If
            End Set
        End Property

        Public Property IndivAccrUnitAmt() As String
            Get
                Return Me._IndivAccrUnitAmt
            End Get
            Set(ByVal value As String)
                If (Me._IndivAccrUnitAmt <> value) Then
                    Me._IndivAccrUnitAmt = value
                End If
            End Set
        End Property

        Public Property BucketFor As String
            Get
                Return Me._BucketFor
            End Get
            Set(ByVal value As String)
                If (Me._BucketFor <> value) Then
                    Me._BucketFor = value
                End If
            End Set
        End Property

        Public Property FamAccrUnitAmt() As String
            Get
                Return Me._FamAccrUnitAmt
            End Get
            Set(ByVal value As String)
                If (Me._FamAccrUnitAmt <> value) Then
                    Me._FamAccrUnitAmt = value
                End If
            End Set
        End Property

        Public Property EffectiveDate() As String
            Get
                Return Me._EffectiveDate
            End Get
            Set(ByVal value As String)
                If (Me._EffectiveDate <> value) Then
                    Me._EffectiveDate = value
                End If
            End Set
        End Property

        Public Property Termdate() As String
            Get
                Return Me._Termdate
            End Get
            Set(ByVal value As String)
                If (Me._Termdate <> value) Then
                    Me._Termdate = value
                End If
            End Set
        End Property

        Public Property lastUpdatedBy() As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If (Me._last_updated_by <> value) Then
                    Me._last_updated_by = value
                End If
            End Set
        End Property

        Public Property lastUpdateDate() As String
            Get
                Return Me._last_updated_date
            End Get
            Set(ByVal value As String)
                If (Me._last_updated_date <> value) Then
                    Me._last_updated_date = value
                End If
            End Set
        End Property

        Public Property createdBy() As String
            Get
                Return Me._createdBy
            End Get
            Set(ByVal value As String)
                If (Me._createdBy <> value) Then
                    Me._createdBy = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If (Me._description <> value) Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property creationdate() As String
            Get
                Return Me._creationDate
            End Get
            Set(ByVal value As String)
                If (Me._creationDate <> value) Then
                    Me._creationDate = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrorMsg
            End Get
            Set(ByVal value As String)
                If (Me._ErrorMsg <> value) Then
                    Me._ErrorMsg = value
                End If
            End Set
        End Property
    End Class

    ' Created by siddharth '
    <WebMethod(EnableSession:=True)>
    Public Function GetAccrualTransactions(ByVal l_Acc_Buc_id As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As Generic.List(Of GetAccrualTransactionListValue)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim daAccrualTransaction As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsAccrualTransaction As New Data.DataSet
        Dim AccrualTransactionList As New Generic.List(Of GetAccrualTransactionListValue)()
        Dim AccrualData As New GetAccrualTransactionListValue
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""


        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "Stamp" Or expression.FieldName = "DOSFrom" Or expression.FieldName = "DOSTo" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)

            If expression.ColumnUniqueName = "TrasactionType" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "q.acc_trn_id DESC", sortExpressions)

        Try
            Dim AccrualTransactionQuery As String
            AccrualTransactionQuery = "SELECT " &
                                              " q.* " &
                                              " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                              " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                     " FROM ( " &
                                     " SELECT " &
                                               " grp.grp_num                                                                            GrpNum " &
                                               " , grp.grp_id                                                                                  GrpID " &
                                               " , pln.pln_id                                                                                  PlnID  " &
                                               " , pln.pln_num                                                                          PlnNum " &
                                               " , bc.ben_code                                                                          BenCode " &
                                               " , CASE " &
                                               "            WHEN (NVL(pln_acc.individual_unit, 0) > 0 OR NVL(pln_acc.family_unit, 0) > 0) THEN " &
                                               "                        acc_txn.transaction_unit " &
                                               "            ELSE " &
                                               "                        acc_txn.transaction_amount " &
                                               " END                                                                     TransactionUnitAmt " &
                                               " , clm_h.claim_ref                                                       ClaimRef " &
                                               " , clm_det.dos_from                                                     DOSFrom " &
                                               " , clm_det.dos_to                                                       DOSTo " &
                                               " , clm_det.entered_prc_code                                              PrcCode " &
                                               " , pp.name || NVL2(pp.first_name, ', ' || pp.first_name, NULL)           ProviderName " &
                                               " , p.pty_num                                                             InsuredPtyNum " &
                                               " , p.pty_id                                                              PtyId " &
                                               " , p.name || NVL2(p.first_name, ', ' || p.first_name, NULL)              InsuredName " &
                                               " , acc_txn.open_balance_indiv                                            OpenBalIndiv " &
                                               " , acc_txn.open_balance_family                                           OpenBalFam " &
                                               " , pln_acc.no_of_family_members                                          NoOfMen " &
                                               " , pln_acc.individual_unit                                               IndivMaxUnit " &
                                               " , pln_acc.family_unit                                                   FamMaxUnit " &
                                               " , pln_acc.individual_amt                                                IndivMaxAmt " &
                                               " , pln_acc.family_amt                                                    FamMaxAmt " &
                                               " , acc_txn.active                                                        Active " &
                                               " , acc_txn.acc_trn_id " &
                                               " , TO_CHAR(acc_txn.time_stamp, 'MM-DD-RRRR HH:MI:SS AM')                 Stamp " &
                                               " , DECODE " &
                                                          " ( acc_txn.transaction_type " &
                                                          " , '0', 'Opening Balance' " &
                                                          " , 'A', 'Manual Adjustment' " &
                                                          " , 'S', 'Refer to Claim Line')                                TrasactionType " &
                                                          ", acc_txn.reason                                              Reason " &
                                               " , att_pkg.get_attachment_count(grp.grp_id, pln.pln_id, p.pty_id, 'Y')     Attach_count " &
                                               " , p.member_id                                                           member_id " &
                                      " FROM " &
                                             " accrual_transactions		acc_txn " &
                                             " LEFT JOIN " &
                                         " ( " &
                                             " claim_details       clm_det " &
                                             " JOIN parties		        p	ON (p.pty_id = clm_det.insured_pty_id)  " &
                                             " JOIN claim_hdrs		clm_h	ON (clm_h.clm_hdr_id = clm_det.clm_hdr_id) " &
                                             " JOIN parties		       pp	ON (pp.pty_id = clm_h.provider_pty_id)  " &
                                          " )    ON (clm_det.clm_det_id = acc_txn.clm_det_id) " &
                                             " LEFT JOIN " &
                                             " ( " &
                                             " plan_benefit_codes      pbc " &
                                             " JOIN benefit_codes		bc 	ON (bc.ben_id = pbc.ben_id) " &
                                             " )  ON (pbc.pln_ben_id = acc_txn.pln_ben_id)  " &
                                             " LEFT JOIN plan_accumulators	pln_acc	ON (pln_acc.pln_acc_id = acc_txn.pln_acc_id) " &
                                             " LEFT JOIN " &
                                         " ( " &
                                             " plan_participants          pln_part " &
                                             " JOIN plans		     pln	ON (pln.pln_id = pln_part.pln_id)  " &
                                             " JOIN groups		     grp	ON (grp.grp_id = pln.grp_id)  " &
                                             " ) ON (pln_part.pln_prt_id = acc_txn.pln_prt_id)  " &
                                     " WHERE " &
                                             " acc_txn.acc_buc_id = " & l_Acc_Buc_id & " " &
                                             " AND acc_txn.process_flag = 'A' " &
                                  " ORDER BY " &
                                             " acc_txn.acc_trn_id DESC " &
                                             " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(AccrualTransactionQuery, con)
            con.Open()
            daAccrualTransaction = New OracleDataAdapter(cmd)
            daAccrualTransaction.Fill(dsAccrualTransaction)

            Dim i As Integer = 0

            For Each drAccrualTransaction As DataRow In dsAccrualTransaction.Tables(0).Rows
                AccrualData = New GetAccrualTransactionListValue()
                AccrualData.GrpNum = drAccrualTransaction.Item("GrpNum").ToString
                AccrualData.GrpID = drAccrualTransaction.Item("GrpID").ToString
                AccrualData.PlnID = drAccrualTransaction.Item("PlnID").ToString
                AccrualData.PlnNum = drAccrualTransaction.Item("PlnNum").ToString
                AccrualData.BenCode = drAccrualTransaction.Item("BenCode").ToString
                AccrualData.TransactionUnitAmt = drAccrualTransaction.Item("TransactionUnitAmt").ToString
                AccrualData.ClaimRef = drAccrualTransaction.Item("ClaimRef").ToString
                If drAccrualTransaction.Item("DOSFrom").ToString <> "" Then
                    AccrualData.DOSFrom = Format(drAccrualTransaction.Item("DOSFrom"), "MM-dd-yyyy")
                End If
                If drAccrualTransaction.Item("DOSTo").ToString <> "" Then
                    AccrualData.DOSTo = Format(drAccrualTransaction.Item("DOSTo"), "MM-dd-yyyy")
                End If
                AccrualData.PrcCode = drAccrualTransaction.Item("PrcCode").ToString
                AccrualData.ProviderName = drAccrualTransaction.Item("ProviderName").ToString
                AccrualData.InsuredPtyNum = drAccrualTransaction.Item("InsuredPtyNum").ToString
                AccrualData.InsuredName = drAccrualTransaction.Item("InsuredName").ToString
                AccrualData.OpenBalIndiv = drAccrualTransaction.Item("OpenBalIndiv").ToString
                AccrualData.OpenBalFam = drAccrualTransaction.Item("OpenBalFam").ToString
                AccrualData.NoOfMen = drAccrualTransaction.Item("NoOfMen").ToString
                AccrualData.IndivMaxAmt = String.Format("{0:n}", drAccrualTransaction("IndivMaxAmt"))
                AccrualData.FamMaxAmt = String.Format("{0:n}", drAccrualTransaction("FamMaxAmt"))
                AccrualData.IndivMaxUnit = drAccrualTransaction.Item("IndivMaxUnit").ToString
                AccrualData.FamMaxUnit = drAccrualTransaction.Item("FamMaxUnit").ToString
                AccrualData.Active = drAccrualTransaction.Item("Active").ToString
                AccrualData.Stamp = drAccrualTransaction.Item("Stamp").ToString
                AccrualData.TrasactionType = drAccrualTransaction.Item("TrasactionType").ToString
                AccrualData.Reason = drAccrualTransaction.Item("Reason").ToString
                AccrualData.Attach_count = drAccrualTransaction.Item("Attach_count").ToString
                AccrualData.member_id = drAccrualTransaction.Item("member_id").ToString
                AccrualData.ErrMsg = "SUCCESS"
                AccrualTransactionList.Add(AccrualData)
            Next

        Catch ex As Exception
            AccrualData = New GetAccrualTransactionListValue()
            AccrualData.ErrMsg = ex.Message.Replace("""", "'")
            AccrualTransactionList.Add(AccrualData)

            If CBool(con.State) Then
                dsAccrualTransaction.Dispose()
                daAccrualTransaction.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                daAccrualTransaction.Dispose()
                dsAccrualTransaction.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return AccrualTransactionList
    End Function

    ' Created by siddharth '
    Public Class GetAccrualTransactionListValue
        Private _grp_num, _grp_id, _pln_id, _pln_num, _transaction_unit_amt, _ben_code, _claim_ref, _dos_from, _dos_to, _entered_prc_code, _provider_name, _insured_pty_num, _insured_name, _open_balance_indiv, _open_balance_family, _no_of_men, _indiv_max_amt, _family_max_amt, _active, _indiv_max_unit, _family_max_unit, _time_stamp, _txn_type, _reason, _Error_msg, _Attach_count, _member_id As String

        Public Sub New()
        End Sub
        Public Property GrpNum() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If (Me._grp_num <> value) Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If (Me._grp_id <> value) Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property PlnID() As String
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As String)
                If (Me._pln_id <> value) Then
                    Me._pln_id = value
                End If
            End Set
        End Property

        Public Property PlnNum() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If (Me._pln_num <> value) Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property TransactionUnitAmt() As String
            Get
                Return Me._transaction_unit_amt
            End Get
            Set(ByVal value As String)
                If (Me._transaction_unit_amt <> value) Then
                    Me._transaction_unit_amt = value
                End If
            End Set
        End Property

        Public Property BenCode() As String
            Get
                Return Me._ben_code
            End Get
            Set(ByVal value As String)
                If (Me._ben_code <> value) Then
                    Me._ben_code = value
                End If
            End Set
        End Property

        Public Property ClaimRef() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If (Me._claim_ref <> value) Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property DOSFrom() As String
            Get
                Return Me._dos_from
            End Get
            Set(ByVal value As String)
                If (Me._dos_from <> value) Then
                    Me._dos_from = value
                End If
            End Set
        End Property

        Public Property DOSTo() As String
            Get
                Return Me._dos_to
            End Get
            Set(ByVal value As String)
                If (Me._dos_to <> value) Then
                    Me._dos_to = value
                End If
            End Set
        End Property

        Public Property PrcCode() As String
            Get
                Return Me._entered_prc_code
            End Get
            Set(ByVal value As String)
                If (Me._entered_prc_code <> value) Then
                    Me._entered_prc_code = value
                End If
            End Set
        End Property

        Public Property ProviderName() As String
            Get
                Return Me._provider_name
            End Get
            Set(ByVal value As String)
                If (Me._provider_name <> value) Then
                    Me._provider_name = value
                End If
            End Set
        End Property

        Public Property InsuredPtyNum() As String
            Get
                Return Me._insured_pty_num
            End Get
            Set(ByVal value As String)
                If (Me._insured_pty_num <> value) Then
                    Me._insured_pty_num = value
                End If
            End Set
        End Property

        Public Property InsuredName() As String
            Get
                Return Me._insured_name
            End Get
            Set(ByVal value As String)
                If (Me._insured_name <> value) Then
                    Me._insured_name = value
                End If
            End Set
        End Property

        Public Property OpenBalIndiv() As String
            Get
                Return Me._open_balance_indiv
            End Get
            Set(ByVal value As String)
                If (Me._open_balance_indiv <> value) Then
                    Me._open_balance_indiv = value
                End If
            End Set
        End Property

        Public Property OpenBalFam() As String
            Get
                Return Me._open_balance_family
            End Get
            Set(ByVal value As String)
                If (Me._open_balance_family <> value) Then
                    Me._open_balance_family = value
                End If
            End Set
        End Property

        Public Property NoOfMen() As String
            Get
                Return Me._no_of_men
            End Get
            Set(ByVal value As String)
                If (Me._no_of_men <> value) Then
                    Me._no_of_men = value
                End If
            End Set
        End Property

        Public Property IndivMaxAmt() As String
            Get
                Return Me._indiv_max_amt
            End Get
            Set(ByVal value As String)
                If (Me._indiv_max_amt <> value) Then
                    Me._indiv_max_amt = value
                End If
            End Set
        End Property

        Public Property FamMaxAmt() As String
            Get
                Return Me._family_max_amt
            End Get
            Set(ByVal value As String)
                If (Me._family_max_amt <> value) Then
                    Me._family_max_amt = value
                End If
            End Set
        End Property

        Public Property IndivMaxUnit() As String
            Get
                Return Me._indiv_max_unit
            End Get
            Set(ByVal value As String)
                If (Me._indiv_max_unit <> value) Then
                    Me._indiv_max_unit = value
                End If
            End Set
        End Property

        Public Property FamMaxUnit() As String
            Get
                Return Me._family_max_unit
            End Get
            Set(ByVal value As String)
                If (Me._family_max_unit <> value) Then
                    Me._family_max_unit = value
                End If
            End Set
        End Property


        Public Property Active() As String
            Get
                Return Me._active
            End Get
            Set(ByVal value As String)
                If (Me._active <> value) Then
                    Me._active = value
                End If
            End Set
        End Property

        Public Property Stamp() As String
            Get
                Return Me._time_stamp
            End Get
            Set(ByVal value As String)
                If (Me._time_stamp <> value) Then
                    Me._time_stamp = value
                End If
            End Set
        End Property

        Public Property TrasactionType() As String
            Get
                Return Me._txn_type
            End Get
            Set(ByVal value As String)
                If (Me._txn_type <> value) Then
                    Me._txn_type = value
                End If
            End Set
        End Property

        Public Property Reason() As String
            Get
                Return Me._reason
            End Get
            Set(ByVal value As String)
                If (Me._reason <> value) Then
                    Me._reason = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._Error_msg
            End Get
            Set(ByVal value As String)
                If (Me._Error_msg <> value) Then
                    Me._Error_msg = value
                End If
            End Set
        End Property

        Public Property Attach_count As String
            Get
                Return Me._Attach_count
            End Get
            Set(ByVal value As String)
                If Me._Attach_count <> value Then
                    Me._Attach_count = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetbenCodeValue(ByVal Ben_id As Int32, ByVal Acc_lvl_id As Int32, ByVal Pty_id As Int32) As String
        Dim l_BenValue As String = ""
        Dim con As New OracleConnection
        Dim Copay, Deductible, co_insurance, oop, max_limits, ErrMsg As New OracleParameter
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand

        Try
            Dim sQuery As String = " DECLARE " &
                                             " l_pln_clm_info_id NUMBER ; " &
                                             " l_message  VARCHAR2(1024) ; " &
                                     " BEGIN " &
                                             " IF  :P_BEN_ID  IS NOT NULL " &
                                             " AND :P_ACC_LVL_ID IS NOT NULL THEN " &
                                     " BEGIN " &
                                    " SELECT " &
                                             " pci.pln_clm_info_id " &
                                      " INTO " &
                                             " l_pln_clm_info_id " &
                                      " FROM " &
                                             " plan_participants pp " &
                                             " , plans p " &
                                             " , plan_claim_info pci " &
                                             " , plan_benefit_codes pbc " &
                                     " WHERE " &
                                                 " pp.pty_id = :P_PTY_ID " &
                                                 " AND pp.pln_id = p.pln_id " &
                                                 " AND p.pln_id = pci.pln_id " &
                                                 " AND pci.pln_clm_info_id = pbc.pln_clm_info_id " &
                                                 " AND TRUNC(sysdate) BETWEEN pp.effective_date " &
                                                 " AND NVL(pp.termination_date, p.termination_date) " &
                                                 " AND pbc.ben_id = :P_BEN_ID  " &
                                                 " AND pbc.acc_lvl_id = :P_ACC_LVL_ID ; " &
                                                 " /* Get Benefits */ " &
                                                            " acm_pkg.get_benefits(l_pln_clm_info_id " &
                                                            " , :P_BEN_ID " &
                                                            " , :P_ACC_LVL_ID " &
                                                            " , :P_CO_PAY " &
                                                            " , :P_DEDUCTIBLE " &
                                                            " , :P_CO_INSURANCE " &
                                                            " , :P_OOP " &
                                                            " , :P_MAX_LIMITS " &
                                                            " , l_message) ; " &
                           " IF l_message IS NOT NULL THEN " &
                                    " :P_MESSAGE := l_message ; " &
                           " END IF ; " &
                               " EXCEPTION " &
                                           " WHEN NO_DATA_FOUND THEN " &
                                               " :P_MESSAGE :='Member does not have a current plan for the benefit' ; " &
                                           " WHEN OTHERS THEN " &
                                  " NULL ; " &
                                   " END ; " &
                        " END IF ; " &
                " END ; "

            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BEN_ID", OracleType.Int32).Value = Ben_id
            cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Int32).Value = Acc_lvl_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = Pty_id

            Copay = New OracleParameter("P_CO_PAY", OracleType.Char, 120)
            Copay.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Copay)

            Deductible = New OracleParameter("P_DEDUCTIBLE", OracleType.Char, 120)
            Deductible.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Deductible)

            co_insurance = New OracleParameter("P_CO_INSURANCE", OracleType.Char, 120)
            co_insurance.Direction = ParameterDirection.Output
            cmd.Parameters.Add(co_insurance)

            oop = New OracleParameter("P_OOP", OracleType.Char, 120)
            oop.Direction = ParameterDirection.Output
            cmd.Parameters.Add(oop)

            max_limits = New OracleParameter("P_MAX_LIMITS", OracleType.Char, 2000)
            max_limits.Direction = ParameterDirection.Output
            cmd.Parameters.Add(max_limits)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            Copay.Value = Copay.Value.ToString().Trim()
            Deductible.Value = Deductible.Value.ToString().Trim()
            co_insurance.Value = co_insurance.Value.ToString().Trim()
            oop.Value = oop.Value.ToString().Trim()
            max_limits.Value = max_limits.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()


            l_BenValue = String.Format(" {0}|{1}|{2}|{3}|{4}|{5} ", Copay.Value, Deductible.Value, co_insurance.Value, oop.Value, max_limits.Value, ErrMsg.Value).ToString

            con.Close()
        Catch ex As Exception
            l_BenValue = "Error"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_BenValue
    End Function

    '' Added by Prasanna,Vigneshwari on 03-Apr-2015 - Begin
    <WebMethod(EnableSession:=True)>
    Public Function GetStudents(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)

        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then
                matchStr = context("matchStr").ToString.ToUpper & "%"
                'Modified by Balkis on 23-Apr-2014
                query = " SELECT " &
                                    " vpss.stud_last_name || ', ' || vpss.stud_first_name || ' (' || vpss.student_id || ') ' name " &
                                    " , vpss.stu_id " &
                        " FROM " &
                                    " vw_portal_select_stu vpss " &
                        " WHERE " &
                                    If(context("GrpID").ToString = "", "", " vpss.grp_id = " & context("GrpID").ToString & " AND ") &
                                    If(CBool(context("ShowAll")), "", " vpss.sel_for_active = 'Y' AND ") &
                                    " (vpss.stud_last_name LIKE '" & matchStr & "'" &
                                    "      OR vpss.student_id LIKE '" & matchStr & "'" &
                                    "      OR vpss.stud_first_name LIKE '" & matchStr & "')" &
                        " ORDER BY " &
                                    " 1 "
            End If

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)()
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("stu_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetStudentList(ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpression As String, ByVal ShowAll As String, ByVal cellCond As String) As System.Collections.Generic.IList(Of Student)
        Dim conStud As New OracleConnection
        conStud.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdStud As New OracleCommand
        Dim fromRecNo, toRecNo As Integer
        Dim daStud As New OracleDataAdapter
        Dim dsStud As New DataSet()
        Dim StudList As New System.Collections.Generic.List(Of Student)
        Dim stud As New Student
        Dim query As String = String.Empty
        Dim cellWhereCond As String = String.Empty

        If cellCond <> "" Then
            cellWhereCond = String.Format(" AND EXISTS ( " &
                                                " SELECT " &
                                                    " 1 " &
                                                " FROM " &
                                                    " contact_info_types	cit " &
                                                    " JOIN contact_info	ci	ON	( cit.inf_typ_id = ci.inf_typ_id ) " &
                                                " WHERE " &
                                                    " ci.pty_id = q.pty_id " &
                                                    " AND cit.inf_typ_code = 'CELL' " &
                                                    " AND TRUNC(SYSDATE) BETWEEN ci.effective_date AND NVL(ci.termination_date, TRUNC(SYSDATE)) " &
                                                    " AND ( ci.info = '{0}' OR ci.info ='{1}') " &
                                            " ) ", cellCond.Split("|")(0), cellCond.Split("|")(1))

        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        Try
            query = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                            " SELECT " &
                                                                    " p.name LastName " &
                                                                    " , p.first_name FirstName " &
                                                                    " , s.stu_id " &
                                                                    " , s.student_id StudentID " &
                                                                    " , p.birth_date BirthDate " &
                                                                    " , s.pty_id " &
                                                                    " , s.sport_id " &
                                                                    " , gi.grp_ins_id " &
                                                                    " , s.grp_id    GrpID " &
                                                                    " , (SELECT grp_num FROM groups g WHERE g.grp_id = gi.grp_id)  GrpNum " &
                                                                    " , portal_pkg.get_pty_cont_info(p.pty_id, 'CELL') Cell " &
                                                            " FROM " &
                                                                    " students s " &
                                                                    " JOIN parties p ON ( p.pty_id = s.pty_id ) " &
                                                                    " JOIN group_insured gi ON ( gi.pty_id = p.pty_id AND gi.grp_id = s.grp_id ) " &
                                                                    If(Not CBool(ShowAll),
                                                            " WHERE " &
                                                                    " ( TRUNC(SYSDATE) BETWEEN gi.hire_date AND NVL(gi.termination_date, TRUNC(SYSDATE)) OR ( gi.hire_date > TRUNC(SYSDATE) )  ) ", "") &
                                                            " ORDER BY  " &
                                                                    " LastName, FirstName " &
                                                    " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & cellWhereCond &
                                " ) "

            cmdStud = New OracleCommand(query, conStud)
            daStud.SelectCommand = cmdStud
            daStud.Fill(dsStud)


            For Each drStud As DataRow In dsStud.Tables(0).Rows
                stud = New Student
                stud.LastName = drStud("LastName").ToString
                stud.FirstName = drStud("FirstName").ToString
                stud.StudentID = drStud("StudentID").ToString
                If drStud("BirthDate").ToString <> "" Then
                    stud.BirthDate = Format(drStud("BirthDate"), "MM-dd-yyyy")
                End If
                stud.StuID = drStud("stu_id").ToString
                stud.PtyID = drStud("pty_id").ToString
                stud.GrpNum = drStud("GrpNum").ToString
                stud.Cell = drStud("Cell").ToString
                stud.RowCount = drStud("rows_count")
                stud.ErrMsg = "SUCCESS"
                StudList.Add(stud)
            Next
        Catch ex As Exception
            stud = New Student
            stud.ErrMsg = "Problem in retrieving student List. Please contact Administrator"
            StudList.Add(stud)
        Finally
            dsStud.Clear()
            daStud.Dispose()
            cmdStud.Dispose()
            conStud.Close()
        End Try

        Return StudList
    End Function

    ''Added by Vigneshwari  on 01-May-2015 

    <WebMethod(EnableSession:=True)>
    Public Function GetCarriersList(ByVal sortExpression As String, ByVal Carrier As String, ByVal zip As String, ByVal GrpID As String, ByVal BillThroughAMD As String) As System.Collections.Generic.IList(Of Carrier)
        Dim conStud As New OracleConnection
        conStud.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdStud As New OracleCommand

        Dim daCarrier As New OracleDataAdapter
        Dim dsCarrier As New DataSet()
        Dim CarrierList As New System.Collections.Generic.List(Of Carrier)
        Dim Carr As New Carrier
        Dim query As String = String.Empty
        Dim whereQury As String = ""
        Dim carrierNameSearch As String = ""
        Dim ZipSearch As String = ""
        Dim StateSearch As String = ""
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " vaic.carrier_name   ASC", sortExpression)


        Try
            If Carrier <> "" Then
                carrierNameSearch = " UPPER(vaic.carrier_name) like ('" & UCase(Trim(Carrier)) & "%' )"
            End If

            If BillThroughAMD = "Y" Then
                If zip <> "" Then
                    ZipSearch = " AND vaic.zip like ('" & UCase(Trim(zip)) & "%'  )"
                End If
            Else
                If zip <> "" Then
                    StateSearch = " AND vaic.state like ('" & UCase(Trim(zip)) & "%'  )"
                End If

            End If


            whereQury = " AND " & carrierNameSearch & ZipSearch & StateSearch & "  "


            query = " SELECT " &
                                                            "   vaic.ins_car_id                                                              ins_car_id " &
                                                            " , vaic.amd_ext_car_look_id                                                     amd_ext_car_look_id " &
                                                            " , vaic.carrier_name                                                            carrier_name " &
                                                            " , vaic.address_1                                                               address_1 " &
                                                            " , vaic.address_2                                                               address_2   " &
                                                            " , vaic.city                                                                    city   " &
                                                            " , vaic.state                                                                   state   " &
                                                            " , vaic.zip                                                                     zip " &
                                                            " , vaic.pm_ins_car_id                                                           pm_ins_car_id " &
                                                    " FROM " &
                                                        "  vw_amd_insurance_carriers     vaic " &
                                                    " WHERE " &
                                                            " vaic.grp_id = " & GrpID &
                                                            whereQury &
                                                            sortExpression

            cmdStud = New OracleCommand(query, conStud)
            daCarrier.SelectCommand = cmdStud
            daCarrier.Fill(dsCarrier)


            For Each drCarrier As DataRow In dsCarrier.Tables(0).Rows
                Carr = New Carrier
                Carr.ins_car_id = drCarrier("ins_car_id").ToString
                Carr.pm_ins_car_id = drCarrier("pm_ins_car_id").ToString
                Carr.amd_ext_car_look_id = drCarrier("amd_ext_car_look_id").ToString
                Carr.carrier_name = drCarrier("carrier_name").ToString
                Carr.address_1 = drCarrier("address_1").ToString
                Carr.address_2 = drCarrier("address_2").ToString
                Carr.city = drCarrier("city").ToString
                Carr.state = drCarrier("state").ToString
                Carr.zip = drCarrier("zip").ToString
                Carr.ErrMsg = "SUCCESS"
                CarrierList.Add(Carr)
            Next
        Catch ex As Exception
            Carr = New Carrier
            Carr.ErrMsg = "Problem in retrieving Carrier List. Please contact Administrator"
            CarrierList.Add(Carr)
        Finally
            dsCarrier.Clear()
            daCarrier.Dispose()
            cmdStud.Dispose()
            conStud.Close()
        End Try

        Return CarrierList
    End Function

    Public Class Carrier
        Private _ins_car_id As String
        Private _pm_ins_car_id As String
        Private _amd_ext_car_look_id As String
        Private _carrier_name As String
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _errMsg As String

        Public Property ins_car_id() As String
            Get
                Return Me._ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._ins_car_id <> value Then
                    Me._ins_car_id = value
                End If
            End Set
        End Property
        Public Property pm_ins_car_id() As String
            Get
                Return Me._pm_ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ins_car_id <> value Then
                    Me._pm_ins_car_id = value
                End If
            End Set
        End Property

        Public Property amd_ext_car_look_id() As String
            Get
                Return Me._amd_ext_car_look_id
            End Get
            Set(ByVal value As String)
                If Me._amd_ext_car_look_id <> value Then
                    Me._amd_ext_car_look_id = value
                End If
            End Set
        End Property

        Public Property carrier_name() As String
            Get
                Return Me._carrier_name
            End Get
            Set(ByVal value As String)
                If Me._carrier_name <> value Then
                    Me._carrier_name = value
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

    Public Class Student
        Private _LastName As String
        Private _FirstName As String
        Private _MiddleInitial As String
        Private _Suffix As String
        Private _StudentID As String
        Private _BirthDate As String
        Private _stuID As String
        Private _ptyID As String
        Private _RowCount As Integer
        Private _GrpNum As String
        Private _cell As String
        Private _errMsg As String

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

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property
        Public Property MiddleInitial() As String
            Get
                Return Me._MiddleInitial
            End Get
            Set(ByVal value As String)
                If Me._MiddleInitial <> value Then
                    Me._MiddleInitial = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property
        Public Property StudentID() As String
            Get
                Return Me._StudentID
            End Get
            Set(ByVal value As String)
                If Me._StudentID <> value Then
                    Me._StudentID = value
                End If
            End Set
        End Property

        Public Property BirthDate() As String
            Get
                Return Me._BirthDate
            End Get
            Set(ByVal value As String)
                If Me._BirthDate <> value Then
                    Me._BirthDate = value
                End If
            End Set
        End Property

        Public Property StuID() As String
            Get
                Return Me._stuID
            End Get
            Set(ByVal value As String)
                If Me._stuID <> value Then
                    Me._stuID = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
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

        Public Property Cell() As String
            Get
                Return Me._cell
            End Get
            Set(ByVal value As String)
                If Me._cell <> value Then
                    Me._cell = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
    Public Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""

        If context("Mode") <> "Edit" Then

            If context("matchStr").ToString <> "" Then
                matchStr = context("matchStr").ToString.ToUpper & "%"

                whereCond = String.Format(" EXISTS ( " &
                                                " SELECT " &
                                                    " 1 " &
                                                " FROM " &
                                                    " party_usages              pu " &
                                                    " JOIN party_types          pt            ON         ( pt.pty_typ_id = pu.pty_typ_id ) " &
                                                " WHERE " &
                                                    " pu.pty_id = p.pty_id " &
                                                    " AND pt.pty_typ_code IN ({0}) " &
                                            " ) " &
                                            " AND ( " &
                                                " p.fid_ssn like '{1}' " &
                                                " OR p.name like '{1}' " &
                                                " OR p.first_name like '{1}' " &
                                                " OR p.pty_num like '{1}' " &
                                            " ) ", context("partyTypes"), matchStr)
            End If

        Else
            whereCond = "p.pty_id = " & context("SelPtyID")
        End If

        If whereCond <> "" Then
            query = " SELECT " &
                                        " p.name || NVL2(p.first_name, ', ' || p.first_name, '') || ' (' || p.pty_num || ') ' PartyName " &
                                        " , p.fid_ssn " &
                                        " , p.name  " &
                                        " , p.first_name   " &
                                        " , DECODE(p.gender,'M','Male','F','Female') gender   " &
                                        " , TO_CHAR(p.birth_date,'MM-dd-yyyy')  birth_date " &
                                        " , p.marital_status   " &
                                        " , p.pty_id   " &
                                " FROM  " &
                                        " parties                  p  " &
                                " WHERE " &
                                        whereCond


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    If context("ShowSSN").ToString <> "Y" Then
                        itemData.Text = dtParty.Rows(DataItem)("PartyName").ToString()
                    Else
                        itemData.Text = dtParty.Rows(DataItem)("fid_ssn").ToString()
                    End If
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("name", dtParty.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("first_name", dtParty.Rows(DataItem)("first_name").ToString())
                    itemData.Attributes.Add("gender", dtParty.Rows(DataItem)("gender").ToString())
                    itemData.Attributes.Add("birth_date", dtParty.Rows(DataItem)("birth_date").ToString())
                    itemData.Attributes.Add("marital_status", dtParty.Rows(DataItem)("marital_status").ToString())
                    result.Add(itemData)
                Next

                'For Each drRow As DataRow In dtParty.Rows
                '    itemData = New RadComboBoxItemData()
                '    itemData.Text = drRow("PartyName").ToString()
                '    itemData.Value = drRow("pty_id").ToString()
                '    itemData.Attributes.Add("fid_ssn", drRow("fid_ssn").ToString())
                '    result.Add(itemData)
                'Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    '' Added by Prasanna,Vigneshwari on 03-Apr-2015 - End
    ''Add by Kavikumar  For Enroll Networks '
    '' Modified by Anandhi on 01-Apr-2016 to change query for performance
    <WebMethod(EnableSession:=True)>
    Public Function GetNetworks(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboBoxData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_SortExperssion As String = ""
        Dim query As String
        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If
        query = " SELECT " &
                        " ppn.pln_net_id" &
                        " , p.pty_num network " &
              " FROM " &
                        " plan_provider_networks ppn " &
                        " JOIN parties p ON (p.pty_id = ppn.pty_id) " &
            " WHERE " &
                        " ppn.pln_id = " & context("PlnId") &
                        " AND  p.pty_num LIKE '" & l_SortExperssion & "'" &
              " ORDER BY " &
                        " network "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daNet As New OracleDataAdapter(cmd)
        Dim dtNet As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daNet.Fill(dtNet)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtNet.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("network").ToString()
                itemData.Value = dtRow("pln_net_id").ToString()
                itemData.Attributes("network") = dtRow("network").ToString()
                result.Add(itemData)
            Next
            comboBoxData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboBoxData.Items = result.ToArray()
        Finally
            dtNet.Dispose()
            daNet.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboBoxData
    End Function

    ''Add by Kavikumar  For Enroll Coverage '
    <WebMethod(EnableSession:=True)>
    Public Function GetCoverages(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboBoxData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_SortExperssion As String
        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExperssion = "%"
        End If

        Dim query As String

        query = " SELECT " &
                            " pct.pln_cvg_id  plncvgid " &
                            " ,ct.cvg_typ_id " &
                            " , pct.pln_id " &
                            " ,ct.cvg_typ_code  cvgtypcode " &
              " FROM " &
                        " plan_coverage_types   pct " &
                        " JOIN coverage_types   ct ON (ct.cvg_typ_id = pct.cvg_typ_id) " &
            " WHERE " &
                        " pct.pln_id = " & context("PlnId") &
                        " AND ct.cvg_typ_code LIKE  '" & l_SortExperssion & "'" &
              " ORDER BY " &
                        " cvgtypcode "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCvg As New OracleDataAdapter(cmd)
        Dim dtCvg As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daCvg.Fill(dtCvg)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtCvg.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("plncvgid").ToString()
                itemData.Text = dtRow("cvgtypcode").ToString()
                itemData.Attributes("cvgtypcode") = dtRow("cvgtypcode").ToString()
                result.Add(itemData)
            Next
            comboBoxData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboBoxData.Items = result.ToArray()
        Finally
            dtCvg.Dispose()
            daCvg.Dispose()
            con.Close()
        End Try

        Return comboBoxData
    End Function

    ''Add by Kavikumar  For Enrollment '
    <WebMethod(EnableSession:=True)>
    Public Function validate_part_dates(ByVal l_EffDate As Date, ByVal l_TermDate As String, ByVal l_PlnEffDate As Date, ByVal l_PlnTermDate As Date) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try

            Dim valQuery As String = " DECLARE " &
                                     " BEGIN " &
                                              " /* The term date can be pre-dated in certain occassions when the participant terminates */ " &
                                              " /* after the bill was generated. */ " &
                                              " /* However, only certain roles can do this */ " &
                                              " IF :P_TERMINATION_DATE < :P_PLN_EFFECTIVE_DATE THEN " &
                                                  " IF pln_pkg.user_can_pre_date(user) = ecs_pkg.const_false THEN " &
                                                  " :P_MESSAGE := 'Can not enter date out of range of plan.  Please contact administrator' ; " &
                                                  " RETURN ; " &
                                              " END IF ; " &
                                              " ELSE " &
                                                  " /* Participants dates should not be overlapping the */  " &
                                                  " /* plan dates */ " &
                                                " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE, NVL(:P_TERMINATION_DATE, :P_PLN_TERMINATION_DATE), " &
                                                    " :P_PLN_EFFECTIVE_DATE, :P_PLN_TERMINATION_DATE) = ecs_pkg.const_false THEN " &
                                                    " :P_MESSAGE := 'The participants dates should be effective and termed with in the plan dates' ; " &
                                                    " RETURN ; " &
                                                " END IF ; " &
                                              " END IF ; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                                    " EXCEPTION " &
                                                     " WHEN OTHERS THEN " &
                                                     " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                     " END; "

            con.Open()
            cmd = New OracleCommand(valQuery, con)
            cmd.CommandType = Data.CommandType.Text
            If l_TermDate = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(l_TermDate), "dd-MMM-yy")
            End If

            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_EffDate, "dd-MMM-yy")
            cmd.Parameters.Add("P_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_PlnEffDate, "dd-MMM-yy")
            cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_PlnTermDate, "dd-MMM-yy")
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                l_validateMessage = ErrMsg.Value

            Else
                l_validateMessage = "SUCCESS"
            End If


        Catch ex As Exception

            l_validateMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateMessage

    End Function

    ''Add by Kavikumar  For Enrollment Plan Combobox '
    ' Modified by Kavikumar on 11-Feb-2016 to add salary_required_flag
    ' Remmove join condition on 01-Apr-2016 - Balkis
    ' Modify the query for passing Where Condition on 03-Aug-2016 - Santhi
    <WebMethod(EnableSession:=True)>
    Public Function GetPlanDetails(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim wherecond As String

        If context("matchStr") <> "" Then
            wherecond = "  AND pp.pln_num LIKE '" & context("matchStr").ToString.ToUpper & "%" & "'"
        Else
            wherecond = ""
        End If
        Dim query As String

        query = "SELECT " &
                                    " pp.pln_num  plnNum" &
                                    " , pp.pln_id  plnID" &
                                    " , pp.Description  Descrip" &
                                    " , pp.Effective_date  EffDate" &
                                    " , pp.Termination_date  TermDate" &
                                    " , pp.Non_billable_flag  BillFlag" &
                                    " , pp.pln_fnd_id " &
                                    " , pp.salary_required_flag " &
                                    " , pp.rate_schedule_type " &
                            " FROM " &
                                          " Plans pp " &
                             " WHERE " &
                                         " pp.grp_id = " & context("GrpID") &
                                         wherecond &
                            " ORDER BY " &
                                        "pp.Effective_date DESC" &
                                        ", pp.Termination_date DESC" &
                                        ", pp.pln_num "



        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try

            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            Dim chkBilFlag1 As New CheckBox
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("plnID").ToString()
                itemData.Text = dtRow("plnNum").ToString()
                itemData.Attributes("EffDate") = Format(Convert.ToDateTime(dtRow("EffDate")), "MM-dd-yyyy")
                itemData.Attributes("plnNum") = dtRow("plnNum").ToString()
                itemData.Attributes("TermDate") = Format(Convert.ToDateTime(dtRow("TermDate")), "MM-dd-yyyy")
                itemData.Attributes("Descrip") = dtRow("Descrip").ToString()
                itemData.Attributes("BillFlag") = dtRow("BillFlag").ToString()
                itemData.Attributes("salary_required_flag") = dtRow("salary_required_flag").ToString()
                itemData.Attributes("rate_schedule_type") = dtRow("rate_schedule_type").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    ''Added by Anandhi to show Attachment History on  18-Feb-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentHistory(ByVal l_attid As String) As Generic.List(Of AttachmentHistoryValues)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim daAttHis As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsAttHis As New Data.DataSet
        Dim AttHistoryList As New Generic.List(Of AttachmentHistoryValues)()
        Dim AttHisData As New AttachmentHistoryValues

        Try

            Dim AttachmmtHistoryQry As String

            AttachmmtHistoryQry = " SELECT " &
                                    "  ah.att_his_id                                                                             Att_His_ID" &
                                    " , ah.action                                                                                Action" &
                                    " , ah.stage_status                                                                          Status " &
                                    " , ah.created_by                                                                             " &
                                    " , ah.timestamp                                                                                     " &
                                    " , (SELECT att_rej_code from attachment_rejection_codes where att_rej_id =ah.att_rej_id)    RejectCode" &
                                    " , (SELECT name from groups where grp_id = ah.grp_id)                                       grp_name " &
                                    " , (SELECT grp_num from groups where grp_id =ah.grp_id)                                     grp_num " &
                                    " , ah.att_comment                                                                            " &
                                    " , (SELECT claim_ref from claim_hdrs  where clm_hdr_id=ah.clm_hdr_id)                       claimRef " &
                                    " , ah.att_id   " &
                            " FROM " &
                                    " attachment_histories ah" &
                            " WHERE " &
                                    " ah.att_id =" & l_attid & " " &
                           "ORDER BY" &
                                    "  ah.att_his_id"

            cmd = New OracleCommand(AttachmmtHistoryQry, con)
            con.Open()
            daAttHis = New OracleDataAdapter(cmd)
            daAttHis.Fill(dsAttHis)
            Dim i As Integer = 0

            For Each drAttHistry As DataRow In dsAttHis.Tables(0).Rows
                AttHisData = New AttachmentHistoryValues()
                AttHisData.AttHisID = drAttHistry.Item("Att_His_ID").ToString
                AttHisData.Action = drAttHistry.Item("Action").ToString
                AttHisData.Status = drAttHistry.Item("Status").ToString
                AttHisData.User = drAttHistry.Item("created_by").ToString
                AttHisData.TimeStamp = drAttHistry.Item("timestamp").ToString
                AttHisData.RejectCode = drAttHistry.Item("RejectCode").ToString
                AttHisData.GrpName = drAttHistry.Item("grp_name").ToString
                AttHisData.GrpNum = drAttHistry.Item("grp_num").ToString
                AttHisData.AttComment = drAttHistry.Item("att_comment").ToString
                AttHisData.ClaimRef = drAttHistry.Item("claimRef").ToString
                AttHisData.AttID = drAttHistry.Item("att_id").ToString
                AttHisData.ErrMsg = "SUCCESS"
                AttHistoryList.Add(AttHisData)
            Next

            If AttHistoryList.Count = 0 Then
                AttHisData = New AttachmentHistoryValues()
                AttHisData.ErrMsg = "NO RECORD"
                AttHistoryList.Add(AttHisData)
            End If

        Catch ex As Exception
            AttHisData = New AttachmentHistoryValues()
            AttHisData.ErrMsg = "Problem in Retrieving Attachment History. Please Contact Administrator"
            AttHistoryList.Add(AttHisData)

            If CBool(con.State) Then
                dsAttHis.Dispose()
                daAttHis.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally

            If CBool(con.State) Then
                daAttHis.Dispose()
                dsAttHis.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return AttHistoryList
    End Function

    Public Class AttachmentHistoryValues
        Private _AttHisId, _Action, _Status, _User, _TimeStamp, _RejectCode, _GrpNum, _GrpName, _AttComment, _ClaimRef, _AttId, _ErrMsg As String

        Public Sub New()
        End Sub
        Public Property AttHisID() As String
            Get
                Return Me._AttHisId
            End Get
            Set(ByVal value As String)
                If (Me._AttHisId <> value) Then
                    Me._AttHisId = value
                End If
            End Set
        End Property

        Public Property Action() As String
            Get
                Return Me._Action
            End Get
            Set(ByVal value As String)
                If (Me._Action <> value) Then
                    Me._Action = value
                End If
            End Set
        End Property

        Public Property Status() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If (Me._Status <> value) Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property User() As String
            Get
                Return Me._User
            End Get
            Set(ByVal value As String)
                If (Me._User <> value) Then
                    Me._User = value
                End If
            End Set
        End Property

        Public Property TimeStamp() As String
            Get
                Return Me._TimeStamp
            End Get
            Set(ByVal value As String)
                If (Me._TimeStamp <> value) Then
                    Me._TimeStamp = value
                End If
            End Set
        End Property

        Public Property RejectCode() As String
            Get
                Return Me._RejectCode
            End Get
            Set(ByVal value As String)
                If (Me._RejectCode <> value) Then
                    Me._RejectCode = value
                End If
            End Set
        End Property

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If (Me._GrpNum <> value) Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property GrpName() As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If (Me._GrpName <> value) Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property AttComment() As String
            Get
                Return Me._AttComment
            End Get
            Set(ByVal value As String)
                If (Me._AttComment <> value) Then
                    Me._AttComment = value
                End If
            End Set
        End Property

        Public Property ClaimRef() As String
            Get
                Return Me._ClaimRef
            End Get
            Set(ByVal value As String)
                If (Me._ClaimRef <> value) Then
                    Me._ClaimRef = value
                End If
            End Set
        End Property

        Public Property AttID() As String
            Get
                Return Me._AttId
            End Get
            Set(ByVal value As String)
                If (Me._AttId <> value) Then
                    Me._AttId = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If (Me._ErrMsg <> value) Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class


    'Created by Siddharth 05-07-2015 for execute notes
    <WebMethod(EnableSession:=True)>
    Public Function GetExecuteNotesQuery(ByVal context As String, ByVal grp_id As String, ByVal pln_clm_info_id As String, ByVal pty_id As String, ByVal provider_pty_id As String, ByVal clm_hdr_id As String, ByVal Bnk_acc_id As String, ByVal exe_flg As String, ByVal allowSeq As String) As Generic.List(Of ExecuteNotes)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim daExeNote As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsExeNote As New DataSet
        Dim ExecuteNoteReturn As New Generic.List(Of ExecuteNotes)()
        Dim NoteData As New ExecuteNotes
        Dim l_where, l_order, errMsg, window_title, usr_can_mode As New OracleParameter
        Dim allow_seq As String = allowSeq


        If allow_seq = "" Then

            Try
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                cmd.Connection = con

                cmd.CommandText = String.Format(" SELECT " &
                                                         " cla_conf_context_seq.nextval " &
                                                  " FROM " &
                                                         " dual ")

                con.Open()
                allow_seq = cmd.ExecuteScalar
            Catch ex As Exception
                con.Close()
                cmd.Dispose()
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If context <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("backstage_pkg.mng_notes_set_param", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CONTEXT", OracleType.VarChar).Value = IIf(context = "", DBNull.Value, context)
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(grp_id = "", DBNull.Value, grp_id)
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number).Value = IIf(pln_clm_info_id = "", DBNull.Value, pln_clm_info_id)
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = IIf(pty_id = "", DBNull.Value, pty_id)
                cmd.Parameters.Add("P_PROVIDER_PTY_ID", OracleType.Number).Value = IIf(provider_pty_id = "", DBNull.Value, provider_pty_id)
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(clm_hdr_id = "", DBNull.Value, clm_hdr_id)
                cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = IIf(Bnk_acc_id = "", DBNull.Value, Bnk_acc_id)
                cmd.Parameters.Add("P_EXEC_FLAG", OracleType.VarChar).Value = IIf(exe_flg = "", DBNull.Value, exe_flg)

                l_where = New OracleParameter("P_WHERE_STR", OracleType.Char, 2000)
                l_where.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_where)

                l_order = New OracleParameter("P_ORDER_BY", OracleType.Char, 2000)
                l_order.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_order)

                window_title = New OracleParameter("P_WINDOW_TITLE", OracleType.Char, 2000)
                window_title.Direction = ParameterDirection.Output
                cmd.Parameters.Add(window_title)

                usr_can_mode = New OracleParameter("P_USER_CAN_MODIFY", OracleType.Char, 2)
                usr_can_mode.Direction = ParameterDirection.Output
                cmd.Parameters.Add(usr_can_mode)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                cmd.ExecuteNonQuery()

                l_where.Value = l_where.Value.ToString().Trim()
                l_order.Value = l_order.Value.ToString().Trim()
                window_title.Value = window_title.Value.ToString().Trim()
                usr_can_mode.Value = usr_can_mode.Value.ToString().Trim()
                errMsg.Value = errMsg.Value.ToString().Trim()

            Catch ex As Exception

                NoteData = New ExecuteNotes
                NoteData.ErrMsg = "ERROR"
                ExecuteNoteReturn.Add(NoteData)
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If



        Try
            Dim ExecuteNoteQuery As String
            ExecuteNoteQuery = " SELECT " &
                                        "  not_id " &
                                        " , context " &
                                        " , context_description " &
                                        " , not_type_code " &
                                        " , not_action_type " &
                                        " , created_by " &
                                        " , TO_CHAR(v.effective_date, 'MM-DD-RRRR')     effective_date" &
                                        " , TO_CHAR(v.review_date, 'MM-DD-RRRR')  review_date" &
                                        " , TO_CHAR(v.termination_date, 'MM-DD-RRRR')  termination_date" &
                                        " , comments " &
                                 " FROM " &
                                        " vw_backstage_notes   v " &
                                " WHERE " &
                                             l_where.Value + " AND NOT EXISTS (SELECT 1  FROM notes_confirmations WHERE  CONF_CONTEXT_SEQ_ID = " + allow_seq + " AND not_id = v.not_id) " &
                                " ORDER BY " &
                                            l_order.Value

            cmd = New OracleCommand(ExecuteNoteQuery, con)
            con.Open()
            daExeNote = New OracleDataAdapter(cmd)
            daExeNote.Fill(dsExeNote)

            Dim i As Integer = 0

            For Each drExecuteNote As DataRow In dsExeNote.Tables(0).Rows
                NoteData = New ExecuteNotes()
                NoteData.not_id = drExecuteNote.Item("not_id").ToString
                NoteData.context = drExecuteNote.Item("context").ToString
                NoteData.context_description = drExecuteNote.Item("context_description").ToString
                NoteData.not_type_code = drExecuteNote.Item("not_type_code").ToString
                NoteData.not_action_type = drExecuteNote.Item("not_action_type").ToString
                NoteData.created_by = drExecuteNote.Item("created_by").ToString
                NoteData.effective_date = drExecuteNote.Item("effective_date").ToString
                NoteData.review_date = drExecuteNote.Item("review_date").ToString
                NoteData.termination_date = drExecuteNote.Item("termination_date").ToString
                NoteData.comments = drExecuteNote.Item("comments").ToString
                NoteData.Allow_seq = allow_seq
                NoteData.ErrMsg = "SUCCESS"
                ExecuteNoteReturn.Add(NoteData)
            Next

            If ExecuteNoteReturn.Count = 0 Then
                NoteData = New ExecuteNotes
                NoteData.ErrMsg = "NO RECORD"
                ExecuteNoteReturn.Add(NoteData)
            End If
        Catch ex As Exception
            NoteData = New ExecuteNotes()
            NoteData.ErrMsg = "Problem in Execute Notes. Please Contact Administrator"
            ExecuteNoteReturn.Add(NoteData)

            If CBool(con.State) Then
                dsExeNote.Dispose()
                daExeNote.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                daExeNote.Dispose()
                dsExeNote.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return ExecuteNoteReturn
    End Function


    'Created by Siddharth 05-07-2015 for execute notes
    Public Class ExecuteNotes
        Private _not_id, _context, _context_description, _not_type_code, _not_action_type, _created_by, _effective_date, _review_date, _termination_date, _comments, _Error_msg, _allow_seq As String
        Public Sub New()
        End Sub

        Public Property not_id As String
            Get
                Return Me._not_id
            End Get
            Set(ByVal value As String)
                If (Me._not_id <> value) Then
                    Me._not_id = value
                End If
            End Set
        End Property

        Public Property context As String
            Get
                Return Me._context
            End Get
            Set(ByVal value As String)
                If (Me._context <> value) Then
                    Me._context = value
                End If
            End Set
        End Property

        Public Property context_description As String
            Get
                Return Me._context_description
            End Get
            Set(ByVal value As String)
                If (Me._context_description <> value) Then
                    Me._context_description = value
                End If
            End Set
        End Property

        Public Property not_type_code As String
            Get
                Return Me._not_type_code
            End Get
            Set(ByVal value As String)
                If (Me._not_type_code <> value) Then
                    Me._not_type_code = value
                End If
            End Set
        End Property

        Public Property not_action_type As String
            Get
                Return Me._not_action_type
            End Get
            Set(ByVal value As String)
                If (Me._not_action_type <> value) Then
                    Me._not_action_type = value
                End If
            End Set
        End Property

        Public Property created_by As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If (Me._created_by <> value) Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If (Me._effective_date <> value) Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property review_date As String
            Get
                Return Me._review_date
            End Get
            Set(ByVal value As String)
                If (Me._review_date <> value) Then
                    Me._review_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If (Me._termination_date <> value) Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property comments As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If (Me._comments <> value) Then
                    Me._comments = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._Error_msg
            End Get
            Set(ByVal value As String)
                If (Me._Error_msg <> value) Then
                    Me._Error_msg = value
                End If
            End Set
        End Property

        Public Property Allow_seq As String
            Get
                Return Me._allow_seq
            End Get
            Set(ByVal value As String)
                If (Me._allow_seq <> value) Then
                    Me._allow_seq = value
                End If
            End Set
        End Property
    End Class

    'Created by Siddharth 05-11-2015 for insert a not_id 
    <WebMethod(EnableSession:=True)>
    Public Function CreateConfirmations(ByVal Not_id As String, ByVal Context_seq As String) As String
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim ReturnNoteConf As String = ""

        Try
            con.Open()
            cmd = New OracleCommand("not_pkg.create_confirmations", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_NOT_ID", OracleType.Number).Value = Not_id
            cmd.Parameters.Add("P_CONF_CONTEXT_SEQ_ID", OracleType.Number).Value = Context_seq
            cmd.ExecuteNonQuery()
            ReturnNoteConf = "SUCCESS"

        Catch ex As Exception
            ReturnNoteConf = "ERROR"
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return ReturnNoteConf

    End Function
    'Created by Saravanan Thangaraj  05-20-2015 for RepLocIDForACAInfo
    <WebMethod(EnableSession:=True)>
    Public Function GetRepLocIDForACAInfo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"



        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                            " rl.rep_loc_id" &
                            " , rl.rep_loc_code" &
                            " , rl.description" &
                            " , g.grp_num" &
                            ", g.grp_id" &
                            " , g.name" &
                        " FROM " &
                            " reporting_locations rl " &
                            " JOIN groups g ON (g.grp_id = rl.grp_id)" &
                        " WHERE " &
                            " rl.grp_id =" & context("GrpID") &
                                                   " ORDER BY " &
                            " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()

                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("rep_loc_id") = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()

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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Created By kavikumar For Enrollment Employment/plans Tab Validations - Begin
    <WebMethod(EnableSession:=True)>
    Public Function validate_emp_pln_prt_cobra(ByVal l_termDate As String, ByVal grpID As Integer, ByVal pln_prt_id As Integer, ByVal termEvt As String) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateErrorMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            Dim TermQuery As String = " DECLARE " &
                                                     " l_term_date_new date ; " &
                                                     " l_term_date_old date ; " &
                                     " BEGIN " &
                                                    " IF cobra_pkg.grp_has_tpa_cobra(:P_GRP_ID) = ecs_pkg.const_true THEN " &
                                                                 " l_term_date_new := :P_TERMINATION_DATE ; " &
                                                    " SELECT " &
                                                                 " TERMINATION_DATE " &
                                                    " INTO " &
                                                                 " l_term_date_old " &
                                                    " FROM " &
                                                                 " PLAN_PARTICIPANTS " &
                                                    " WHERE " &
                                                                 " PLN_PRT_ID = :P_PLN_PRT_ID ; " &
                                                " IF l_term_date_new IS NOT NULL " &
                                                                 " AND l_term_date_new <> NVL(l_term_date_old, ecs_pkg.infinite_date) THEN " &
                                                                 " /* The Term Event must be present */ " &
                                                      " IF :P_ENR_TRM_EVT_ID IS NULL THEN " &
                                                                 " :P_MESSAGE := 'When changing termination date, you must choose an event.  Please ensure that you choose the right event.'; " &
                                                                 " RETURN ; " &
                                                      " END IF ; " &
                                                " END IF ; " &
                                                " ELSE " &
                                                                 " /* Event should not be entered for */" &
                                                     " IF :P_ENR_TRM_EVT_ID IS NOT NULL THEN " &
                                                                 " :P_MESSAGE := 'The event needs to be entered only for TPA COBRA elected Groups' ; " &
                                                                 " RETURN ; " &
                                                    " END IF ; " &
                                                " END IF ; " &
                                                                " /* Give a message */ " &
                                                    " IF l_term_date_new IS NOT NULL AND l_term_date_new <> NVL(l_term_date_old, ecs_pkg.infinite_date) THEN " &
                                                                " :P_MESSAGE := 'When you save this record, the system will terminate this plan for the dependants, if any' ; " &
                                                                " RETURN ; " &
                                                     " END IF ; " &
                                                      " :P_MESSAGE :='SUCCESS'; " &
                                                      " EXCEPTION " &
                                                      " WHEN OTHERS THEN " &
                                                             " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                                             "  ROLLBACK ; " &
                                    " END; "
            con.Open()
            cmd = New OracleCommand(TermQuery, con)
            cmd.CommandType = Data.CommandType.Text
            If l_termDate = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(l_termDate), "dd-MMM-yy")
            End If
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = grpID
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = pln_prt_id
            If termEvt = "" Then
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Int32).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Int32).Value = termEvt
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                l_validateErrorMessage = "SUCCESS"
            Else
                l_validateErrorMessage = ErrMsg.Value
            End If

        Catch ex As Exception
            l_validateErrorMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateErrorMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function contribution_validate_date(ByVal l_plnEffDate As Date, ByVal l_plnTermDate As Date, ByVal PlnPrtEffDate As Date, ByVal PlnPrtTermDate As String, ByVal ConEffDate As Date, ByVal ConTermDate As String) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateErrorMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            Dim FlxDatequery As String = " DECLARE " &
                                                      " l_pln_eff_date  DATE ; " &
                                                      " l_pln_term_date DATE ; " &
                                                      " l_term_date     DATE ; " &
                                         " BEGIN " &
                                                     " l_pln_eff_date  := :P_PLN_EFF_DATE ; " &
                                                     " l_pln_term_date := :P_PLN_TERM_DATE ; " &
                                                     " /* get the default termination date for reporting locations */ " &
                                                 " IF  :P_CON_TERM_DATE IS NOT NULL THEN " &
                                                      " l_term_date := :P_PLN_PRT_TERM_DATE ; " &
                                                 " ELSE " &
                                                     " l_term_date := l_pln_term_date ; " &
                                                 " END IF ; " &
                                                 " /* Participants dates should not be overlapping the */ " &
                                                 " /* plan dates  */ " &
                                                 " IF ecs_pkg.dates_within_range(:P_CON_EFF_DATE,  " &
                                                    " NVL(:P_CON_TERM_DATE, l_term_date), " &
                                                    " :P_PLN_PRT_EFF_DATE,  " &
                                                    " NVL(:P_PLN_TERM_DATE, l_pln_term_date)) = ecs_pkg.const_false THEN " &
                                                    " :P_MESSAGE := 'The Contribution dates should be effective and termed with in the Participant dates' ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                                 " END IF ; " &
                                                " :P_MESSAGE :='SUCCESS'; " &
                                                 " EXCEPTION " &
                                                     " WHEN OTHERS THEN " &
                                                             " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                                             " ROLLBACK ; " &
                                        " END ;  "
            con.Open()
            cmd = New OracleCommand(FlxDatequery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_EFF_DATE", OracleType.DateTime).Value = Format(l_plnEffDate, "dd-MMM-yy")

            cmd.Parameters.Add("P_PLN_TERM_DATE", OracleType.DateTime).Value = Format(l_plnTermDate, "dd-MMM-yy")

            cmd.Parameters.Add("P_CON_EFF_DATE", OracleType.DateTime).Value = Format(ConEffDate, "dd-MMM-yy")

            If PlnPrtTermDate = "" Then
                cmd.Parameters.Add("P_PLN_PRT_TERM_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PLN_PRT_TERM_DATE", OracleType.DateTime).Value = Convert.ToDateTime(PlnPrtTermDate)
            End If


            cmd.Parameters.Add("P_PLN_PRT_EFF_DATE", OracleType.DateTime).Value = Format(PlnPrtEffDate, "dd-MMM-yy")


            If ConTermDate = "" Then
                cmd.Parameters.Add("P_CON_TERM_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CON_TERM_DATE", OracleType.DateTime).Value = Convert.ToDateTime(ConTermDate)

            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                l_validateErrorMessage = ErrMsg.Value
            Else
                l_validateErrorMessage = "SUCCESS"

            End If


        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateErrorMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetComboBankAccounts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim cmd As New OracleCommand
        Dim daBnkAcc As New OracleDataAdapter
        Dim dtBnkAcc As New DataTable
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        End If
        If context("recon_flag").ToString = "Y" Then
            whereCond = " AND ba.reconciliation_flag='Y' "
        End If
        If context("acc_type").ToString = "CREDIT_CARD" Then
            whereCond = whereCond + " AND ba.account_type='CREDITCARD' "
        End If
        EnterKeyCond = String.Format(" ( ba.bnk_acc_code like '{0}' OR ba.bnk_acc_num LIKE '{0}' OR ba.description LIKE '{0}' ) ", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                        " ba.bnk_acc_id " &
                        " ,ba.bnk_acc_code " &
                        " ,ba.description " &
                        " ,ba.bnk_acc_num " &
                    " FROM " &
                        " bank_accounts ba " &
                    " WHERE " & EnterKeyCond & whereCond &
                    " ORDER BY " &
                        " ba.bnk_acc_code "
            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                daBnkAcc.SelectCommand = cmd
                daBnkAcc.Fill(dtBnkAcc)
                For Each dtRow As DataRow In dtBnkAcc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("bnk_acc_code").ToString()
                    itemData.Value = dtRow("bnk_acc_id").ToString()
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    itemData.Attributes("AccNum") = dtRow("bnk_acc_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBnkAcc.Dispose()
                daBnkAcc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function validate_contribution_amount(ByVal Pln_prt_id As Int32, ByVal amount As Int32, ByVal flx_ben_id As Int32) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            Dim Clean As String = " DECLARE " &
                                  " BEGIN " &
                                            " flex_pkg.validate_allowed_amt(:P_PLN_PRT_ID, " &
                                                                            " :P_AMOUNT, " &
                                                                            " :P_FLX_BEN_ID) ; " &
                                                                            " :P_MESSAGE :='SUCCESS'; " &
                                                                             " EXCEPTION " &
                                                                             " WHEN OTHERS THEN " &
                                                                             " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " &
                                                                             " ROLLBACK ; " &
                                 " END ; "

            con.Open()
            cmd = New OracleCommand(Clean, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = Pln_prt_id

            cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Int32).Value = flx_ben_id

            cmd.Parameters.Add("P_AMOUNT", OracleType.Number).Value = amount
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                l_validateMessage = ErrMsg.Value
            Else
                l_validateMessage = "SUCCESS"
            End If

        Catch ex As Exception
            l_validateMessage = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_validateMessage
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function validate_rep_loc_dates(ByVal l_TermDate As Date, ByVal l_EffDate As Date, ByVal l_PlnPrtEffDate As Date, ByVal l_PlnPrtTermDate As String, ByVal PlnId As Int32) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try

            Dim LocQuery As String = " DECLARE " &
                                                     " l_pln_eff_date  date ; " &
                                                     " l_pln_term_date date ; " &
                                                     " l_term_date     date ; " &
                                     " BEGIN " &
                                                     " SELECT " &
                                                                " effective_date, termination_date " &
                                                     " INTO " &
                                                                " l_pln_eff_date, l_pln_term_date " &
                                                     " FROM " &
                                                                     " plans " &
                                                     " WHERE " &
                                                                " pln_id = :P_PLN_ID ; " &
                                                        " /* get the default termination date for reporting locations */ " &
                                                     " IF  :P_TERMINATION_DATE IS NOT NULL THEN " &
                                                              " l_term_date := :P_PLN_TERMINATION_DATE ; " &
                                                     " ELSE " &
                                                             " l_term_date := l_pln_term_date ; " &
                                                     " END IF ; " &
                                                        " /* The term date can be pre-dated in certain occassions when the participant terminates */ " &
                                                        " /* after the bill was generated. */ " &
                                                        " /* However, only certain roles can do this */ " &
                                                  " IF :P_TERMINATION_DATE < :P_EFFECTIVE_DATE THEN " &
                                                         " IF pln_pkg.user_can_pre_date(user) = ecs_pkg.const_false THEN " &
                                                              " :P_MESSAGE :=  'Can not enter date out of range of plan.  Please contact administrator' ; " &
                                                                " RETURN ; " &
                                                 " END IF ; " &
                                                 " ELSE " &
                                                            " /* Participants dates should not be overlapping the  */ " &
                                                            " /* plan dates */ " &
                                                      " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE, " &
                                                                " NVL(:P_TERMINATION_DATE, l_term_date), :P_PLN_EFFECTIVE_DATE, " &
                                                                " NVL(:P_PLN_TERMINATION_DATE, l_pln_term_date)) = ecs_pkg.const_false THEN " &
                                                                " :P_MESSAGE := 'The Reporting location dates should be effective and termed with in the Participant dates' ; " &
                                                                " RETURN ; " &
                                                    " END IF ; " &
                                                " END IF ; " &
                                                   " :P_MESSAGE :='SUCCESS'; " &
                                                 " EXCEPTION " &
                                                     " WHEN OTHERS THEN " &
                                                             " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                     " END ; "
            con.Open()
            cmd = New OracleCommand(LocQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_TermDate, "dd-MMM-yy")

            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_EffDate, "dd-MMM-yy")
            cmd.Parameters.Add("P_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_PlnPrtEffDate, "dd-MMM-yy")
            If l_PlnPrtTermDate <> "" Then
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = Convert.ToDateTime(l_PlnPrtTermDate)
            Else
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = PlnId
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                l_validateMessage = ErrMsg.Value
            Else
                l_validateMessage = "SUCCESS"

            End If


        Catch ex As Exception

            l_validateMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function validate_emp_net_dates(ByVal l_TermDate As Date, ByVal l_EffDate As Date, ByVal l_PlnPrtEffDate As Date, ByVal l_PlnPrtTermDate As String, ByVal PlnId As Int32) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try

            Dim LocQuery As String = " DECLARE " &
                                                     " l_pln_eff_date  date ; " &
                                                     " l_pln_term_date date ; " &
                                                     " l_term_date     date ; " &
                                     " BEGIN " &
                                                     " SELECT " &
                                                                    "  effective_date, termination_date " &
                                                     " INTO " &
                                                                    "  l_pln_eff_date, l_pln_term_date " &
                                                     " FROM " &
                                                                    " plans " &
                                                     " WHERE " &
                                                                    " pln_id = :P_PLN_ID ; " &
                                                              " /* get the default termination date for reporting locations */ " &
                                                     " IF :P_TERMINATION_DATE IS NOT NULL THEN " &
                                                                 " l_term_date := :P_PLN_TERMINATION_DATE ; " &
                                                     " ELSE " &
                                                                " l_term_date := l_pln_term_date ; " &
                                                     " END IF ; " &
                                                        " /* The term date can be pre-dated in certain occassions when the participant terminates */ " &
                                                        " /* after the bill was generated. */ " &
                                                        " /* However, only certain roles can do this */ " &
                                                    " IF :P_TERMINATION_DATE < :P_EFFECTIVE_DATE THEN " &
                                                        " IF pln_pkg.user_can_pre_date(user) = ecs_pkg.const_false THEN " &
                                                               " :P_MESSAGE :=  'Can not enter date out of range of plan.  Please contact administrator' ; " &
                                                               " RETURN ; " &
                                                        " END IF ; " &
                                                   " ELSE " &
                                                               " /* Participants dates should not be overlapping the  */ " &
                                                               " /* plan dates */ " &
                                                        " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE, " &
                                                               " NVL(:P_TERMINATION_DATE, l_term_date), :P_PLN_EFFECTIVE_DATE, " &
                                                               " NVL(:P_PLN_TERMINATION_DATE, l_pln_term_date)) = ecs_pkg.const_false THEN " &
                                                               " :P_MESSAGE := 'The Network selection dates should be effective and termed with in the Participant dates' ; " &
                                                               " RETURN ; " &
                                                      " END IF ; " &
                                                  " END IF ; " &
                                                            " :P_MESSAGE :='SUCCESS'; " &
                                                     " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                    " END ; "
            con.Open()
            cmd = New OracleCommand(LocQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_TermDate, "dd-MMM-yy")

            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_EffDate, "dd-MMM-yy")
            cmd.Parameters.Add("P_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_PlnPrtEffDate, "dd-MMM-yy")
            If l_PlnPrtTermDate <> "" Then
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = Convert.ToDateTime(l_PlnPrtTermDate)
            Else
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If



            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = PlnId
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then

                l_validateMessage = ErrMsg.Value
            Else
                l_validateMessage = "SUCCESS"
            End If


        Catch ex As Exception

            l_validateMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function validate_emp_cvg_dates(ByVal l_TermDate As Date, ByVal l_EffDate As Date, ByVal l_PlnPrtEffDate As Date, ByVal l_PlnPrtTermDate As String, ByVal PlnId As Int32) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try

            Dim LocQuery As String = " DECLARE " &
                                                    "  l_pln_eff_date  date ; " &
                                                    " l_pln_term_date date ; " &
                                                    " l_term_date     date ; " &
                                     " BEGIN " &
                                                    " SELECT " &
                                                                 "  effective_date, termination_date " &
                                                    " INTO " &
                                                                 " l_pln_eff_date, l_pln_term_date " &
                                                    " FROM " &
                                                                 " plans " &
                                                    " WHERE " &
                                                                 " pln_id = :P_PLN_ID ; " &
                                                                 " /* get the default termination date for reporting locations */ " &
                                                    " IF  :P_TERMINATION_DATE IS NOT NULL THEN " &
                                                                 " l_term_date := :P_PLN_TERMINATION_DATE ; " &
                                                    " ELSE " &
                                                                 " l_term_date := l_pln_term_date ; " &
                                                    " END IF ; " &
                                                                 " /* The term date can be pre-dated in certain occassions when the participant terminates */ " &
                                                                 " /* after the bill was generated. */ " &
                                                                 " /* However, only certain roles can do this */ " &
                                                    " IF :P_TERMINATION_DATE < :P_EFFECTIVE_DATE THEN " &
                                                         " IF pln_pkg.user_can_pre_date(user) = ecs_pkg.const_false THEN " &
                                                                " :P_MESSAGE :=  'Can not enter date out of range of plan.  Please contact administrator' ; " &
                                                                " RETURN ; " &
                                                         " END IF ; " &
                                                  " ELSE " &
                                                                " /* Participants dates should not be overlapping the  */ " &
                                                                " /* plan dates */ " &
                                                     " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE, " &
                                                                " NVL(:P_TERMINATION_DATE, l_term_date), :P_PLN_EFFECTIVE_DATE, " &
                                                                " NVL(:P_PLN_TERMINATION_DATE, l_pln_term_date)) = ecs_pkg.const_false THEN " &
                                                                " :P_MESSAGE := 'The Coverage dates should be effective and termed with in the Participant dates' ; " &
                                                                " RETURN ; " &
                                                    " END IF ; " &
                                                 " END IF ; " &
                                                            " :P_MESSAGE :='SUCCESS'; " &
                                                  " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                                    " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                     " END ; "
            con.Open()
            cmd = New OracleCommand(LocQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_TermDate, "dd-MMM-yy")

            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_EffDate, "dd-MMM-yy")
            cmd.Parameters.Add("P_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_PlnPrtEffDate, "dd-MMM-yy")
            If l_PlnPrtTermDate <> "" Then
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = Convert.ToDateTime(l_PlnPrtTermDate)
            Else
                cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If



            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = PlnId
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                l_validateMessage = ErrMsg.Value
            Else
                l_validateMessage = "SUCCESS"

            End If


        Catch ex As Exception

            l_validateMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateMessage

    End Function

    'Modified by Surendar on (03-Jan-17) - Change the To char format in query and error message.

    <WebMethod(EnableSession:=True)>
    Public Function GetHistory(ByVal l_cst_call_id As String) As System.Collections.Generic.IList(Of History)

        Dim conHistory As New OracleConnection
        conHistory.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdHistory As New OracleCommand
        Dim daHistory As New OracleDataAdapter
        Dim dsHistory As New Data.DataSet
        Dim History As New System.Collections.Generic.List(Of History)

        Dim HistoryData As New History
        Try
            Dim HistoryQuery As String

            HistoryQuery = " SELECT " &
                                    "   csch.timestamp                                       time " &
                                    "  , csch.cst_status                                    cst_status " &
                                    "  , ou.username                                        cs_rep " &
                                    "  , rou.username                                     resolver " &
                                    "  , csch.created_by                                created_by " &
                                    " FROM " &
                                       " cust_serv_call_histories                     csch " &
                                       " JOIN organization_users    ou                 ON (ou.org_usr_id = csch.cs_org_usr_id) " &
                                       " LEFT JOIN organization_users     rou          ON (rou.org_usr_id = csch.resolv_org_usr_id) " &
                             " WHERE " &
                                      " csch.cst_call_id = " & l_cst_call_id &
                             " ORDER BY " &
                                      " csch.cst_call_his_id "

            cmdHistory = New OracleCommand(HistoryQuery, conHistory)
            daHistory.SelectCommand = cmdHistory
            daHistory.Fill(dsHistory)

            For Each drExecuteHistory As DataRow In dsHistory.Tables(0).Rows
                HistoryData = New History
                HistoryData.Time = Format(drExecuteHistory("time"), "MM-dd-yyyy hh:mm:ss tt")
                HistoryData.CstStatus = drExecuteHistory("cst_status").ToString
                HistoryData.CSRep = drExecuteHistory("cs_rep").ToString
                HistoryData.Resolver = drExecuteHistory("resolver").ToString
                HistoryData.CreatedBy = drExecuteHistory("created_by").ToString
                HistoryData.ErrMsg = "SUCCESS"
                History.Add(HistoryData)
            Next

            If History.Count = 0 Then
                HistoryData = New History
                HistoryData.ErrMsg = "NO RECORD"
                History.Add(HistoryData)
            End If

        Catch ex As Exception
            HistoryData = New History
            HistoryData.ErrMsg = ex.Message.ToString.Replace("""", "'")
            History.Add(HistoryData)
        Finally
            dsHistory.Clear()
            daHistory.Dispose()
            cmdHistory.Dispose()
            conHistory.Close()
        End Try
        Return History

    End Function

    Public Class History
        Private _Time, _CstStatus, _CSRep, _Resolver, _CreatedBy, _ErrMsg As String

        Public Property Time As String
            Get
                Return Me._Time
            End Get
            Set(ByVal value As String)
                If (Me._Time <> value) Then
                    Me._Time = value
                End If
            End Set
        End Property

        Public Property CstStatus As String
            Get
                Return Me._CstStatus
            End Get
            Set(ByVal value As String)
                If (Me._CstStatus <> value) Then
                    Me._CstStatus = value
                End If
            End Set
        End Property

        Public Property CSRep As String
            Get
                Return Me._CSRep
            End Get
            Set(ByVal value As String)
                If (Me._CSRep <> value) Then
                    Me._CSRep = value
                End If
            End Set
        End Property

        Public Property Resolver As String
            Get
                Return Me._Resolver
            End Get
            Set(ByVal value As String)
                If (Me._Resolver <> value) Then
                    Me._Resolver = value
                End If
            End Set
        End Property

        Public Property CreatedBy As String
            Get
                Return Me._CreatedBy
            End Get
            Set(ByVal value As String)
                If (Me._CreatedBy <> value) Then
                    Me._CreatedBy = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If (Me._ErrMsg <> value) Then
                    Me._ErrMsg = value
                End If

            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetCoveragePlnRateType(ByVal l_plnid As Int32) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            Dim CvgQuery As String = " SELECT " &
                                                 " RATE_SCHEDULE_TYPE " &
                                    " FROM " &
                                                " PLANS " &
                                    " WHERE " &
                                            " PLN_ID  = " & l_plnid & " "

            cmd = New OracleCommand(CvgQuery, con)
            l_validateMessage = cmd.ExecuteScalar.ToString()

        Catch ex As Exception

            l_validateMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try


        Return l_validateMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function validate_dep_pln_prt_cobra(ByVal l_termDate As Date, ByVal grpID As Integer, ByVal pln_prt_id As Integer, ByVal termEvt As String, ByVal RelCode As String, ByVal PtyId As Integer) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_validateErrorMessage As String
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            Dim TermQuery As String = " DECLARE " &
                                                " l_term_date_new date ; " &
                                                " l_term_date_old date ; " &
                                        " BEGIN " &
                                                " IF cobra_pkg.grp_has_tpa_cobra(:P_GRP_ID) = ecs_pkg.const_true THEN " &
                                                " l_term_date_new := :P_TERMINATION_DATE ; " &
                                                    " SELECT " &
                                                             " TERMINATION_DATE " &
                                                       "INTO " &
                                                             " l_term_date_old " &
                                                      " FROM " &
                                                             " PLAN_PARTICIPANTS " &
                                                    "  WHERE " &
                                                             " PLN_PRT_ID = :P_PLN_PRT_ID ; " &
                                               " IF l_term_date_new IS NOT NULL " &
                                                             " AND l_term_date_new <> NVL(l_term_date_old, ecs_pkg.infinite_date) " &
                                                             " AND (:P_REL_CODE = 'SPOUSE' OR cobra_pkg.dep_is_student(:P_PTY_ID)=ecs_pkg.const_true) THEN " &
                                                  " /* The Term Event must be present */ " &
                                               " IF :P_ENR_TRM_EVT_ID IS NULL THEN " &
                                                             " :P_MESSAGE := 'When changing termination date for SPOUSE or STUDENTs, you must choose an event.  Please ensure that you choose the right event.'; " &
                                    " RETURN ; " &
                                               " END IF ; " &
                                               " END IF ; " &
                                                   " ELSE " &
                                                          " /* Event should not be entered for */ " &
                                                          " IF :P_ENR_TRM_EVT_ID IS NOT NULL THEN " &
                                                             " :P_MESSAGE := 'The event needs to be entered only for TPA COBRA elected Groups' ; " &
                                                             " RETURN ; " &
                                                             " END IF ; " &
                                                             " END IF ; " &
                                                             " END; "
            con.Open()
            cmd = New OracleCommand(TermQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_termDate, "dd-MMM-yy")
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = grpID
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = pln_prt_id
            If termEvt = "" Then
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Int32).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Int32).Value = termEvt
            End If
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = PtyId
            cmd.Parameters.Add("P_REL_CODE", OracleType.VarChar).Value = RelCode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "" Then
                l_validateErrorMessage = "SUCCESS"
            Else
                l_validateErrorMessage = ErrMsg.Value
            End If
        Catch ex As Exception
            l_validateErrorMessage = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_validateErrorMessage

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function DepDatesDefault(ByVal PlnId As Integer, ByVal PtyId As Integer) As System.Collections.Generic.IList(Of DepPlanDates)
        Dim daCvgDepent As New OracleDataAdapter
        Dim dsCvgDepents As New DataSet()
        Dim DepPlanDates As New System.Collections.Generic.List(Of DepPlanDates)
        Dim l_DepDates As New DepPlanDates
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drDepDates As OracleDataReader
        Dim DepQuery As String = String.Empty
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            DepQuery = String.Format("SELECT EFFECTIVE_DATE,TERMINATION_DATE FROM PLAN_PARTICIPANTS WHERE PLN_ID = {0}  AND PTY_ID = {1} ", PlnId, PtyId)
            cmd = New OracleCommand(DepQuery, con)
            drDepDates = cmd.ExecuteReader()
            If drDepDates.HasRows Then
                drDepDates.Read()
                l_DepDates.EffDate = Format(Convert.ToDateTime(drDepDates("EFFECTIVE_DATE")), "MM-dd-yyyy")
                If drDepDates("TERMINATION_DATE") IsNot DBNull.Value Then
                    l_DepDates.TermDate = Format(Convert.ToDateTime(drDepDates("TERMINATION_DATE")), "MM-dd-yyyy")
                Else
                    l_DepDates.TermDate = ""
                End If

                l_DepDates.Errors = "SUCCESS"
                DepPlanDates.Add(l_DepDates)

            End If
        Catch ex As Exception


        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return DepPlanDates

    End Function

    Public Class DepPlanDates
        Private _EffDate As String
        Private _TermDate As String
        Private _RowCount As Integer
        Private _Errors As String

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property Errors() As String
            Get
                Return Me._Errors
            End Get
            Set(ByVal value As String)
                If Me._Errors <> value Then
                    Me._Errors = value
                End If

            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property



    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetAgeRatedCoverage(ByVal sortExpression As String, ByVal pty_id As String, ByVal plnEffDate As String) As System.Collections.Generic.IList(Of AgeRated)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAgerated As New OracleDataAdapter
        Dim dsAgerate As New DataSet()
        Dim AgeRatedList As New System.Collections.Generic.List(Of AgeRated)
        Dim l_ageRated As New AgeRated

        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "sort_order,DOB", sortExpression)
        If pty_id <> "" Then
            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                               "SELECT " &
                                                                      " pty.pty_id  PTYID" &
                                                                      " ,pty.name  Name" &
                                                                      " , pty.first_name  FirstName" &
                                                                      " , pty.birth_date  DOB" &
                                                                      " , 'SELF' relationship " &
                                                                      " , 1 sort_order " &
                                                             " FROM " &
                                                                     "   parties pty " &
                                                            " WHERE " &
                                                                          " pty.pty_id = {0} " &
                                                            " UNION ALL " &
                                                                " SELECT " &
                                                                           " pty.pty_id  PTYID" &
                                                                           " ,pty.name  Name" &
                                                                           " , pty.first_name FirstName" &
                                                                           " , pty.birth_date  DOB" &
                                                                           " ,rt.rel_code relationship " &
                                                                           " , 2 sort_order " &
                                                             " FROM " &
                                                                     " party_relationships pr " &
                                                                     " JOIN  parties  pty  ON (pty.pty_id = pr.related_pty_id)" &
                                                                     " JOIN  relationship_types rt ON (rt.rel_typ_id = pr.rel_typ_id) " &
                                                                " WHERE " &
                                                                        " pr.principal_pty_id =  {0} " &
                                                            " ) q  " &
                                  " ) ", pty_id)
                con.Open()
                cmd = New OracleCommand(query, con)
                daAgerated.SelectCommand = cmd
                daAgerated.Fill(dsAgerate)

                For Each drAgeRated As DataRow In dsAgerate.Tables(0).Rows
                    l_ageRated = New AgeRated
                    l_ageRated.PtyID = drAgeRated("PTYID").ToString
                    l_ageRated.LastName = drAgeRated("Name").ToString
                    l_ageRated.DOB = Format(Convert.ToDateTime(drAgeRated("DOB")), "MM-dd-yyyy")
                    l_ageRated.FirstName = drAgeRated("FirstName").ToString
                    l_ageRated.Relationship = drAgeRated("relationship").ToString
                    l_ageRated.EffDate = plnEffDate
                    l_ageRated.Smoker = "N"
                    l_ageRated.RowCount = drAgeRated("rows_count").ToString
                    l_ageRated.ErrMsg = "SUCCESS"
                    AgeRatedList.Add(l_ageRated)
                Next
            Catch ex As Exception
                l_ageRated = New AgeRated
                l_ageRated.ErrMsg = ex.Message
            Finally
                dsAgerate.Clear()
                dsAgerate.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return AgeRatedList
    End Function
    '' Modified by Anandhi om 06-Oct-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetCvgDepents(ByVal sortExpression As String, ByVal PrtCvgId As String) As System.Collections.Generic.IList(Of CvgDepentsValue)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCvgDepent As New OracleDataAdapter
        Dim dsCvgDepents As New DataSet()
        Dim CvgDepentsList As New System.Collections.Generic.List(Of CvgDepentsValue)
        Dim l_CvgDepents As New CvgDepentsValue
        Dim query As String = String.Empty
        Dim drPtyName As OracleDataReader
        Dim PtyQuery As String = String.Empty
        Dim FirstName As String
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "CvgDep", sortExpression)

        If PrtCvgId <> "" Then
            Try
                con.Open()
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                               "SELECT " &
                                                                      " cvg_dependents CvgDep" &
                                                            " FROM " &
                                                                     "   plan_participant_coverages" &
                                                            " WHERE " &
                                                                          " prt_cvg_id = {0} " &
                                                     " ) q  " &
                                  " ) ", PrtCvgId)
                cmd = New OracleCommand(query, con)
                daCvgDepent.SelectCommand = cmd
                daCvgDepent.Fill(dsCvgDepents)

                For Each drCvgDepentd As DataRow In dsCvgDepents.Tables(0).Rows

                    Dim PtyDetails As String = drCvgDepentd(0).ToString.Split("|").Length

                    For i = 0 To PtyDetails - 1
                        l_CvgDepents = New CvgDepentsValue
                        Dim ptyid As String = drCvgDepentd(0).ToString.Split("|")(i).ToString.Split("~")(0)
                        PtyQuery = String.Format("SELECT NAME,FIRST_NAME FROM PARTIES WHERE PTY_ID = {0} ", ptyid)
                        cmd = New OracleCommand(PtyQuery, con)
                        drPtyName = cmd.ExecuteReader()
                        If drPtyName.HasRows Then
                            drPtyName.Read()
                            l_CvgDepents.LastName = drPtyName("NAME").ToString
                            l_CvgDepents.FirstName = drPtyName("FIRST_NAME").ToString
                            drPtyName.Close()
                            drPtyName.Dispose()
                        End If
                        l_CvgDepents.Relationship = drCvgDepentd(0).ToString.Split("|")(i).ToString.Split("~")(1)
                        l_CvgDepents.DOB = Format(Convert.ToDateTime(drCvgDepentd(0).ToString.Split("|")(i).ToString.Split("~")(2)), "MM-dd-yyyy")
                        l_CvgDepents.Smoker = drCvgDepentd(0).ToString.Split("|")(i).ToString.Split("~")(3)
                        l_CvgDepents.EffDate = Format(Convert.ToDateTime(drCvgDepentd(0).ToString.Split("|")(i).ToString.Split("~")(4)), "MM-dd-yyyy")
                        l_CvgDepents.RowCount = PtyDetails
                        l_CvgDepents.ErrMsg = "SUCCESS"
                        CvgDepentsList.Add(l_CvgDepents)
                    Next

                Next
            Catch ex As Exception
                l_CvgDepents = New CvgDepentsValue
                l_CvgDepents.ErrMsg = ex.Message
            Finally
                dsCvgDepents.Clear()
                dsCvgDepents.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return CvgDepentsList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetCobraPayments(ByVal sortExpression As String, ByVal pty_id As String, ByVal GrpID As String) As System.Collections.Generic.IList(Of CobraPayments)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCobraPayments As New OracleDataAdapter
        Dim dsCobraPayment As New DataSet()
        Dim CobraPaymentsList As New System.Collections.Generic.List(Of CobraPayments)
        Dim l_CobraPayment As New CobraPayments
        Dim totlamout As Double
        Dim TotReceved As Double
        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "sql_bill_date DESC", sortExpression)
        If pty_id <> "" Then
            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                            " SELECT " &
                                                                    " sql_bill_date " &
                                                                    " , sum(sql_bill_amount) sql_bill_amt  " &
                                                                   "  , sum(received_amt)    sql_received_amt  " &
                                                    " , ( " &
                                                        "  SELECT " &
                                                                      " COUNT(*) " &
                                                          " FROM " &
                                                                     " cobra_recon_adjustments cra " &
                                                         " WHERE " &
                                                                     " cra.pty_id = " & pty_id & "" &
                                                                " AND cra.bill_period BETWEEN pay_hist.sql_bill_date AND  last_day( pay_hist.sql_bill_date ) " &
                                                                " AND NVL(cra.billed_amount,0) <> 0 " &
                                                                "  ) billed_count " &
                                                    " , (  " &
                                                        " SELECT " &
                                                                  " COUNT(*) " &
                                                       " FROM " &
                                                                     " cobra_recon_adjustments cra " &
                                                        " WHERE " &
                                                                    "  cra.pty_id = " & pty_id & "" &
                                                                    " AND cra.bill_period BETWEEN pay_hist.sql_bill_date AND  last_day( pay_hist.sql_bill_date ) " &
                                                                    " AND NVL(cra.received_amount,0) <> 0 " &
                                                                       " ) received_count " &
                                    "  FROM " &
                                                     " ( SELECT " &
                                                     " bil_period_start_date       sql_bill_date " &
                                                    " ,cobra_pkg.get_pty_cbr_bil_amt(pty_id,bil_period_start_date,bil_period_end_date)  sql_bill_amount " &
                                                    " ,cobra_pkg.get_pty_cbr_rcvd_amt(pty_id,bil_period_start_date,bil_period_end_date)  received_amt " &
                                                    " ,pty_id " &
                                                  " FROM " &
                                                    " cbr_pty_bill_summ_view " &
                                                  " WHERE " &
                                                    " pty_id      = " & pty_id & "" &
                                                    " AND grp_id  = " & GrpID & "" &
                                                " ) pay_hist " &
                            " GROUP BY " &
                                      " sql_bill_date " &
                            " ORDER BY " &
                                        " sql_bill_date desc " &
                                        ") q  " &
                                  " ) ")
                con.Open()
                cmd = New OracleCommand(query, con)
                daCobraPayments.SelectCommand = cmd
                daCobraPayments.Fill(dsCobraPayment)

                For Each drCobraPaymets As DataRow In dsCobraPayment.Tables(0).Rows
                    l_CobraPayment = New CobraPayments
                    l_CobraPayment.BillAmount = drCobraPaymets("sql_bill_amt").ToString
                    l_CobraPayment.BillDate = Format(Convert.ToDateTime(drCobraPaymets("sql_bill_date")), "MM-dd-yyyy")
                    l_CobraPayment.Received = drCobraPaymets("sql_received_amt").ToString
                    Dim BillCount As String
                    Dim RecvedCount As String

                    BillCount = drCobraPaymets("billed_count").ToString
                    RecvedCount = drCobraPaymets("received_count").ToString
                    If BillCount <> 0 Then
                        l_CobraPayment.BillFlag = "Adj"
                    Else
                        l_CobraPayment.BillFlag = ""
                    End If
                    If RecvedCount <> 0 Then
                        l_CobraPayment.ReceivedFlag = "Adj"
                    Else
                        l_CobraPayment.ReceivedFlag = ""
                    End If
                    l_CobraPayment.RowCount = drCobraPaymets("rows_count").ToString
                    Dim BillValue As Double = l_CobraPayment.BillAmount
                    Dim RecevedValue As Double = l_CobraPayment.Received
                    l_CobraPayment.ErrMsg = "SUCCESS"
                    totlamout = totlamout + BillValue
                    TotReceved = TotReceved + RecevedValue

                    l_CobraPayment.TotBillAmount = totlamout
                    l_CobraPayment.TotReceivedAmt = TotReceved
                    CobraPaymentsList.Add(l_CobraPayment)

                Next

            Catch ex As Exception
                l_CobraPayment = New CobraPayments
                l_CobraPayment.ErrMsg = ex.Message

            Finally
                dsCobraPayment.Clear()
                dsCobraPayment.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return CobraPaymentsList
    End Function

    Public Class AgeRated
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _DOB As String
        Private _ptyID As String
        Private _Relation As String
        Private _PlnEffDate As String
        Private _Smoker As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property Relationship() As String
            Get
                Return Me._Relation
            End Get
            Set(ByVal value As String)
                If Me._Relation <> value Then
                    Me._Relation = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._PlnEffDate
            End Get
            Set(ByVal value As String)
                If Me._PlnEffDate <> value Then
                    Me._PlnEffDate = value
                End If
            End Set
        End Property

        Public Property Smoker() As String
            Get
                Return Me._Smoker
            End Get
            Set(ByVal value As String)
                If Me._Smoker <> value Then
                    Me._Smoker = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    Public Class CvgDepentsValue
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _DOB As String
        Private _ptyID As String
        Private _Relation As String
        Private _PlnEffDate As String
        Private _Smoker As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property Relationship() As String
            Get
                Return Me._Relation
            End Get
            Set(ByVal value As String)
                If Me._Relation <> value Then
                    Me._Relation = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._PlnEffDate
            End Get
            Set(ByVal value As String)
                If Me._PlnEffDate <> value Then
                    Me._PlnEffDate = value
                End If
            End Set
        End Property

        Public Property Smoker() As String
            Get
                Return Me._Smoker
            End Get
            Set(ByVal value As String)
                If Me._Smoker <> value Then
                    Me._Smoker = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
    Public Class CobraPayments

        Private _billDate As String
        Private __billAmount As String
        Private _receivedAmount As String
        Private _BillFlag As String
        Private _ReceivedFlag As String
        Private _totalBillAmount As String
        Private _totRecevedAmt As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property BillDate() As String
            Get
                Return Me._billDate
            End Get
            Set(ByVal value As String)
                If Me._billDate <> value Then
                    Me._billDate = value
                End If
            End Set
        End Property

        Public Property BillAmount() As String
            Get
                Return Me.__billAmount
            End Get
            Set(ByVal value As String)
                If Me.__billAmount <> value Then
                    Me.__billAmount = value
                End If
            End Set
        End Property

        Public Property Received() As String
            Get
                Return Me._receivedAmount
            End Get
            Set(ByVal value As String)
                If Me._receivedAmount <> value Then
                    Me._receivedAmount = value
                End If
            End Set
        End Property

        Public Property BillFlag() As String
            Get
                Return Me._BillFlag
            End Get
            Set(ByVal value As String)
                If Me._BillFlag <> value Then
                    Me._BillFlag = value
                End If
            End Set
        End Property

        Public Property ReceivedFlag() As String
            Get
                Return Me._ReceivedFlag
            End Get
            Set(ByVal value As String)
                If Me._ReceivedFlag <> value Then
                    Me._ReceivedFlag = value
                End If
            End Set
        End Property

        Public Property TotBillAmount() As String
            Get
                Return Me._totalBillAmount
            End Get
            Set(ByVal value As String)
                If Me._totalBillAmount <> value Then
                    Me._totalBillAmount = value
                End If
            End Set
        End Property

        Public Property TotReceivedAmt() As String
            Get
                Return Me._totRecevedAmt
            End Get
            Set(ByVal value As String)
                If Me._totRecevedAmt <> value Then
                    Me._totRecevedAmt = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    'Created By kavikumar For Enrollment Employment/plans Tab Validations - END

    'Created by SethuPathi For cas
    'Changes done for Member ID changes on 01-30-2020 by Santhi
    <WebMethod(EnableSession:=True)>
    Public Function GetRXCardTransactions(ByVal l_PtyId As String) As Generic.List(Of RXCard)
        Dim conRXCard As New OracleConnection
        conRXCard.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdRXCard As New OracleCommand
        Dim daRXCard As New OracleDataAdapter
        Dim dsRXCard As New Data.DataSet
        Dim RXCardTransactionList As New Generic.List(Of RXCard)()
        Dim RXCardData As New RXCard
        Try
            Dim RXCardQuery As String

            RXCardQuery = " SELECT " &
                                   "  ct.no_of_cards                            cards " &
                                   "  , DECODE( " &
                                   "            ct.plan_types " &
                                   "           , 'M', 'Medical' " &
                                   "           , 'D', 'Dental'" &
                                   "           , 'B', 'Both')          		    plan_types " &
                                   "  , DECODE( " &
                                   "           ct.txn_source_type" &
                                   "           ,'E', 'Enroll' " &
                                   "           , 'P', 'Portal' " &
                                   "           , 'M', 'Manual' " &
                                   "           , 'R', 'Reprint')              	req_from " &
                                   "           , ct.crd_bat_id                 	batch " &
                                   "    , DECODE(" &
                                   "              cb.status" &
                                   "           ,'N', 'New' " &
                                   "           ,'P', 'Processed')               Status " &
                                   "    , ct.comments        " &
                                   "	, ct.created_by                 		req_by " &
                                   "	, TO_CHAR(ct.creation_date, 'MM-DD-RRRR')                      req_date " &
                                   "	, TO_CHAR(cb.action_time, 'MM-DD-RRRR  HH24:MM:SS PM')                        printed_date " &
                                   "    , DECODE(" &
                                   "            ct.grp_emp_address " &
                                   "           ,'G', 'Group' " &
                                   "           ,'E', 'Employee')                address " &
                                   "    , mailto_first_name  " &
                                   "    , mailto_name        " &
                                   "    , mailto_address1    " &
                                   "    , mailto_address2    " &
                                   "    , mailto_address3    " &
                                   "    , mailto_city        " &
                                   "    , mailto_state       " &
                                   "    , mailto_zip         " &
                                   "    , p.name                                name " &
                                   "    , p.first_name                          first_name " &
                                   "    , NVL2(ct.mailto_first_name, ct.mailto_first_name || ' ', NULL) " &
                                   " || ct.mailto_name || ct.mailto_address1 || NVL2(ct.mailto_address2, ' ' || ct.mailto_address2, NULL) " &
                                   " || NVL2(ct.mailto_address3, ' ' || ct.mailto_address3, NULL) || NVL2(ct.mailto_city, ' ' || ct.mailto_city, NULL)   " &
                                   " || NVL2(ct.mailto_state, ' ' || ct.mailto_state, NULL) || NVL2(ct.mailto_zip, ' ' || ct.mailto_zip, NULL)			mailto_details  " &
                            " FROM " &
                                      "card_txns           ct" &
                                      " JOIN parties         p      ON (p.pty_id = ct.related_pty_id) " &
                                      " LEFT JOIN card_batches    cb     ON (cb.crd_bat_id = ct.crd_bat_id)  " &
                            " WHERE " &
                                      " ct.related_pty_id IN(" & l_PtyId & ") " &
                            " ORDER BY                          " &
                            "            ct.crd_bat_id DESC     " &
                            "           , req_date  DESC        " &
                            "           , p.dep_id              "

            cmdRXCard = New OracleCommand(RXCardQuery, conRXCard)
            conRXCard.Open()
            daRXCard = New OracleDataAdapter(cmdRXCard)
            daRXCard.Fill(dsRXCard)
            Dim i As Integer = 0
            For Each drExecuteRXCard As DataRow In dsRXCard.Tables(0).Rows
                RXCardData = New RXCard()
                RXCardData.Cards = drExecuteRXCard.Item("cards").ToString
                RXCardData.Type = drExecuteRXCard.Item("plan_types").ToString
                RXCardData.ReqFrom = drExecuteRXCard("req_from").ToString
                RXCardData.Batch = drExecuteRXCard("batch").ToString
                RXCardData.Status = drExecuteRXCard("Status").ToString
                RXCardData.Comment = drExecuteRXCard("comments").ToString
                RXCardData.ReqBy = drExecuteRXCard("req_by").ToString
                RXCardData.ReqDate = drExecuteRXCard("req_date").ToString
                RXCardData.PrintedDate = drExecuteRXCard("printed_date").ToString
                RXCardData.Address = drExecuteRXCard("address").ToString
                RXCardData.MailedTo = drExecuteRXCard("mailto_details").ToString
                RXCardData.Name = drExecuteRXCard("name").ToString
                RXCardData.FirstName = drExecuteRXCard("first_name").ToString
                RXCardData.Error_msg = "SUCCESS"
                RXCardTransactionList.Add(RXCardData)
            Next
            If RXCardTransactionList.Count = 0 Then
                RXCardData = New RXCard
                RXCardData.Error_msg = "NO RECORD"
                RXCardTransactionList.Add(RXCardData)

            End If
        Catch ex As Exception
            RXCardData = New RXCard
            RXCardData.Error_msg = "problem in retrieving RXCard. Please Contact Administrator"
            RXCardTransactionList.Add(RXCardData)
            If CBool(conRXCard.State) Then
                dsRXCard.Dispose()
                daRXCard.Dispose()
                cmdRXCard.Dispose()
                conRXCard.Close()
            End If
        Finally
            conRXCard.Close()
            cmdRXCard.Dispose()
        End Try
        Return RXCardTransactionList
    End Function

    'Created by SethuPathi For RXCards
    Public Class RXCard
        Private _Cards, _Type, _ReqFrom, _Batch, _Status, _Comment, _ReqBy, _ReqDate, _PrintedDate, _Address, _mailedTo, _Name, _FirstName, _Error_msg As String
        Public Sub New()

        End Sub
        Public Property Cards As String
            Get
                Return Me._Cards
            End Get
            Set(ByVal value As String)
                If (Me._Cards <> value) Then
                    Me._Cards = value
                End If
            End Set
        End Property

        Public Property Type As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If (Me._Type <> value) Then
                    Me._Type = value
                End If

            End Set
        End Property


        Public Property ReqFrom As String
            Get
                Return Me._ReqFrom
            End Get
            Set(ByVal value As String)
                If (Me._ReqFrom <> value) Then
                    Me._ReqFrom = value
                End If

            End Set
        End Property

        Public Property Batch As String
            Get
                Return Me._Batch
            End Get
            Set(ByVal value As String)
                If (Me._Batch <> value) Then
                    Me._Batch = value
                End If


            End Set
        End Property

        Public Property Status As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If (Me._Status <> value) Then
                    Me._Status = value
                End If

            End Set
        End Property

        Public Property Comment As String
            Get
                Return Me._Comment
            End Get
            Set(ByVal value As String)
                If (Me._Comment <> value) Then
                    Me._Comment = value
                End If

            End Set
        End Property

        Public Property ReqBy As String
            Get
                Return Me._ReqBy
            End Get
            Set(ByVal value As String)
                If (Me._ReqBy <> value) Then
                    Me._ReqBy = value
                End If

            End Set
        End Property

        Public Property ReqDate As String
            Get
                Return Me._ReqDate
            End Get
            Set(ByVal value As String)
                If (Me._ReqDate <> value) Then
                    Me._ReqDate = value
                End If

            End Set
        End Property

        Public Property PrintedDate As String
            Get
                Return Me._PrintedDate
            End Get
            Set(ByVal value As String)
                If (Me._PrintedDate <> value) Then
                    Me._PrintedDate = value
                End If

            End Set
        End Property
        Public Property Address As String
            Get
                Return Me._Address
            End Get
            Set(ByVal value As String)
                If (Me._Address <> value) Then
                    Me._Address = value
                End If

            End Set
        End Property
        Public Property MailedTo As String
            Get
                Return Me._mailedTo
            End Get
            Set(ByVal value As String)
                If (Me._mailedTo <> value) Then
                    Me._mailedTo = value
                End If

            End Set
        End Property

        Public Property Name As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If (Me._Name <> value) Then
                    Me._Name = value
                End If

            End Set
        End Property

        Public Property FirstName As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If (Me._FirstName <> value) Then
                    Me._FirstName = value
                End If

            End Set
        End Property
        Public Property Error_msg As String
            Get
                Return Me._Error_msg
            End Get
            Set(ByVal value As String)
                If (Me._Error_msg <> value) Then
                    Me._Error_msg = value
                End If

            End Set
        End Property
    End Class

    'Created By sethupathi For RXCards
    'Added P_PTY_ID_XML, P_MESSAGE parameter for Member ID changes on 01-24-2020
    <WebMethod(True)>
    Public Function RequestRxCard(ByVal PrincipalPtyId As String, ByVal p_no_of_cards As String, ByVal p_grp_emp_address As String, ByVal p_comments As String, ByVal PtyIdXML As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim ErrMsg As New OracleParameter
        Dim Result As String = "SUCCESS"
        Try
            con.Open()
            cmd = New OracleCommand("card_pkg.card_request_wrapper", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PRINCIPAL_PTY_ID", OracleType.Number, 10).Value = PrincipalPtyId
            cmd.Parameters.Add("P_NO_OF_CARDS", OracleType.VarChar, 10).Value = p_no_of_cards
            cmd.Parameters.Add("P_GRP_EMP_ADDRESS", OracleType.VarChar, 10).Value = p_grp_emp_address
            cmd.Parameters.Add("P_TXN_SOURCE_TYPE", OracleType.VarChar, 10).Value = "M"
            cmd.Parameters.Add("P_AS_OF_DATE", OracleType.DateTime, 10).Value = Date.Today
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 80).Value = p_comments
            cmd.Parameters.Add("P_PTY_ID_XML", OracleType.Clob).Value = PtyIdXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                Result = ErrMsg.Value.ToString
            End If
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            Result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    'Created by Anandhi for searching Employee based on SSN
    '' Modified by Anandhi on 11-Jun-2016 to fix search issue when dob is given 
    <WebMethod(EnableSession:=True)>
    Public Function matching_records(ByVal find_pty_qry_id As String, ByVal SSN As String, ByVal Name As String, ByVal FirstName As String, ByVal Als As String, ByVal BirthDate As String, ByVal ZipCode As String, ByVal EmpOnlyFlag As String, ByVal ProviderOnlyFlag As String, ByVal ShowDetailsFlag As String, ByVal PatientOnlyFlag As String, ByVal Mode As String) As System.Collections.Generic.IList(Of EmployeeDetails)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daSearch As New OracleDataAdapter
        Dim dsSearch As New DataSet()
        Dim FindPtyqryId As String
        Dim PartyInfo As String
        Dim errMsg As New OracleParameter
        Dim EmployeeDetails As New List(Of EmployeeDetails)
        Dim EmpDet As New EmployeeDetails

        If find_pty_qry_id <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("pty_lov_pkg.del_find_party", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_FND_PTY_QRY_ID", OracleType.Number).Value = find_pty_qry_id
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                PartyInfo = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If Mode = "INSERT" Then
            Try
                con.Open()
                Dim FindPtyquery As String

                FindPtyquery = " SELECT " &
                                "cla_fnd_pty_qry_seq.nextval" &
                      " FROM " &
                                " dual "
                cmd = New OracleCommand(FindPtyquery, con)
                FindPtyqryId = cmd.ExecuteScalar.ToString()
            Catch ex As Exception
                FindPtyqryId = ex.Message

            Finally
                cmd.Dispose()
                con.Close()
            End Try

            Try
                con.Open()
                cmd = New OracleCommand("pty_lov_pkg.find_party", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_SSN", OracleType.VarChar, 20).Value = IIf(SSN = "", DBNull.Value, IIf(SSN.Contains("%"), SSN, "%" + SSN + "%"))
                cmd.Parameters.Add("P_NAME", OracleType.VarChar, 40).Value = IIf(Name = "", DBNull.Value, Name.ToUpper + "%")
                cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = IIf(FirstName = "", DBNull.Value, FirstName.ToUpper + "%")
                cmd.Parameters.Add("P_ALIAS", OracleType.VarChar, 20).Value = IIf(Als = "", DBNull.Value, Als.ToUpper & "%")
                '' cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = IIf(BirthDate = "", DBNull.Value, Format(Convert.ToDateTime(BirthDate), "dd-MMM-yyyy"))
                If BirthDate = "" Then
                    cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(BirthDate), "dd-MMM-yyyy")
                End If
                cmd.Parameters.Add("P_ZIP_CODE", OracleType.VarChar).Value = IIf(ZipCode = "", DBNull.Value, ZipCode & "%")
                cmd.Parameters.Add("P_FND_PTY_QRY_ID", OracleType.Number).Value = FindPtyqryId
                cmd.Parameters.Add("P_EMP_ONLY_FLAG", OracleType.VarChar, 1).Value = EmpOnlyFlag
                cmd.Parameters.Add("P_PROVIDER_ONLY_FLAG", OracleType.VarChar, 1).Value = ProviderOnlyFlag
                cmd.Parameters.Add("P_SHOW_DETAILS_FLAG", OracleType.VarChar, 1).Value = ShowDetailsFlag
                cmd.Parameters.Add("P_PATIENT_ONLY_FLAG", OracleType.VarChar, 1).Value = PatientOnlyFlag
                cmd.ExecuteNonQuery()

            Catch ex As Exception
                PartyInfo = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            Try
                con.Open()
                Dim getPtyDetailsQry As String

                getPtyDetailsQry = " SELECT  " &
                                         " fp.pty_id " &
                                         ", '<span style = ""color:' || fp.color_code || '"">' || fp.fnd_desc || '</span>'  fnd_desc " &
                                         " , fp.fnd_pty_id " &
                                         " , pr.principal_pty_id " &
                                  " FROM " &
                                         " find_parties fp " &
                                         " LEFT JOIN party_relationships pr ON (pr.related_pty_id = fp.pty_id) " &
                                 " WHERE " &
                                         " fp.fnd_pty_qry_id = " & FindPtyqryId & "" &
                               " ORDER BY " &
                                         " fp.fnd_pty_id"
                cmd = New OracleCommand(getPtyDetailsQry, con)
                daSearch.SelectCommand = cmd
                daSearch.Fill(dsSearch)

                For Each drSearch As DataRow In dsSearch.Tables(0).Rows
                    EmpDet = New EmployeeDetails
                    EmpDet.pty_id = drSearch("pty_id").ToString
                    EmpDet.PartyInfo = drSearch("fnd_desc").ToString
                    EmpDet.fnd_pty_id = drSearch("fnd_pty_id").ToString
                    EmpDet.principal_pty_id = drSearch("principal_pty_id").ToString
                    EmpDet.ErrMsg = "SUCCESS"
                    EmpDet.find_pty_qry = FindPtyqryId
                    EmployeeDetails.Add(EmpDet)
                Next

                If dsSearch.Tables(0).Rows.Count = 0 Then
                    EmpDet = New EmployeeDetails
                    EmpDet.ErrMsg = "NORECORD"
                    EmployeeDetails.Add(EmpDet)
                End If
            Catch ex As Exception
                EmpDet.ErrMsg = ex.Message.ToString
                EmployeeDetails.Add(EmpDet)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return EmployeeDetails
    End Function

    Public Class EmployeeDetails
        Private _pty_id As String
        Private _PartyInfo As String
        Private _FindPtyQry As String
        Private _fnd_pty_id As String
        Private _principal_pty_id As String
        Private _errMsg As String

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property PartyInfo() As String
            Get
                Return Me._PartyInfo
            End Get
            Set(ByVal value As String)
                If Me._PartyInfo <> value Then
                    Me._PartyInfo = value
                End If
            End Set
        End Property

        Public Property find_pty_qry() As String
            Get
                Return Me._FindPtyQry
            End Get
            Set(ByVal value As String)
                If Me._FindPtyQry <> value Then
                    Me._FindPtyQry = value
                End If
            End Set
        End Property

        Public Property fnd_pty_id() As String
            Get
                Return Me._fnd_pty_id
            End Get
            Set(ByVal value As String)
                If Me._fnd_pty_id <> value Then
                    Me._fnd_pty_id = value
                End If
            End Set
        End Property

        Public Property principal_pty_id() As String
            Get
                Return Me._principal_pty_id
            End Get
            Set(ByVal value As String)
                If Me._principal_pty_id <> value Then
                    Me._principal_pty_id = value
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

    'Created by Anandhi for to reterive selected Party Details
    <WebMethod(EnableSession:=True)>
    Public Function party_details(ByVal pty_id As String) As System.Collections.Generic.IList(Of PartyDetails)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim drPtyDetails As OracleDataReader
        Dim PartyDetails As New List(Of PartyDetails)
        Dim PtyDet As New PartyDetails

        Try
            con.Open()
            Dim getPtyDetailsQry As String

            getPtyDetailsQry = " SELECT  " &
                                     " pty_id " &
                                     " , name " &
                                     " , first_name " &
                                     " , fid_ssn " &
                                     " , member_id " &
                                     " , pty_num " &
                                     " , middle_initial " &
                                     " , birth_date " &
                              " FROM " &
                                     " parties " &
                             " WHERE " &
                                     " pty_id = " & pty_id

            cmd = New OracleCommand(getPtyDetailsQry, con)
            drPtyDetails = cmd.ExecuteReader()
            If drPtyDetails.HasRows Then
                drPtyDetails.Read()
                PtyDet.pty_id = drPtyDetails("pty_id")
                PtyDet.Name = drPtyDetails("name").ToString
                PtyDet.FirstName = drPtyDetails("first_name").ToString
                PtyDet.fid_ssn = drPtyDetails("fid_ssn").ToString
                PtyDet.member_id = drPtyDetails("member_id").ToString
                PtyDet.MiddInitial = drPtyDetails("middle_initial").ToString
                PtyDet.PtyNum = drPtyDetails("pty_num").ToString
                If drPtyDetails("birth_date").ToString <> "" Then
                    PtyDet.DOB = Format(drPtyDetails("birth_date"), "MM-dd-yyyy")
                End If
                '' PtyDet.DOB = IIf(drPtyDetails("birth_date").ToString <> "", drPtyDetails("birth_date"), "")
                PtyDet.ErrMsg = "SUCCESS"
                PartyDetails.Add(PtyDet)
            End If

        Catch ex As Exception

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return PartyDetails
    End Function

    Public Class PartyDetails
        Private _pty_id As String
        Private _name As String
        Private _FirstName As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _DOB As String
        Private _mi As String
        Private _pty_num As String
        Private _errMsg As String

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property PtyNum() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property MiddInitial() As String
            Get
                Return Me._mi
            End Get
            Set(ByVal value As String)
                If Me._mi <> value Then
                    Me._mi = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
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
    'Created by Yogesh for to reterive the portal user location based on groups
    'Updated by Poorna k on 05-Jan-2017 - Added GrpName,locationCode,locationDesc columns in Query
    <WebMethod(EnableSession:=True)>
    Public Function GetPortalUserLocation(ByVal PageIndex As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of PortalUserLocation)
        Dim connPortalUserLoc As New OracleConnection
        connPortalUserLoc.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPortalLoc As New OracleCommand
        Dim daPortalLoc As New OracleDataAdapter
        Dim dsPortalLoc As New DataSet()
        Dim portaluserloc As New System.Collections.Generic.List(Of PortalUserLocation)
        Dim l_portalUserLoc As New PortalUserLocation
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        fromRecNo = (PageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        If filterExpression <> "" Then
            query = " SELECT " &
                        " * " &
                    " FROM " &
                        " (  " &
                            " SELECT  " &
                                " q.*  " &
                                " , ROWNUM rnum " &
                                " , MAX(ROWNUM)  OVER ( PARTITION BY 1 )	rows_count  " &
                            " FROM " &
                                " (  " &
                                    " SELECT  " &
                                        " rl.rep_loc_id		replocid " &
                                         " , LPAD(' ', level - 1, ' ') || rl.rep_loc_code	locCode  " &
                                         " , LPAD(' ', level - 1, ' ') || rl.description	locDesc  " &
                                         " , rl.rep_loc_code		locationCode " &
                                         " , rl.description 		locationDesc " &
                                         " , g.grp_num		        GrpNum  " &
                                         " , g.name	            	GrpName  " &
                                         " , rl.billable_flag    BillableFlag " &
                                    " FROM  " &
                                        " reporting_locations rl " &
                                        " JOIN groups			g ON (g.grp_id = rl.grp_id) " &
                                    " WHERE " &
                                            " 1 = 1 " &
                                              filterExpression.ToUpper() &
                                  " CONNECT BY PRIOR " &
                                        " rl.rep_loc_id = rl.parent_rep_loc_id " &
                                    " START WITH " &
                                        " rl.parent_rep_loc_id IS NULL " &
                                " ) q  " &
                        " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            Try
                cmdPortalLoc = New OracleCommand(query, connPortalUserLoc)
                daPortalLoc.SelectCommand = cmdPortalLoc
                daPortalLoc.Fill(dsPortalLoc)
                For Each drPortalLoc As DataRow In dsPortalLoc.Tables(0).Rows
                    l_portalUserLoc = New PortalUserLocation
                    l_portalUserLoc.replocid = drPortalLoc("replocid").ToString
                    l_portalUserLoc.locCode = drPortalLoc("locCode").ToString.Replace(" ", "&nbsp;&nbsp;&nbsp;")
                    l_portalUserLoc.locDesc = drPortalLoc("locDesc").ToString.Replace(" ", "&nbsp;&nbsp;&nbsp;")
                    l_portalUserLoc.locationCode = drPortalLoc("locationCode").ToString
                    l_portalUserLoc.locationDesc = drPortalLoc("locationDesc").ToString
                    l_portalUserLoc.GrpNum = drPortalLoc("GrpNum").ToString
                    l_portalUserLoc.GrpName = drPortalLoc("GrpName").ToString
                    l_portalUserLoc.BillableFlag = (drPortalLoc("BillableFlag").ToString = "Y")
                    l_portalUserLoc.RowCount = drPortalLoc("rows_count")
                    l_portalUserLoc.ErrMsg = "SUCCESS"
                    portaluserloc.Add(l_portalUserLoc)
                Next

            Catch ex As Exception
                l_portalUserLoc = New PortalUserLocation
                l_portalUserLoc.ErrMsg = "Problem in retrieving portal users Locations. Please contact Administrator"
                portaluserloc.Add(l_portalUserLoc)
            Finally
                dsPortalLoc.Clear()
                daPortalLoc.Dispose()
                cmdPortalLoc.Dispose()
                connPortalUserLoc.Close()
            End Try
        Else
            query = ""
        End If

        Return portaluserloc
    End Function


    Public Class PortalUserLocation
        Private _replocid As String
        Private _locCode As String
        Private _locDesc As String
        Private _locationCode As String
        Private _locationDesc As String
        Private _GrpNum As String
        Private _GrpName As String
        Private _BillableFlag As Boolean
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property replocid() As String
            Get
                Return Me._replocid
            End Get
            Set(ByVal value As String)
                If Me._replocid <> value Then
                    Me._replocid = value
                End If
            End Set
        End Property
        Public Property locCode() As String
            Get
                Return Me._locCode
            End Get
            Set(ByVal value As String)
                If Me._locCode <> value Then
                    Me._locCode = value
                End If
            End Set
        End Property

        Public Property locDesc() As String
            Get
                Return Me._locDesc
            End Get
            Set(ByVal value As String)
                If Me._locDesc <> value Then
                    Me._locDesc = value
                End If
            End Set
        End Property

        Public Property locationCode() As String
            Get
                Return Me._locationCode
            End Get
            Set(ByVal value As String)
                If Me._locationCode <> value Then
                    Me._locationCode = value
                End If
            End Set
        End Property

        Public Property locationDesc() As String
            Get
                Return Me._locationDesc
            End Get
            Set(ByVal value As String)
                If Me._locationDesc <> value Then
                    Me._locationDesc = value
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

        Public Property GrpName() As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property BillableFlag() As Boolean
            Get
                Return Me._BillableFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._BillableFlag <> value Then
                    Me._BillableFlag = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    '---Created By siddharth 07-28-2015  Get Claim_ref-----'
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimRefs(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"


        If context("matchStr").ToString <> "" Then


            query = " SELECT " &
                             " ch.clm_hdr_id   clm_hdr_id " &
                             " , ch.claim_ref  claimref " &
                      " FROM " &
                             " claim_hdrs ch" &
                     " WHERE " &
                             "ch.patient_pty_id =" & context("patient_pty_id") &
                             " AND ch.claim_ref LIKE'" & matchStr & "'"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()


            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("claimref").ToString()
                    itemData.Value = dtRow("clm_hdr_id").ToString()
                    itemData.Attributes("claimref") = dtRow("claimref").ToString()
                    itemData.Attributes("clm_hdr_id") = dtRow("clm_hdr_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '----CreatedBy Sethu 03-08-2015' GetDiagnosis Code-----'
    <WebMethod(EnableSession:=True)>
    Public Function GetDiagnosisCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterkeyCond As String = ""
        matchStr = context("matchStr").ToString.ToUpper & "%"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        EnterkeyCond = String.Format("( dx_code like '{0}' OR description LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                             " dx_id " &
                             " , dx_code " &
                             " , description" &
                      " FROM " &
                             " diagnosis_codes " &
                     " WHERE " &
                                     EnterkeyCond &
                                 " AND icd_type= '" & context("IcdType") & "'"



            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daDiagnosis As New OracleDataAdapter(cmd)
            Dim dtDiagnosis As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daDiagnosis.Fill(dtDiagnosis)
                For Each dtRow As DataRow In dtDiagnosis.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("DX_CODE").ToString()
                    itemData.Value = dtRow("DX_ID").ToString()
                    itemData.Attributes("DESCRIPTION") = dtRow("DESCRIPTION").ToString()
                    itemData.Attributes("DX_CODE") = dtRow("DX_CODE").ToString()
                    itemData.Attributes("DX_ID") = dtRow("DX_ID").ToString()
                    result.Add(itemData)

                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error |" + ex.Message.ToString
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtDiagnosis.Dispose()
                daDiagnosis.Dispose()
                con.Close()

            End Try


        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetAutoCodeScheme(ByVal sortExpression As String, ByVal ben_sch_id As String) As System.Collections.Generic.IList(Of CopyAutoCodeScheme)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAutoCode As New OracleDataAdapter
        Dim dsAutoCode As New DataSet()
        Dim AutoCodeSchemeList As New System.Collections.Generic.List(Of CopyAutoCodeScheme)
        Dim l_AutoCodeScheme As New CopyAutoCodeScheme

        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "ScheduleCode,Description", sortExpression)
        If ben_sch_id <> "" Then
            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                               "SELECT " &
                                                                      " ben_sch_id  BenSchId" &
                                                                      " ,ben_sch_code  ScheduleCode" &
                                                                      " , description  Description" &
                                                                " FROM " &
                                                                     "   benefit_rule_schemes " &
                                                            " WHERE " &
                                                                          " ben_sch_id <> {0} " &
                                                            " ) q  " &
                                  " ) ", ben_sch_id)

                cmd = New OracleCommand(query, con)
                daAutoCode.SelectCommand = cmd
                daAutoCode.Fill(dsAutoCode)

                For Each drAutoCode As DataRow In dsAutoCode.Tables(0).Rows
                    l_AutoCodeScheme = New CopyAutoCodeScheme
                    l_AutoCodeScheme.BenSchId = drAutoCode("BenSchId").ToString
                    l_AutoCodeScheme.Schedule = drAutoCode("ScheduleCode").ToString
                    l_AutoCodeScheme.Description = drAutoCode("Description").ToString
                    l_AutoCodeScheme.RowCount = drAutoCode("rows_count").ToString
                    l_AutoCodeScheme.ErrMsg = "SUCCESS"
                    AutoCodeSchemeList.Add(l_AutoCodeScheme)
                Next
            Catch ex As Exception
                l_AutoCodeScheme = New CopyAutoCodeScheme
                l_AutoCodeScheme.ErrMsg = ex.Message

            Finally
                dsAutoCode.Clear()
                dsAutoCode.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return AutoCodeSchemeList
    End Function

    Public Class CopyAutoCodeScheme
        Private _Schedule As String
        Private _Description As String
        Private _benSchId As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property Schedule() As String
            Get
                Return Me._Schedule
            End Get
            Set(ByVal value As String)
                If Me._Schedule <> value Then
                    Me._Schedule = value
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

        Public Property BenSchId() As String
            Get
                Return Me._benSchId
            End Get
            Set(ByVal value As String)
                If Me._benSchId <> value Then
                    Me._benSchId = value
                End If
            End Set
        End Property


        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    '   Created by siddharth.R on  10-15-2015 for getting AltKeyValues  '
    '' Modified by Anandhi on 31-Mar-2016 ''query modified by Manoharan
    <WebMethod(EnableSession:=True)>
    Public Function GetAltKeysValue(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        query = " SELECT " &
                         " ocv.obj_cls_value " &
                         " , ocv.obj_val_id " &
                         " , ocv.obj_cls_id " &
                  " FROM " &
                         " object_class_values ocv " &
                 " WHERE " &
                         " ocv.obj_cls_id = '" & context("obj_cls_id") & "'" &
              " ORDER BY " &
                         " ocv.obj_cls_value "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("obj_cls_value").ToString()
                itemData.Value = dtRow("obj_val_id").ToString()
                itemData.Attributes("obj_cls_value") = dtRow("obj_cls_value").ToString()
                itemData.Attributes("obj_val_id") = dtRow("obj_val_id").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function


    ' Created by siddharth on - (10-16-2015) for getting Bank Accounts '
    <WebMethod(EnableSession:=True)>
    Public Function GetBankAccounts(ByVal whereCond As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Bank)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daBank As New OracleDataAdapter
        Dim dsBank As New DataSet()
        Dim BankList As New System.Collections.Generic.List(Of Bank)
        Dim Bank As New Bank
        Dim qurey As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim WhereStr As String = ""

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If whereCond <> "" Then
            WhereStr = "WHERE " & whereCond

        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY BnkCode "
        End If


        If l_filterExpression <> "" Then


            Try
                con.Open()


                qurey = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                            " SELECT " &
                                                                                                " ba.bnk_acc_id   BnkAccID " &
                                                                                                " , ba.bnk_acc_code     BnkCode " &
                                                                                                " , ba.description      Description  " &
                                                                                                " , ba.bnk_acc_num      BnkAccNum  " &
                                                                             " FROM " &
                                                                                                " bank_accounts     ba " &
                                                                                                 WhereStr &
                                                                                                    " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                                                            " ) "



                cmd = New OracleCommand(qurey, con)
                daBank.SelectCommand = cmd
                daBank.Fill(dsBank)

                For Each drBank As DataRow In dsBank.Tables(0).Rows
                    Bank = New Bank
                    Bank.BnkAccNum = drBank("BnkAccNum").ToString
                    Bank.Description = drBank("Description").ToString
                    Bank.BnkCode = drBank("BnkCode").ToString
                    Bank.BnkAccID = drBank("BnkAccID").ToString
                    Bank.RowCount = dsBank.Tables(0).Rows.Count
                    Bank.ErrMsg = "SUCCESS"
                    BankList.Add(Bank)
                Next
            Catch ex As Exception
                Bank = New Bank
                Bank.ErrMsg = "Problem in retrieving Bank Accounts. Please contact Administrator"
                BankList.Add(Bank)

            Finally
                dsBank.Clear()
                daBank.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return BankList
    End Function

    ' Created by siddharth on - (10-16-2015) for getting Bank Accounts '
    Public Class Bank
        Private _BnkAccCode As String
        Private _Description As String
        Private _BnkAccNum As String
        Private _RowCount As Integer
        Private _ErrMsg As String
        Private _BnkAccID As String


        Public Property BnkCode() As String
            Get
                Return Me._BnkAccCode
            End Get
            Set(ByVal value As String)
                If Me._BnkAccCode <> value Then
                    Me._BnkAccCode = value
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

        Public Property BnkAccNum() As String
            Get
                Return Me._BnkAccNum
            End Get
            Set(ByVal value As String)
                If Me._BnkAccNum <> value Then
                    Me._BnkAccNum = value
                End If
            End Set
        End Property

        Public Property BnkAccID() As String
            Get
                Return Me._BnkAccID
            End Get
            Set(ByVal value As String)
                If Me._BnkAccID <> value Then
                    Me._BnkAccID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

    End Class

    '' Modified by Shanti on 01-Apr-2016 to change order By
    <WebMethod(EnableSession:=True)>
    Public Function GetRuleNotes(ByVal sortExpression As String, ByVal GrpId As String) As System.Collections.Generic.IList(Of RuleNotes)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRuleNotes As New OracleDataAdapter
        Dim dsRuleNotes As New DataSet()
        Dim RuleNotesList As New System.Collections.Generic.List(Of RuleNotes)
        Dim l_RuleNotes As New RuleNotes

        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "eff_date DESC, term_date DESC", sortExpression)
        If GrpId <> "" Then
            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                               "SELECT " &
                                                                          "  n.not_id " &
                                                                          " , n.grp_id" &
                                                                          " , nt.not_type_id " &
                                                                          " , nt.not_type_code              typ_code" &
                                                                          " , nt.not_action_type            action_type " &
                                                                          " , n.effective_date              eff_date" &
                                                                          " , n.Termination_date            term_date " &
                                                                          " , n.comments                    comments " &
                                                                          " , n.creation_date               creation_date " &
                                                                          " , n.created_by                   created_by" &
                                                             " FROM " &
                                                                          " notes n  " &
                                                                          " JOIN notes_types nt ON (nt.not_type_id=n.not_type_id) " &
                                                             " WHERE " &
                                                                          " n.grp_id = {0} " &
                                                                          " AND n.not_type_id " &
                                                                          " IN ( SELECT  " &
                                                                                            " not_type_id " &
                                                                                " FROM " &
                                                                                            " notes_types " &
                                                                                " WHERE " &
                                                                                            " not_type_code = 'TRAIN ELIG' ) " &
                                                            " ) q  " &
                                  " ) ", GrpId)
                con.Open()
                cmd = New OracleCommand(query, con)
                daRuleNotes.SelectCommand = cmd
                daRuleNotes.Fill(dsRuleNotes)

                For Each drRuleNotes As DataRow In dsRuleNotes.Tables(0).Rows
                    l_RuleNotes = New RuleNotes
                    l_RuleNotes.Not_ID = drRuleNotes("not_id").ToString
                    l_RuleNotes.typ_code = drRuleNotes("typ_code").ToString
                    l_RuleNotes.action_type = drRuleNotes("action_type").ToString
                    l_RuleNotes.eff_date = Format(Convert.ToDateTime(drRuleNotes("eff_date")), "MM-dd-yyyy")
                    If drRuleNotes("term_date") IsNot DBNull.Value Then
                        l_RuleNotes.term_date = Format(Convert.ToDateTime(drRuleNotes("term_date")), "MM-dd-yyyy")
                    Else
                        l_RuleNotes.term_date = ""
                    End If

                    l_RuleNotes.Comments = drRuleNotes("comments").ToString
                    l_RuleNotes.creation_date = Format(Convert.ToDateTime(drRuleNotes("creation_date")), "MM-dd-yyyy")
                    l_RuleNotes.created_by = drRuleNotes("created_by").ToString
                    l_RuleNotes.RowCount = drRuleNotes("rows_count").ToString
                    l_RuleNotes.ErrMsg = "SUCCESS"
                    RuleNotesList.Add(l_RuleNotes)
                Next
            Catch ex As Exception
                l_RuleNotes = New RuleNotes
                l_RuleNotes.ErrMsg = ex.Message
            Finally
                dsRuleNotes.Clear()
                dsRuleNotes.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return RuleNotesList
    End Function

    Public Class RuleNotes
        Private _Grpid As String
        Private _Not_ID As String
        Private _typ_code As String
        Private _action_type As String
        Private _SSN As String
        Private _eff_date As String
        Private _term_date As String
        Private _Comments As String
        Private _creation_date As String
        Private _created_by As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property Grpid() As String
            Get
                Return Me._Grpid
            End Get
            Set(ByVal value As String)
                If Me._Grpid <> value Then
                    Me._Grpid = value
                End If
            End Set
        End Property

        Public Property Not_ID() As String
            Get
                Return Me._Not_ID
            End Get
            Set(ByVal value As String)
                If Me._Not_ID <> value Then
                    Me._Not_ID = value
                End If
            End Set
        End Property

        Public Property typ_code() As String
            Get
                Return Me._typ_code
            End Get
            Set(ByVal value As String)
                If Me._typ_code <> value Then
                    Me._typ_code = value
                End If
            End Set
        End Property

        Public Property action_type() As String
            Get
                Return Me._action_type
            End Get
            Set(ByVal value As String)
                If Me._action_type <> value Then
                    Me._action_type = value
                End If
            End Set
        End Property

        Public Property eff_date() As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property term_date() As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property Comments() As String
            Get
                Return Me._Comments
            End Get
            Set(ByVal value As String)
                If Me._Comments <> value Then
                    Me._Comments = value
                End If
            End Set
        End Property

        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property


        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    '' Added by Kumar on 09-Mar-2016
    '' Wrapper function to create report file using wsTelerikReport.RunTelerikReport function and open the file from blob Directory using wsBackstage.ShowBloDirFile function
    <WebMethod(EnableSession:=True)>
    Public Function RunTelerikReport(ByVal reportName As String, ByVal paramList As String, ByVal destFileName As String, ByVal destFileFormat As String) As String
        Dim objwsTelerikReport As New wsTelerikReport
        Dim returnMsg As String

        '' Creating report file using wsTelerikReport.RunTelerikReport function
        returnMsg = objwsTelerikReport.RunTelerikReport(Session("UserName"), Session("login_db"), Session("login_pwd"), reportName, paramList, destFileName, destFileFormat)

        If returnMsg <> "SUCCESS" Then
            Return returnMsg
        End If

        '' Copying file from Blob directory to Browser
        ShowBlobDirFile(destFileName & "." & destFileFormat)

        Return "SUCCESS"

    End Function


    'Created by Saravanan Thangaraj
    <WebMethod(EnableSession:=True)>
    Public Function RunTelerikReportWithButtonOff(ByVal reportName As String, ByVal paramList As String, ByVal destFileName As String, ByVal destFileFormat As String) As String
        Dim objwsTelerikReport As New wsTelerikReport
        Dim returnMsg As String

        '' Creating report file using wsTelerikReport.RunTelerikReport function
        returnMsg = objwsTelerikReport.RunTelerikReport(Session("UserName"), Session("login_db"), Session("login_pwd"), reportName, paramList, destFileName, destFileFormat)

        If returnMsg <> "SUCCESS" Then
            Return returnMsg
        End If

        Dim FileName As String = destFileName & "." & destFileFormat
        Return "SUCCESS" & "|" & FileName
    End Function

    'Created by siddharth.R (05-10-2016)
    <WebMethod(EnableSession:=True)>
    Public Function GetNotes(ByVal pageIndex As String, ByVal pageSize As String, ByVal context As String, ByVal Grp_id As String, ByVal Pln_clm_info_id As String, ByVal Pty_id As String, ByVal Provider_pty_id As String, ByVal Clm_hdr_id As String, ByVal Bnk_acc_id As String, ByVal Exe_flg As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As Generic.List(Of GetNotesList)
        Dim NoteCon As New OracleConnection
        NoteCon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim NoteCmd As New OracleCommand
        Dim daNotes As New OracleDataAdapter
        Dim dsNotes As New DataSet
        Dim NotesList As New Generic.List(Of GetNotesList)
        Dim NotesData As New GetNotesList
        Dim l_where, l_order, errMsg, window_title, usr_can_mode As New OracleParameter
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim NotesQuery As String
        Dim fromRecNo, toRecNo As Integer

        If Session("username") Is Nothing Then
            Dim l_Notes As New GetNotesList
            l_Notes.ErrMsg = "Session Expired"
            l_Notes.RowCount = 0
            NotesList.Add(l_Notes)
            Return NotesList
        End If


        If context <> "" Then
            Try
                NoteCon.Open()
                NoteCmd = New OracleCommand("backstage_pkg.mng_notes_set_param", NoteCon)
                NoteCmd.CommandType = CommandType.StoredProcedure
                NoteCmd.Parameters.Add("P_CONTEXT", OracleType.VarChar).Value = IIf(context = "", DBNull.Value, context)
                NoteCmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(Grp_id = "", DBNull.Value, Grp_id)
                NoteCmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number).Value = IIf(Pln_clm_info_id = "", DBNull.Value, Pln_clm_info_id)
                NoteCmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = IIf(Pty_id = "", DBNull.Value, Pty_id)
                NoteCmd.Parameters.Add("P_PROVIDER_PTY_ID", OracleType.Number).Value = IIf(Provider_pty_id = "", DBNull.Value, Provider_pty_id)
                NoteCmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(Clm_hdr_id = "", DBNull.Value, Clm_hdr_id)
                NoteCmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = IIf(Bnk_acc_id = "", DBNull.Value, Bnk_acc_id)
                NoteCmd.Parameters.Add("P_EXEC_FLAG", OracleType.VarChar).Value = IIf(Exe_flg = "", DBNull.Value, Exe_flg)

                l_where = New OracleParameter("P_WHERE_STR", OracleType.Char, 2000)
                l_where.Direction = ParameterDirection.Output
                NoteCmd.Parameters.Add(l_where)

                l_order = New OracleParameter("P_ORDER_BY", OracleType.Char, 2000)
                l_order.Direction = ParameterDirection.Output
                NoteCmd.Parameters.Add(l_order)

                window_title = New OracleParameter("P_WINDOW_TITLE", OracleType.Char, 2000)
                window_title.Direction = ParameterDirection.Output
                NoteCmd.Parameters.Add(window_title)

                usr_can_mode = New OracleParameter("P_USER_CAN_MODIFY", OracleType.Char, 2)
                usr_can_mode.Direction = ParameterDirection.Output
                NoteCmd.Parameters.Add(usr_can_mode)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = ParameterDirection.Output
                NoteCmd.Parameters.Add(errMsg)

                NoteCmd.ExecuteNonQuery()

                l_where.Value = l_where.Value.ToString().Trim()
                l_order.Value = l_order.Value.ToString().Trim()
                window_title.Value = window_title.Value.ToString().Trim()
                usr_can_mode.Value = usr_can_mode.Value.ToString().Trim()
                errMsg.Value = errMsg.Value.ToString().Trim()

            Catch ex As Exception
                NotesData = New GetNotesList
                NotesData.ErrMsg = "ERROR"
                NotesList.Add(NotesData)
            Finally
                NoteCmd.Dispose()
                NoteCon.Close()
            End Try
        End If



        If l_where.Value <> "" Then

            fromRecNo = (pageIndex * pageSize) + 1
            toRecNo = fromRecNo + pageSize - 1

            For Each expression As GridFilterExpression In filterExpressionlist
                If expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                    End If
                End If


                filterExpressionVal = GetFilterExpression(expression)
                If filterExpressionVal <> "" Then
                    l_filterExpression = l_filterExpression + " AND q." + filterExpressionVal.ToUpper
                End If
            Next

            If l_filterExpression <> "" Then
                l_filterExpression = " WHERE 1=1 " & l_filterExpression
            Else
                l_filterExpression = ""
            End If




            sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " DECODE(SIGN(NVL(termination_date,SYSDATE) - SYSDATE),0,1,1,1,2), DECODE(not_action_type, 'HOLD', '1', 'WARN', '2', 'PEND', '3', 'PRIORITY', '4', 'NONE', '5', '6'), effective_date desc, termination_date desc ", sortExpressions)

            Try
                NotesQuery = " SELECT * FROM ( " &
                                               " SELECT " &
                                                    " q.* " &
                                                        " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                " FROM ( " &
                                                        " SELECT " &
                                                                    " not_id                                                       not_id " &
                                                                    " , pty_id                                                     pty_id " &
                                                                    " , bnk_acc_id                                                 bnk_acc_id " &
                                                                    " , pln_clm_info_id                                            pln_clm_info_id " &
                                                                    " , grp_id                                                     grp_id " &
                                                                    " , clm_hdr_id                                                 clm_hdr_id " &
                                                                    " , context                                                    context  " &
                                                                    " , not_type_code                                              not_type_code " &
                                                                    " , not_action_type                                            not_action_type " &
                                                                    " , effective_date                                             effective_date " &
                                                                    " , Termination_date                                           termination_date " &
                                                                    " , comments                                                   comments " &
                                                                    " , context_description                                        context_description " &
                                                                    " , description                                                description " &
                                                                    " , TO_CHAR(review_date, 'MM-DD-RRRR')                         review_date " &
                                                                    " , TO_CHAR(creation_date, 'MM-DD-RRRR')                       creation_date " &
                                                                    " , created_by                                                 created_by " &
                                                                    " , NVL2(termination_date, termed_by, '')                      termed_by " &
                                                                    " , DECODE((SELECT COUNT(*) FROM outbound_correspondences oc WHERE oc.not_id = v.not_id), 0, 'DONT_SHOW', 'SHOW')    letter_cnt" &
                                                            " FROM  " &
                                                                    " vw_backstage_notes     v " &
                                                            " WHERE " & l_where.Value &
                                                            " ORDER BY  DECODE(SIGN(NVL(termination_date,SYSDATE) - SYSDATE),0,1,1,1,2) " &
                                                         " , DECODE(not_action_type, 'HOLD', '1', 'WARN', '2', 'PEND', '3', 'PRIORITY', '4', 'NONE', '5', '6'), effective_date desc, termination_date desc) q" & l_filterExpression &
                                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                NoteCmd = New OracleCommand(NotesQuery, NoteCon)
                NoteCon.Open()
                daNotes = New OracleDataAdapter(NoteCmd)
                daNotes.Fill(dsNotes)


                Dim i As Integer = 0

                For Each drNotes As DataRow In dsNotes.Tables(0).Rows
                    NotesData = New GetNotesList
                    NotesData.not_id = drNotes.Item("not_id").ToString
                    NotesData.clm_hdr_id = drNotes.Item("clm_hdr_id").ToString
                    NotesData.context = drNotes.Item("context").ToString
                    NotesData.not_type_code = drNotes.Item("not_type_code").ToString
                    NotesData.not_action_type = drNotes.Item("not_action_type").ToString
                    NotesData.effective_date = Format(Convert.ToDateTime(drNotes.Item("effective_date")), "MM-dd-yyyy")

                    If drNotes.Item("termination_date").ToString <> "" Then
                        NotesData.termination_date = Format(Convert.ToDateTime(drNotes.Item("termination_date")), "MM-dd-yyyy")
                    Else
                        NotesData.termination_date = ""
                    End If


                    NotesData.comments = drNotes.Item("comments").ToString
                    NotesData.context_description = drNotes.Item("context_description").ToString
                    NotesData.description = drNotes.Item("description").ToString
                    NotesData.review_date = drNotes.Item("review_date").ToString
                    NotesData.creation_date = drNotes.Item("creation_date").ToString
                    NotesData.created_by = drNotes.Item("created_by").ToString
                    NotesData.termed_by = drNotes.Item("termed_by").ToString
                    NotesData.RowCount = drNotes.Item("rows_count").ToString
                    NotesData.letter_cnt = drNotes.Item("letter_cnt").ToString
                    NotesData.window_title = window_title.Value.ToString
                    NotesData.user_can_mode = usr_can_mode.Value.ToString
                    NotesData.ErrMsg = "SUCCESS"
                    NotesList.Add(NotesData)
                Next

                If NotesList.Count = 0 Then
                    NotesData = New GetNotesList
                    NotesData.ErrMsg = "NO RECORD"
                    NotesData.window_title = window_title.Value.ToString
                    NotesList.Add(NotesData)
                End If
            Catch ex As Exception
                NotesData = New GetNotesList
                NotesData.ErrMsg = ex.Message.Replace("""", "'")
                NotesList.Add(NotesData)
            Finally
                If CBool(NoteCon.State) Then
                    daNotes.Dispose()
                    dsNotes.Dispose()
                    NoteCmd.Dispose()
                    NoteCon.Close()
                End If
            End Try
        End If


        Return NotesList
    End Function

    'Created by siddharth.R - (05-10-2016)
    Public Class GetNotesList
        Private _not_id, _clm_hdr_id, _context, _not_type_code, _not_action_type, _effective_date, _termination_date, _comments, _context_description, _description, _review_date, _creation_date, _created_by, _termed_by, _ErrMsg, _RowCount, _window_title, _user_can_mode, _letter_cnt As String

        Public Property not_id As String
            Get
                Return Me._not_id
            End Get
            Set(value As String)
                If Me.not_id <> value Then
                    Me._not_id = value
                End If
            End Set
        End Property

        Public Property clm_hdr_id As String
            Get
                Return Me._clm_hdr_id
            End Get
            Set(value As String)
                If Me._clm_hdr_id <> value Then
                    Me._clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property context As String
            Get
                Return Me._context
            End Get
            Set(value As String)
                If Me._context <> value Then
                    Me._context = value
                End If
            End Set
        End Property

        Public Property not_type_code As String
            Get
                Return Me._not_type_code
            End Get
            Set(value As String)
                If Me._not_type_code <> value Then
                    Me._not_type_code = value
                End If
            End Set
        End Property

        Public Property not_action_type As String
            Get
                Return Me._not_action_type
            End Get
            Set(value As String)
                If Me._not_action_type <> value Then
                    Me._not_action_type = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property comments As String
            Get
                Return Me._comments
            End Get
            Set(value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property

        Public Property context_description As String
            Get
                Return Me._context_description
            End Get
            Set(value As String)
                If Me._context_description <> value Then
                    Me._context_description = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property review_date As String
            Get
                Return Me._review_date
            End Get
            Set(value As String)
                If Me._review_date <> value Then
                    Me._review_date = value
                End If
            End Set
        End Property

        Public Property creation_date As String
            Get
                Return Me._creation_date
            End Get
            Set(value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property created_by As String
            Get
                Return Me._created_by
            End Get
            Set(value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property termed_by As String
            Get
                Return Me._termed_by
            End Get
            Set(value As String)
                If Me._termed_by <> value Then
                    Me._termed_by = value
                End If
            End Set
        End Property

        Public Property letter_cnt As String
            Get
                Return Me._letter_cnt
            End Get
            Set(value As String)
                If Me._letter_cnt <> value Then
                    Me._letter_cnt = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return Me._RowCount
            End Get
            Set(value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property window_title As String
            Get
                Return Me._window_title
            End Get
            Set(value As String)
                If Me._window_title <> value Then
                    Me._window_title = value
                End If
            End Set
        End Property

        Public Property user_can_mode As String
            Get
                Return Me._user_can_mode
            End Get
            Set(value As String)
                If Me._user_can_mode <> value Then
                    Me._user_can_mode = value
                End If
            End Set
        End Property
    End Class

    ' Created by siddharth.R - (05-11-2016)
    <WebMethod(EnableSession:=True)>
    Public Function GetNotTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim NotTypeQuery As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( nt.not_type_code like '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then



            NotTypeQuery = " SELECT " &
                                    " nt.not_type_id            not_type_id " &
                                    " , nt.not_type_code        not_type_code " &
                                    " , nt.description          description " &
                                    " , nt.not_action_type      not_action_type " &
                             " FROM " &
                                    " notes_types     nt " &
                            " WHERE " &
                                    EnterKeyCond &
                         " ORDER BY " &
                                    " nt.description "

            Dim NotTypecon As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            Dim NotTypecmd As New OracleCommand(NotTypeQuery, NotTypecon)
            Dim daNotType As New OracleDataAdapter(NotTypecmd)
            Dim dtNotType As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                NotTypecon.Open()
                daNotType.Fill(dtNotType)

                Dim i As Integer = 0

                For Each dtRow As DataRow In dtNotType.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("not_type_code").ToString
                    itemData.Value = dtRow("not_type_id").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    itemData.Attributes("not_action_type") = dtRow("not_action_type").ToString
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray
            Finally
                dtNotType.Dispose()
                daNotType.Dispose()
                NotTypecmd.Dispose()
                NotTypecon.Close()
            End Try
        End If
        Return comboData
    End Function

    'Created by siddharth.R (05-12-2016)
    <WebMethod(EnableSession:=True)>
    Public Function NotesEntry(ByVal p_effective_date As String, ByVal p_review_date As String, ByVal p_comments As String, ByVal p_grp_id As String, ByVal p_not_type_id As String, ByVal p_clm_hdr_id As String, ByVal p_bnk_acc_id As String, ByVal p_pln_clm_info_id As String, ByVal p_pty_id As String, ByVal p_termination_date As String)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim RetunNotes As String = ""

        Try
            con.Open()
            cmd = New OracleCommand("not_pkg.notes_entry", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(p_effective_date = "", DBNull.Value, p_effective_date)
            cmd.Parameters.Add("P_REVIEW_DATE", OracleType.DateTime).Value = IIf(p_review_date = "", DBNull.Value, p_review_date)
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar).Value = IIf(p_comments = "", DBNull.Value, p_comments)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(p_grp_id = "", DBNull.Value, p_grp_id)
            cmd.Parameters.Add("P_NOT_TYPE_ID", OracleType.Number).Value = IIf(p_not_type_id = "", DBNull.Value, p_not_type_id)
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(p_clm_hdr_id = "", DBNull.Value, p_clm_hdr_id)
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = IIf(p_bnk_acc_id = "", DBNull.Value, p_bnk_acc_id)
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number).Value = IIf(p_pln_clm_info_id = "", DBNull.Value, p_pln_clm_info_id)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = IIf(p_pty_id = "", DBNull.Value, p_pty_id)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(p_termination_date = "", DBNull.Value, p_termination_date)
            cmd.ExecuteNonQuery()
            RetunNotes = "SUCCESS"
        Catch ex As Exception
            RetunNotes = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return RetunNotes
    End Function

    'Created by siddharth.R (05-12-2016)
    <WebMethod(EnableSession:=True)>
    Public Function UpdateNotes(ByVal p_not_id As String, ByVal p_termination_date As String)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim RetunUpdateNotes As String = ""

        Try
            con.Open()
            cmd = New OracleCommand("not_pkg.update_notes", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_NOT_ID", OracleType.Number).Value = p_not_id
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(p_termination_date = "", DBNull.Value, p_termination_date)

            cmd.ExecuteNonQuery()
            RetunUpdateNotes = "SUCCESS"
        Catch ex As Exception
            RetunUpdateNotes = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return RetunUpdateNotes
    End Function

    ''Added Vijayalakshmi.R.S for Letterlink button in Notes
    <WebMethod(EnableSession:=True)>
    Public Function GetLetterList(ByVal not_id As String) As Generic.List(Of LetterList)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim daLetter As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim LetterDataList As New Generic.List(Of LetterList)()
        Dim LetterData As New LetterList
        Dim query As String
        Dim dtLetter As New DataTable()
        Try
            query = " SELECT " &
                                             "   vw.out_cor_id                                                      outCorID" &
                                             " , vw.out_mth_code                                                    methodType " &
                                             " , vw.let_code                                                        letterType " &
                                             " , vw.sch_date                                                        schDate " &
                                             " , DECODE((vw.status), 'S', 'SCHEDULED', 'E', 'EXECUTED')             status " &
                                       " FROM " &
                                              " vw_outbound_correspondences   vw " &
                                      " WHERE " &
                                              " vw.not_id =" & not_id


            cmd = New OracleCommand(query, con)
            daLetter.SelectCommand = cmd
            con.Open()
            daLetter.Fill(dtLetter)

            For Each drLetter As DataRow In dtLetter.Rows
                LetterData = New LetterList
                LetterData.outCorID = drLetter("outCorID").ToString
                LetterData.methodType = drLetter("methodType").ToString
                LetterData.letterType = drLetter("letterType").ToString
                If drLetter("schDate").ToString <> "" Then
                    LetterData.schDate = Format(drLetter("schDate"), "MM-dd-yyyy")
                End If
                LetterData.status = drLetter("status").ToString
                LetterData.ErrMsg = "SUCCESS"
                LetterDataList.Add(LetterData)
            Next

        Catch ex As Exception
            LetterData = New LetterList()
            LetterData.ErrMsg = ex.Message.Replace("""", "'")
            LetterDataList.Add(LetterData)

        Finally
            dtLetter.Dispose()
            daLetter.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return LetterDataList
    End Function

    Public Class LetterList
        Private _outCorID As String
        Private _methodType As String
        Private _letterType As String
        Private _schDate As String
        Private _status As String
        Private _errMsg As String

        Public Property outCorID As String
            Get
                Return Me._outCorID
            End Get
            Set(ByVal value As String)
                If (Me._outCorID <> value) Then
                    Me._outCorID = value
                End If
            End Set
        End Property

        Public Property methodType As String
            Get
                Return Me._methodType
            End Get
            Set(ByVal value As String)
                If (Me._methodType <> value) Then
                    Me._methodType = value
                End If
            End Set
        End Property

        Public Property letterType As String
            Get
                Return Me._letterType
            End Get
            Set(ByVal value As String)
                If (Me._letterType <> value) Then
                    Me._letterType = value
                End If
            End Set
        End Property

        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If (Me._status <> value) Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property schDate As String
            Get
                Return Me._schDate
            End Get
            Set(ByVal value As String)
                If (Me._schDate <> value) Then
                    Me._schDate = value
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

    'Created by siddharth.R (05-23-2016)
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachment(ByVal pageIndex As String, ByVal pageSize As String, ByVal context As String, ByVal ShowHierarchy As String, ByVal grp_id As String, ByVal pln_id As String, ByVal pty_id As String, ByVal OutCorID As String, ByVal LetID As String, ByVal clm_hdr_id As String, ByVal RepLocId As String, ByVal TryID As String, ByVal GrpASOId As String, ByVal ComRecHdrId As String, ByVal RefRecId As String, ByVal PortOthrLnkId As String, ByVal EmpPayInfoId As String, ByVal ClntPayInfoId As String, ByVal CommgrpId As String, ByVal GrpComDocId As String, ByVal ReleaseNotId As String, ByVal PMRecId As String, ByVal PmInvRecId As String, ByVal BacMenId As String, ByVal PmARQueueTxnId As String, ByVal WfTaskTxnDtlId As String, ByVal wfRespId As String, ByVal PmAdsPreAuthCallRespId As String, ByVal PmAdhocInvHdrId As String, ByVal PmReprRecpId As String, ByVal PmAdhRecId As String, ByVal achAgrId As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As Generic.List(Of GetAttachments)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim daAttachment As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsAttachment As New DataSet
        Dim GetAttachmentList As New Generic.List(Of GetAttachments)
        Dim GetAttach As New GetAttachments
        Dim l_where, l_OrderBy, AttachErrMsg, GroupName, PlanName, PartyName, ProviderName, BankName, usr_mng_att, EnableEDIButton, WindowTitle As OracleParameter
        Dim L_WhereCondition As String = ""
        'Dim SortExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim Query As String = ""
        Dim fromRecNo, toRecNo As Integer


        If Session("username") Is Nothing Then
            Dim l_attach As New GetAttachments
            l_attach.ErrMsg = "Session Expired"
            l_attach.RowCount = 0
            GetAttachmentList.Add(l_attach)
            Return GetAttachmentList
        End If

        If context <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("backstage_pkg.mng_attach_set_param", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CONTEXT_COL", OracleType.VarChar, 60).Value = context.ToString
                cmd.Parameters.Add("P_SHOW_IN_HIERARCHY", OracleType.VarChar, 1).Value = ShowHierarchy.ToString
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grp_id = "", DBNull.Value, grp_id)
                cmd.Parameters.Add("P_PLN_ID", OracleType.VarChar, 4000).Value = IIf(pln_id = "", DBNull.Value, pln_id)
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(pty_id = "", DBNull.Value, pty_id)
                cmd.Parameters.Add("P_OUT_COR_ID", OracleType.Number, 10).Value = IIf(OutCorID = "", DBNull.Value, OutCorID)
                cmd.Parameters.Add("P_LET_ID", OracleType.Number, 10).Value = IIf(LetID = "", DBNull.Value, LetID)
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = IIf(clm_hdr_id = "", DBNull.Value, clm_hdr_id)
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(RepLocId = "", DBNull.Value, RepLocId)
                cmd.Parameters.Add("P_TRY_ID", OracleType.Number, 10).Value = IIf(TryID = "", DBNull.Value, TryID)
                cmd.Parameters.Add("P_GRP_ASO_TXN_ID", OracleType.Number, 10).Value = IIf(GrpASOId = "", DBNull.Value, GrpASOId)
                cmd.Parameters.Add("P_COMM_REC_HDR_ID", OracleType.Number, 10).Value = IIf(ComRecHdrId = "", DBNull.Value, ComRecHdrId)
                cmd.Parameters.Add("P_REF_REC_ID", OracleType.Number, 10).Value = IIf(RefRecId = "", DBNull.Value, RefRecId)
                cmd.Parameters.Add("P_PORT_OTHER_LINK_ID", OracleType.Number, 10).Value = IIf(PortOthrLnkId = "", DBNull.Value, PortOthrLnkId)
                cmd.Parameters.Add("P_EMP_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(EmpPayInfoId = "", DBNull.Value, EmpPayInfoId)
                cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(ClntPayInfoId = "", DBNull.Value, ClntPayInfoId)
                cmd.Parameters.Add("P_COMM_GRP_ID", OracleType.Number, 10).Value = IIf(CommgrpId = "", DBNull.Value, CommgrpId)
                cmd.Parameters.Add("P_GRP_COMP_DOC_ID", OracleType.Number, 10).Value = IIf(GrpComDocId = "", DBNull.Value, GrpComDocId)
                cmd.Parameters.Add("P_RELEASE_NOTE_ID", OracleType.Number, 10).Value = IIf(ReleaseNotId = "", DBNull.Value, ReleaseNotId)
                cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = IIf(PMRecId = "", DBNull.Value, PMRecId)
                cmd.Parameters.Add("P_PM_INV_REC_ID", OracleType.Number, 10).Value = IIf(PmInvRecId = "", DBNull.Value, PmInvRecId)
                cmd.Parameters.Add("P_BAC_MEN_ID", OracleType.Number, 10).Value = IIf(BacMenId = "", DBNull.Value, BacMenId)
                cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = IIf(PmARQueueTxnId = "", DBNull.Value, PmARQueueTxnId)
                cmd.Parameters.Add("P_WF_TASK_TXN_DTL_ID", OracleType.Number, 10).Value = IIf(WfTaskTxnDtlId = "", DBNull.Value, WfTaskTxnDtlId)
                cmd.Parameters.Add("P_ADS_PRE_AUTH_CALL_RESP_ID", OracleType.Number, 10).Value = IIf(PmAdsPreAuthCallRespId = "", DBNull.Value, PmAdsPreAuthCallRespId)
                cmd.Parameters.Add("P_WF_RESP_ID", OracleType.Number, 10).Value = IIf(wfRespId = "", DBNull.Value, wfRespId)
                cmd.Parameters.Add("P_ADH_INV_HDR_ID", OracleType.Number, 10).Value = IIf(PmAdhocInvHdrId = "", DBNull.Value, PmAdhocInvHdrId)
                cmd.Parameters.Add("P_REPR_RECP_ID", OracleType.Number, 10).Value = IIf(PmReprRecpId = "", DBNull.Value, PmReprRecpId)
                cmd.Parameters.Add("P_ADH_REC_ID", OracleType.Number, 10).Value = IIf(PmAdhRecId = "", DBNull.Value, PmAdhRecId)
                cmd.Parameters.Add("P_ACH_AGR_ID", OracleType.Number, 10).Value = IIf(achAgrId = "", DBNull.Value, achAgrId)
                GroupName = New OracleParameter("P_GRP_CONTEXT", OracleType.Char, 500)
                GroupName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(GroupName)

                PlanName = New OracleParameter("P_PLN_CONTEXT", OracleType.Char, 500)
                PlanName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(PlanName)

                PartyName = New OracleParameter("P_PTY_CONTEXT", OracleType.Char, 500)
                PartyName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(PartyName)

                ProviderName = New OracleParameter("P_PROVIDER_CONTEXT", OracleType.Char, 500)
                ProviderName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ProviderName)

                BankName = New OracleParameter("P_BANK_CONTEXT", OracleType.Char, 500)
                BankName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(BankName)

                EnableEDIButton = New OracleParameter("P_ENABLE_EDI_BUTTON", OracleType.Char, 2)
                EnableEDIButton.Direction = ParameterDirection.Output
                cmd.Parameters.Add(EnableEDIButton)

                l_where = New OracleParameter("P_WHERE_STR", OracleType.Char, 2000)
                l_where.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_where)

                l_OrderBy = New OracleParameter("P_ORDER_BY", OracleType.Char, 2000)
                l_OrderBy.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_OrderBy)

                usr_mng_att = New OracleParameter("P_USER_CAN_MANAGE_ATT", OracleType.Char, 2)
                usr_mng_att.Direction = ParameterDirection.Output
                cmd.Parameters.Add(usr_mng_att)

                WindowTitle = New OracleParameter("P_WINDOW_TITLE", OracleType.Char, 2000)
                WindowTitle.Direction = ParameterDirection.Output
                cmd.Parameters.Add(WindowTitle)

                AttachErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                AttachErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(AttachErrMsg)
                cmd.ExecuteNonQuery()

                GroupName.Value = GroupName.Value.ToString().Trim()
                PlanName.Value = PlanName.Value.ToString().Trim()
                PartyName.Value = PartyName.Value.ToString().Trim()
                ProviderName.Value = ProviderName.Value.ToString().Trim()
                BankName.Value = BankName.Value.ToString().Trim()
                EnableEDIButton.Value = EnableEDIButton.Value.ToString().Trim()
                l_where.Value = l_where.Value.ToString().Trim()
                l_OrderBy.Value = l_OrderBy.Value.ToString().Trim()
                usr_mng_att.Value = usr_mng_att.Value.ToString().Trim()
                WindowTitle.Value = WindowTitle.Value.ToString().Trim()
                AttachErrMsg.Value = AttachErrMsg.Value.ToString().Trim()

                If AttachErrMsg.Value = "SUCCESS" Then
                    L_WhereCondition = l_where.Value
                End If

            Catch ex As Exception
                GetAttach = New GetAttachments
                GetAttach.ErrMsg = "ERROR"
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If


        If L_WhereCondition <> "" Then

            fromRecNo = (pageIndex * pageSize) + 1
            toRecNo = fromRecNo + pageSize - 1

            For Each expression As GridFilterExpression In filterExpressionlist
                If expression.FieldName = "creation_date" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                    End If
                End If


                filterExpressionVal = GetFilterExpression(expression)

                If filterExpressionVal <> "" Then
                    l_filterExpression = l_filterExpression + "AND " + filterExpressionVal.ToUpper
                End If
            Next

            If l_filterExpression <> "" Then
                l_filterExpression = " WHERE 1=1 " & l_filterExpression
            Else
                l_filterExpression = ""
            End If

            sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, l_OrderBy.Value, sortExpressions)

            Try
                Query = " SELECT * FROM ( " &
                                          " SELECT " &
                                                   " q.* " &
                                                   " , ROW_NUMBER() OVER (  " & sortExpressions & " ) rnum " &
                                                   " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                          " FROM ( " &
                                                   " SELECT " &
                                                            "  vw.att_id " &
                                                            " , vw.att_typ_id " &
                                                            " , vw.grp_id " &
                                                            " , vw.pln_id " &
                                                            " , vw.pty_id " &
                                                            " , vw.out_cor_id " &
                                                            " , vw.let_id " &
                                                            " , vw.clm_hdr_id " &
                                                            " , vw.rep_loc_id " &
                                                            " , vw.try_id " &
                                                            " , vw.grp_aso_txn_id " &
                                                            " , vw.comm_rec_hdr_id " &
                                                            " , vw.ref_rec_id " &
                                                            " , vw.port_other_link_id " &
                                                            " , vw.emp_pay_info_id " &
                                                            " , vw.client_pay_info_id " &
                                                            " , vw.comm_grp_id " &
                                                            " , vw.grp_comp_doc_id " &
                                                            " , vw.release_note_id " &
                                                            " , vw.pm_rec_id " &
                                                            " , vw.pm_inv_rec_id " &
                                                            " , vw.bac_men_id " &
                                                            " , vw.pm_ar_queue_txn_id " &
                                                            " , vw.adh_inv_hdr_id " &
                                                            " , vw.attachment_type  " &
                                                            " , vw.context_type    " &
                                                            " , vw.creation_date   " &
                                                            " , vw.att_desc        " &
                                                            " , vw.portal_view_flag " &
                                                            " , vw.context_desc " &
                                                            " , vw.created_by       " &
                                                            " , vw.context_column " &
                                                            " , vw.portal_user    " &
                                                            " , vw.adh_rec_id " &
                                                            " , (SELECT count(*) FROM attachment_histories ac WHERE ac.att_id = vw.att_id)     AttachmentHistory " &
                                                            " , vw.att_typ_desc " &
                                                            " , vw.show_in_hierarchy " &
                                                            " , vw.wf_task_txn_dtl_id " &
                                                            " , vw.wf_resp_id " &
                                                            " , vw.repr_recp_id" &
                                                            " , vw.ads_pre_auth_call_resp_id" &
                                                            " , vw.ach_agr_id" &
                                                     " FROM " &
                                                            " vw_backstage_attachments   vw " &
                                                    " WHERE " & L_WhereCondition &
                                                    " ORDER BY " & l_OrderBy.Value & ") q" & l_filterExpression &
                                  " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
                con.Open()
                cmd = New OracleCommand(Query, con)
                daAttachment.SelectCommand = cmd
                daAttachment.Fill(dsAttachment)

                Dim i As Integer = 0

                For Each drAttach As DataRow In dsAttachment.Tables(0).Rows
                    GetAttach = New GetAttachments()
                    GetAttach.att_id = drAttach("att_id").ToString
                    GetAttach.att_Typ_id = drAttach("att_typ_id").ToString
                    GetAttach.attachment_type = drAttach("attachment_type").ToString
                    GetAttach.context_type = drAttach("context_type").ToString
                    GetAttach.creation_date = Format(Convert.ToDateTime(drAttach("creation_date")), "MM-dd-yyyy").ToString
                    GetAttach.att_desc = drAttach("att_desc").ToString
                    GetAttach.portal_view_flag = (drAttach("portal_view_flag").ToString = "Y")
                    GetAttach.context_desc = drAttach("context_desc").ToString
                    GetAttach.created_by = drAttach("created_by").ToString
                    If drAttach("context_column").ToString = "ACH_AGR_ID" Then
                        GetAttach.context_column = context
                    Else
                        GetAttach.context_column = drAttach("context_column").ToString
                    End If
                    GetAttach.portal_user = drAttach("portal_user").ToString
                    GetAttach.RowCount = drAttach.Item("rows_count").ToString
                    GetAttach.window_title = WindowTitle.Value.ToString
                    GetAttach.AttachmentHistory = drAttach("AttachmentHistory").ToString
                    GetAttach.att_typ_desc = drAttach("att_typ_desc").ToString
                    GetAttach.wf_task_txn_dtl_id = drAttach("wf_task_txn_dtl_id").ToString
                    GetAttach.wf_Resp_Id = drAttach("wf_resp_id").ToString

                    If GroupName.Value.ToString <> "" Then
                        GetAttach.GroupName = GroupName.Value
                    Else
                        GetAttach.GroupName = ""
                    End If

                    If PlanName.Value.ToString <> "" Then
                        GetAttach.PlanName = PlanName.Value
                    Else
                        GetAttach.PlanName = ""
                    End If

                    If PartyName.Value.ToString <> "" Then
                        GetAttach.PartyName = PartyName.Value
                    Else
                        GetAttach.PartyName = ""
                    End If

                    If ProviderName.Value.ToString <> "" Then
                        GetAttach.ProviderName = ProviderName.Value
                    Else
                        GetAttach.ProviderName = ""
                    End If

                    If BankName.Value.ToString <> "" Then
                        GetAttach.BankName = BankName.Value
                    Else
                        GetAttach.BankName = ""
                    End If

                    GetAttach.EnableEDIButton = EnableEDIButton.Value
                    GetAttach.usr_mng_att = usr_mng_att.Value
                    GetAttach.ErrMsg = "SUCCESS"
                    GetAttachmentList.Add(GetAttach)
                Next

                If GetAttachmentList.Count = 0 Then
                    GetAttach = New GetAttachments
                    ''Added Vijayalakshmi.R.S on 12-Dec-2016- Empty record to show EDI Button
                    GetAttach.EnableEDIButton = EnableEDIButton.Value
                    GetAttach.ErrMsg = "NO RECORD"
                    GetAttach.window_title = WindowTitle.Value.ToString

                    If GroupName.Value.ToString <> "" Then
                        GetAttach.GroupName = GroupName.Value
                    Else
                        GetAttach.GroupName = ""
                    End If

                    If PlanName.Value.ToString <> "" Then
                        GetAttach.PlanName = PlanName.Value
                    Else
                        GetAttach.PlanName = ""
                    End If

                    If PartyName.Value.ToString <> "" Then
                        GetAttach.PartyName = PartyName.Value
                    Else
                        GetAttach.PartyName = ""
                    End If

                    If ProviderName.Value.ToString <> "" Then
                        GetAttach.ProviderName = ProviderName.Value
                    Else
                        GetAttach.ProviderName = ""
                    End If

                    If BankName.Value.ToString <> "" Then
                        GetAttach.BankName = BankName.Value
                    Else
                        GetAttach.BankName = ""
                    End If

                    GetAttachmentList.Add(GetAttach)
                End If

            Catch ex As Exception
                GetAttach = New GetAttachments()
                GetAttach.ErrMsg = ex.Message.Replace("""", "'")
                GetAttachmentList.Add(GetAttach)
            Finally
                If CBool(con.State) Then
                    daAttachment.Dispose()
                    dsAttachment.Dispose()
                    cmd.Dispose()
                    con.Close()
                End If
            End Try
        End If

        Return GetAttachmentList
    End Function

    'Created by siddharth.R (05-23-2016)
    Public Class GetAttachments
        Private _att_id As String
        Private _att_Typ_id As String
        Private _attachment_type As String
        Private _context_type As String
        Private _creation_date As String
        Private _att_desc As String
        Private _portal_view_flag As Boolean
        Private _created_by As String
        Private _portal_user As String
        Private _context_desc As String
        Private _context_column As String
        Private _ErrMsg As String
        Private _RowCount As String
        Private _window_title As String
        Private _GroupName As String
        Private _PlanName As String
        Private _PartyName As String
        Private _ProviderName As String
        Private _BankName As String
        Private _EnableEDIButton As String
        Private _usr_mng_att As String
        Private _AttachmentHistory As String
        Private _att_typ_desc As String
        Private _wf_task_txn_dtl_id As String
        Private _wf_Resp_Id As String


        Public Property att_id As String
            Get
                Return _att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property att_Typ_id As String
            Get
                Return _att_Typ_id
            End Get
            Set(ByVal value As String)
                If Me._att_Typ_id <> value Then
                    Me._att_Typ_id = value
                End If
            End Set
        End Property

        Public Property attachment_type As String
            Get
                Return _attachment_type
            End Get
            Set(ByVal value As String)
                If Me._attachment_type <> value Then
                    Me._attachment_type = value
                End If
            End Set
        End Property

        Public Property context_type() As String
            Get
                Return Me._context_type
            End Get
            Set(ByVal value As String)
                If Me._context_type <> value Then
                    Me._context_type = value
                End If
            End Set
        End Property

        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property att_desc() As String
            Get
                Return Me._att_desc
            End Get
            Set(ByVal value As String)
                If Me._att_desc <> value Then
                    Me._att_desc = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property context_desc() As String
            Get
                Return Me._context_desc
            End Get
            Set(ByVal value As String)
                If Me._context_desc <> value Then
                    Me._context_desc = value
                End If
            End Set
        End Property

        Public Property context_column() As String
            Get
                Return Me._context_column
            End Get
            Set(ByVal value As String)
                If Me._context_column <> value Then
                    Me._context_column = value
                End If
            End Set
        End Property

        Public Property portal_user() As String
            Get
                Return Me._portal_user
            End Get
            Set(ByVal value As String)
                If Me._portal_user <> value Then
                    Me._portal_user = value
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

        Public Property window_title As String
            Get
                Return Me._window_title
            End Get
            Set(value As String)
                If Me._window_title <> value Then
                    Me._window_title = value
                End If
            End Set
        End Property

        Public Property GroupName As String
            Get
                Return Me._GroupName
            End Get
            Set(value As String)
                If Me._GroupName <> value Then
                    Me._GroupName = value
                End If
            End Set
        End Property

        Public Property PlanName As String
            Get
                Return Me._PlanName
            End Get
            Set(value As String)
                If Me._PlanName <> value Then
                    Me._PlanName = value
                End If
            End Set
        End Property

        Public Property PartyName As String
            Get
                Return Me._PartyName
            End Get
            Set(value As String)
                If Me._PartyName <> value Then
                    Me._PartyName = value
                End If
            End Set
        End Property
        Public Property ProviderName As String
            Get
                Return Me._ProviderName
            End Get
            Set(value As String)
                If Me._ProviderName <> value Then
                    Me._ProviderName = value
                End If
            End Set
        End Property
        Public Property BankName As String
            Get
                Return Me._BankName
            End Get
            Set(value As String)
                If Me._BankName <> value Then
                    Me._BankName = value
                End If
            End Set
        End Property

        Public Property EnableEDIButton As String
            Get
                Return Me._EnableEDIButton
            End Get
            Set(value As String)
                If Me._EnableEDIButton <> value Then
                    Me._EnableEDIButton = value
                End If
            End Set
        End Property

        Public Property usr_mng_att As String
            Get
                Return Me._usr_mng_att
            End Get
            Set(value As String)
                If Me._usr_mng_att <> value Then
                    Me._usr_mng_att = value
                End If
            End Set
        End Property

        Public Property AttachmentHistory As String
            Get
                Return Me._AttachmentHistory
            End Get
            Set(value As String)
                If Me._AttachmentHistory <> value Then
                    Me._AttachmentHistory = value
                End If
            End Set
        End Property

        Public Property att_typ_desc As String
            Get
                Return Me._att_typ_desc
            End Get
            Set(value As String)
                If Me._att_typ_desc <> value Then
                    Me._att_typ_desc = value
                End If
            End Set
        End Property
        Public Property wf_Resp_Id As String
            Get
                Return Me._wf_Resp_Id
            End Get
            Set(value As String)
                If Me._wf_Resp_Id <> value Then
                    Me._wf_Resp_Id = value
                End If
            End Set
        End Property

        Public Property wf_task_txn_dtl_id As String
            Get
                Return Me._wf_task_txn_dtl_id
            End Get
            Set(value As String)
                If Me._wf_task_txn_dtl_id <> value Then
                    Me._wf_task_txn_dtl_id = value
                End If
            End Set
        End Property

    End Class

    'Created by siddharth.R (05-25-2016) for delete Attachment
    <WebMethod(EnableSession:=True)>
    Public Function RemoveAttachment(ByVal l_AttID As String)
        Dim Attachcon As New OracleConnection
        Attachcon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim Attachcmd As New OracleCommand
        Dim DeleteErrMsg As New OracleParameter
        Dim ReturnAttacg As String
        Try
            Attachcon.Open()
            Attachcmd = New OracleCommand("att_pkg.delete_attachment", Attachcon)
            Attachcmd.CommandType = CommandType.StoredProcedure
            Attachcmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 10).Value = l_AttID

            DeleteErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            DeleteErrMsg.Direction = ParameterDirection.Output
            Attachcmd.Parameters.Add(DeleteErrMsg)

            Attachcmd.ExecuteNonQuery()
            DeleteErrMsg.Value = DeleteErrMsg.Value.ToString().Trim()
            ReturnAttacg = DeleteErrMsg.Value
        Catch ex As Exception
            ReturnAttacg = ex.Message.Replace("""", "'")
            Attachcmd.Dispose()
            Attachcon.Close()
        Finally
            Attachcmd.Dispose()
            Attachcon.Close()
        End Try

        Return ReturnAttacg
    End Function

    ' Created by siddharth.R - (05-25-2016) for getting AttachmentType
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim AttachQuery As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( at.att_typ_code like '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            AttachQuery = " SELECT " &
                                   " at.att_typ_id " &
                                   " , at.att_typ_code          att_typ_code " &
                                   " , at.description           description " &
                            " FROM " &
                                   " attachment_types     at " &
                           " WHERE " &
                                    EnterKeyCond &
                        " ORDER BY " &
                                   " at.att_typ_code "

            Dim Attachcon As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            Dim Attachcmd As New OracleCommand(AttachQuery, Attachcon)
            Dim daAttach As New OracleDataAdapter(Attachcmd)
            Dim dtAttach As New DataTable()


            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                Attachcon.Open()
                daAttach.Fill(dtAttach)

                Dim i As Integer = 0


                For Each dtRow As DataRow In dtAttach.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("att_typ_code").ToString
                    itemData.Value = dtRow("att_typ_id").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray
            Finally
                dtAttach.Dispose()
                daAttach.Dispose()
                Attachcmd.Dispose()
                Attachcon.Close()
            End Try
        End If

        Return comboData
    End Function

    ' Created by siddharth.R - (05-25-2016) for getting AttachmentType
    <WebMethod(EnableSession:=True)>
    Public Function UpdateAttachment(ByVal p_att_id As String, ByVal p_att_typ_id As String, ByVal p_desc As String, ByVal p_portal_view_flag As String)
        Dim Attachcon As New OracleConnection
        Attachcon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim Attachcmd As New OracleCommand
        Dim UpdateErrMsg As New OracleParameter
        Dim ReturnUpdate As String


        Try
            Attachcon.Open()
            Attachcmd = New OracleCommand("backstage_pkg.upd_backstage_attach", Attachcon)
            Attachcmd.CommandType = Data.CommandType.StoredProcedure
            Attachcmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = p_att_id
            Attachcmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = p_att_typ_id
            Attachcmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = p_desc
            Attachcmd.Parameters.Add("P_PORTAL_VIEW_FLAG", OracleType.VarChar, 1).Value = p_portal_view_flag

            UpdateErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            UpdateErrMsg.Direction = ParameterDirection.Output
            Attachcmd.Parameters.Add(UpdateErrMsg)

            Attachcmd.ExecuteNonQuery()
            UpdateErrMsg.Value = UpdateErrMsg.Value.ToString().Trim()
            ReturnUpdate = UpdateErrMsg.Value
        Catch ex As Exception
            ReturnUpdate = ex.Message.Replace("""", "'")
            Attachcmd.Dispose()
            Attachcon.Close()
        Finally
            Attachcmd.Dispose()
            Attachcon.Close()
        End Try

        Return ReturnUpdate
    End Function


    '' ----------------------------------- Added by Kumar, Jaiyanthi and Prasanna For ucInsuranceInfoClient user control - Begin --------------------------------

    '' Added by Kumar on 05-24-2016
    <WebMethod(EnableSession:=True)>
    Public Function getStuBillPayOption(ByVal p_stu_id As Integer) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim returnValue As String
        Dim drStuBill As OracleDataReader
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim sQuery As String = " SELECT " &
                                        " pm_bill_pay_option " &
                                        " , coun_bill_pay_option " &
                                        " , ads_bill_pay_option " &
                                        " , pty_pkg.get_pty_name(pty_id) StudentName " &
                                        " , pm_selfpay_rea_id " &
                                        " , coun_selfpay_rea_id " &
                                        " , ads_selfpay_rea_id " &
                                        " , (SELECT reason FROM selfpay_reasons spr WHERE spr.selfpay_rea_id = pm_selfpay_rea_id) PMSelfPayReason " &
                                        " , (SELECT reason FROM selfpay_reasons spr WHERE spr.selfpay_rea_id = coun_selfpay_rea_id) COUNSELSelfPayReason " &
                                        " , (SELECT reason FROM selfpay_reasons spr WHERE spr.selfpay_rea_id = ads_selfpay_rea_id) ADSSelfPayReason " &
                                    " FROM " &
                                        " students " &
                                    " WHERE " &
                                        " stu_id = " & p_stu_id

            cmd = New OracleCommand(sQuery, con)
            drStuBill = cmd.ExecuteReader()
            If drStuBill.HasRows Then
                drStuBill.Read()
                returnValue = drStuBill("ads_bill_pay_option").ToString() + "|" + drStuBill("pm_bill_pay_option").ToString() + "|" + drStuBill("coun_bill_pay_option").ToString() & "|" & drStuBill("StudentName") & "|" & drStuBill("pm_selfpay_rea_id") & "|" & drStuBill("coun_selfpay_rea_id") & "|" & drStuBill("ads_selfpay_rea_id") & "|" & drStuBill("PMSelfPayReason") & "|" & drStuBill("COUNSELSelfPayReason") & "|" & drStuBill("ADSSelfPayReason")
                drStuBill.Close()
            End If
            drStuBill.Dispose()
        Catch ex As Exception
            returnValue = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return returnValue
    End Function

    '' Added by Kumar on 05-25-2016
    <WebMethod(EnableSession:=True)>
    Public Function updStuBillPayOption(p_stu_id As String, p_app_name As String, p_bill_pay_option As String, p_selfpay_rea_id As String) As String
        Dim returnValue As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If p_stu_id <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("STU_PKG.MNG_STU_BILL_PAY_OPT", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 60).Value = p_app_name
                cmd.Parameters.Add("P_STU_ID", OracleType.Number, 10).Value = p_stu_id
                cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
                cmd.Parameters.Add("P_BILL_PAY_OPTION", OracleType.VarChar, 10).Value = p_bill_pay_option
                cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = IIf(p_selfpay_rea_id = "", DBNull.Value, p_selfpay_rea_id)
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value = "SUCCESS" Then
                    returnValue = "SUCCESS"
                Else
                    returnValue = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
                End If
            Catch ex As Exception
                returnValue = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                If CBool(con.State) Then
                    cmd.Dispose()
                    con.Close()
                End If
            End Try
        End If

        Return returnValue
    End Function

    ' Added by Jaiyanthi on 06-23-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetImageDetails(ByVal p_stu_id As String, ByVal P_GRP_ID As String) As System.Collections.Generic.IList(Of imgDetailsList)
        Dim imgDetailsList As New Generic.List(Of imgDetailsList)
        Dim conImgDet As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdImgDet As New OracleCommand
        Dim drImgDet As OracleDataReader
        Dim dsImgDet As New DataSet()
        Dim daImgDet As New OracleDataAdapter
        Dim imgDet As imgDetailsList
        Try
            cmdImgDet = New OracleCommand(String.Format(" SELECT " &
                                                                 "    eei.edi_ext_img_id " &
                                                                 " , eei.download_date " &
                                                                 " , TO_CHAR(eei.download_date, 'MM-dd-YYYY')  DownloadDate " &
                                                                 " , att.att_id   " &
                                                                 " , att.description " &
                                                                 " , att.file_name " &
                                                                 " , eei.student_id " &
                                                        " FROM " &
                                                                 " edi_external_images eei " &
                                                                 "  JOIN attachments att ON (att.edi_ext_img_id = eei.edi_ext_img_id) " &
                                                                 "  JOIN attachment_types atype ON ( atype.att_typ_id = att.att_typ_id AND atype.att_typ_code='EXT_IMG' ) " &
                                                        " WHERE " &
                                                                  " eei.grp_id= " & P_GRP_ID &
                                                                  " and eei.student_id= (select student_id from students where stu_id = " & p_stu_id & ")"), conImgDet)
            conImgDet.Open()
            daImgDet.SelectCommand = cmdImgDet
            daImgDet.Fill(dsImgDet)

            For Each row As DataRow In dsImgDet.Tables(0).Rows
                imgDet = New imgDetailsList


                imgDet.edi_ext_img_id = row("edi_ext_img_id").ToString()
                imgDet.DownloadDate = row("DownloadDate").ToString()

                imgDet.att_id = row("att_id").ToString()
                imgDet.description = row("description").ToString()

                imgDet.file_name = row("file_name").ToString()
                imgDet.student_id = row("student_id").ToString()
                imgDet.ErrMsg = "SUCCESS"
                imgDetailsList.Add(imgDet)
            Next
        Catch ex As Exception
            imgDet = New imgDetailsList
            imgDet.ErrMsg = ex.Message.Replace("""", "'")
            imgDetailsList.Add(imgDet)
        Finally
            cmdImgDet.Dispose()
            conImgDet.Close()
            daImgDet.Dispose()
            dsImgDet.Dispose()
        End Try

        Return imgDetailsList
    End Function

    ' Added by Kumar on 05-25-2016
    <WebMethod(EnableSession:=True)>
    Public Function getStuInsuranceInfo(p_stu_id As String) As System.Collections.Generic.IList(Of StuInsInfo)
        Dim returnValue As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daStuInsInfo As New OracleDataAdapter
        Dim dsStuInsInfo As New DataSet
        Dim dtStuInsInfo As New DataTable
        Dim StuInsInfoData As New System.Collections.Generic.List(Of StuInsInfo)
        Dim l_StuInsInfo As StuInsInfo

        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Dim query As String = "  SELECT " &
                                        " sii.STU_INS_INFO_ID stu_ins_info_id " &
                                        " , sii.PRIMARY_INSURED_NAME " &
                                        " , sii.PRIMARY_INSURED_FIRST_NAME " &
                                        " , sii.STU_RELATIONSHIP_TO_INSURED " &
                                        " , sii.INSURANCE_CARRIER " &
                                        " , sii.INS_CAR_ID " &
                                        " , sii.PM_INS_CAR_ID " &
                                        " , ic.CARRIER_NAME " &
                                        " , pic.VIVATURE_PAYER_DESC " &
                                        " , sii.PAYER_ID " &
                                        " , sii.ADDRESS_1   si_address_1 " &
                                        " , ic.ADDRESS_1    INS_CAR_ADDRESS_1 " &
                                        " , pic.ADDRESS_1   PM_INS_CAR_ADDRESS_1 " &
                                        " , sii.ADDRESS_2   si_address_2 " &
                                        " , ic.ADDRESS_2    INS_CAR_ADDRESS_2 " &
                                        " , pic.ADDRESS_2   PM_INS_CAR_ADDRESS_2 " &
                                        " , sii.CITY        si_city  " &
                                        " , ic.CITY         INS_CAR_CITY " &
                                        " , pic.CITY        PM_INS_CAR_CITY " &
                                        " , sii.STATE      si_state " &
                                        " , ic.STATE        INS_CAR_STATE " &
                                        " , pic.ADDR_STATE  PM_INS_CAR_ADDR_STATE " &
                                        " , sii.ZIP        si_zip " &
                                        " , ic.ZIP          INS_CAR_ZIP " &
                                        " , pic.ZIP         PM_INS_CAR_ZIP " &
                                        " , sii.AMD_EXT_CAR_LOOK_ID " &
                                        " , sii.INSURANCE_CATEGORY " &
                                        " , sii.POLICY_NUMBER " &
                                        " , sii.PRIMARY_EMPLOYER " &
                                        " , sii.GROUP_NUMBER " &
                                        " , TO_CHAR(sii.EFFECTIVE_DATE, 'MM-dd-YYYY')    EFFECTIVE_DATE  " &
                                        " , TO_CHAR(sii.EXPIRATION_DATE, 'MM-dd-YYYY')    EXPIRATION_DATE " &
                                        " , TO_CHAR(sii.PRIMARY_BIRTH_DATE, 'MM-dd-YYYY')    PRIMARY_BIRTH_DATE  " &
                                        " , sii.COUNSELING_CARRIER_FLAG " &
                                        " , sii.PRE_AUTH_REQ_FLAG " &
                                        " , sii.REFERRAL_REQ_FLAG " &
                                        " , sii.CARRIER_PHONE " &
                                        " , sii.STATUS_PHONE " &
                                        " , sii.PRE_AUTH_PHONE " &
                                        " , sii.PRIMARY_ADDRESS_1 " &
                                        " , sii.PRIMARY_ADDRESS_2 " &
                                        " , sii.PRIMARY_GENDER    " &
                                        " , sii.PRIMARY_CITY " &
                                        " , sii.PRIMARY_STATE " &
                                        " , sii.PRIMARY_ZIP " &
                                        " , sii.PRIMARY_SSN_ID " &
                                        " , sii.DELETE_FLAG " &
                                        " , sii.stu_id  " &
                                        " , ( SELECT att.att_id FROM attachments att JOIN attachment_types att_typ ON ( att.att_typ_id = att_typ.att_typ_id ) WHERE att.stu_ins_info_id = sii.stu_ins_info_id AND att_typ.att_typ_code = 'INS_FRONT' ) ins_front_att_id " &
                                        " , ( SELECT att.att_id FROM attachments att JOIN attachment_types att_typ ON ( att.att_typ_id = att_typ.att_typ_id ) WHERE att.stu_ins_info_id = sii.stu_ins_info_id AND att_typ.att_typ_code = 'INS_BACK' ) ins_back_att_id " &
                                        " , sii.recognized_by_carrier " &
                                        " , sii.notes " &
                                    " FROM " &
                                        " student_insurance_info            sii " &
                                        " LEFT JOIN insurance_carriers      ic ON ( sii.ins_car_id = ic.ins_car_id ) " &
                                        " LEFT JOIN pm_insurance_carriers   pic ON ( sii.pm_ins_car_id = pic.pm_ins_car_id ) " &
                                    " WHERE " &
                                        " sii.stu_id = " & p_stu_id &
                                    " ORDER BY " &
                                        " sii.delete_flag "

            con.Open()
            cmd = New OracleCommand(query, con)
            dtStuInsInfo.Load(cmd.ExecuteReader, LoadOption.OverwriteChanges)

            If dtStuInsInfo.Rows.Count > 0 Then
                For Each drStuInsInfo As DataRow In dtStuInsInfo.Rows
                    l_StuInsInfo = New StuInsInfo
                    l_StuInsInfo.stu_ins_info_id = drStuInsInfo("stu_ins_info_id").ToString
                    l_StuInsInfo.primary_insured_name = drStuInsInfo("primary_insured_name").ToString
                    l_StuInsInfo.primary_insured_first_name = drStuInsInfo("primary_insured_first_name").ToString
                    l_StuInsInfo.stu_relationship_to_insured = drStuInsInfo("stu_relationship_to_insured").ToString
                    l_StuInsInfo.insurance_carrier = drStuInsInfo("insurance_carrier").ToString
                    l_StuInsInfo.ins_car_id = drStuInsInfo("ins_car_id").ToString
                    l_StuInsInfo.pm_ins_car_id = drStuInsInfo("pm_ins_car_id").ToString
                    l_StuInsInfo.stu_id = drStuInsInfo("stu_id").ToString

                    l_StuInsInfo.payer_id = drStuInsInfo("payer_id").ToString

                    l_StuInsInfo.si_address_1 = drStuInsInfo("si_address_1").ToString
                    l_StuInsInfo.si_address_2 = drStuInsInfo("si_address_2").ToString
                    l_StuInsInfo.si_city = drStuInsInfo("si_city").ToString
                    l_StuInsInfo.si_state = drStuInsInfo("si_state").ToString
                    l_StuInsInfo.si_zip = drStuInsInfo("si_zip").ToString



                    If (drStuInsInfo("ins_car_id").ToString = "" And drStuInsInfo("pm_ins_car_id").ToString = "") Then
                        l_StuInsInfo.carrier_name = drStuInsInfo("INSURANCE_CARRIER").ToString
                        l_StuInsInfo.address_1 = drStuInsInfo("si_address_1").ToString
                        l_StuInsInfo.address_2 = drStuInsInfo("si_address_2").ToString
                        l_StuInsInfo.city = drStuInsInfo("si_city").ToString
                        l_StuInsInfo.state = drStuInsInfo("si_state").ToString
                        l_StuInsInfo.zip = drStuInsInfo("si_zip").ToString
                    Else
                        If drStuInsInfo("pm_ins_car_id").ToString = "" Then
                            l_StuInsInfo.carrier_name = drStuInsInfo("carrier_name").ToString
                            l_StuInsInfo.address_1 = drStuInsInfo("ins_car_address_1").ToString
                            l_StuInsInfo.address_2 = drStuInsInfo("ins_car_address_2").ToString
                            l_StuInsInfo.city = drStuInsInfo("ins_car_city").ToString
                            l_StuInsInfo.state = drStuInsInfo("ins_car_state").ToString
                            l_StuInsInfo.zip = drStuInsInfo("ins_car_zip").ToString
                        Else
                            l_StuInsInfo.carrier_name = drStuInsInfo("vivature_payer_desc").ToString
                            l_StuInsInfo.address_1 = drStuInsInfo("pm_ins_car_address_1").ToString
                            l_StuInsInfo.address_2 = drStuInsInfo("pm_ins_car_address_2").ToString
                            l_StuInsInfo.city = drStuInsInfo("pm_ins_car_city").ToString
                            l_StuInsInfo.state = drStuInsInfo("pm_ins_car_addr_state").ToString
                            l_StuInsInfo.zip = drStuInsInfo("pm_ins_car_zip").ToString
                        End If
                    End If

                    l_StuInsInfo.amd_ext_car_look_id = drStuInsInfo("amd_ext_car_look_id").ToString
                    l_StuInsInfo.insurance_category = drStuInsInfo("insurance_category").ToString
                    l_StuInsInfo.policy_number = drStuInsInfo("policy_number").ToString
                    l_StuInsInfo.primary_employer = drStuInsInfo("primary_employer").ToString
                    If drStuInsInfo("primary_gender").ToString <> "" Then
                        l_StuInsInfo.primary_gender = If(drStuInsInfo("primary_gender") = "M", "Male", "Female")
                    Else
                        l_StuInsInfo.primary_gender = drStuInsInfo("primary_gender").ToString
                    End If

                    l_StuInsInfo.group_number = drStuInsInfo("group_number").ToString
                    l_StuInsInfo.effective_date = drStuInsInfo("effective_date").ToString
                    l_StuInsInfo.expiration_date = drStuInsInfo("expiration_date").ToString
                    l_StuInsInfo.counseling_carrier_flag = (drStuInsInfo("counseling_carrier_flag") = "Y")
                    l_StuInsInfo.pre_auth_req_flag = (drStuInsInfo("pre_auth_req_flag") = "Y")
                    l_StuInsInfo.referral_req_flag = (drStuInsInfo("referral_req_flag") = "Y")
                    l_StuInsInfo.carrier_phone = drStuInsInfo("carrier_phone").ToString
                    l_StuInsInfo.status_phone = drStuInsInfo("status_phone").ToString
                    l_StuInsInfo.pre_auth_phone = drStuInsInfo("pre_auth_phone").ToString
                    l_StuInsInfo.primary_birth_date = drStuInsInfo("primary_birth_date").ToString
                    l_StuInsInfo.primary_address_1 = drStuInsInfo("primary_address_1").ToString
                    l_StuInsInfo.primary_address_2 = drStuInsInfo("primary_address_2").ToString
                    l_StuInsInfo.primary_city = drStuInsInfo("primary_city").ToString
                    l_StuInsInfo.primary_state = drStuInsInfo("primary_state").ToString
                    l_StuInsInfo.primary_zip = drStuInsInfo("primary_zip").ToString
                    l_StuInsInfo.primary_ssn_id = drStuInsInfo("primary_ssn_id").ToString
                    l_StuInsInfo.delete_flag = If(drStuInsInfo("delete_flag") = "Y", "Yes", "No")
                    l_StuInsInfo.FrontAttID = drStuInsInfo("ins_front_att_id").ToString
                    l_StuInsInfo.BackAttID = drStuInsInfo("ins_back_att_id").ToString
                    l_StuInsInfo.recognized_by_carrier = If(drStuInsInfo("recognized_by_carrier") = "I", "Invalid", If(drStuInsInfo("recognized_by_carrier") = "Y", "Yes", "No"))
                    l_StuInsInfo.notes = drStuInsInfo("notes").ToString
                    l_StuInsInfo.err_msg = "SUCCESS"
                    StuInsInfoData.Add(l_StuInsInfo)
                Next
            End If
        Catch ex As Exception
            l_StuInsInfo = New StuInsInfo
            l_StuInsInfo.err_msg = ex.Message.ToString
            StuInsInfoData.Add(l_StuInsInfo)
        Finally
            dtStuInsInfo.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return StuInsInfoData
    End Function

    ' Added by Jaiyanthi on 05-22-2016
    <WebMethod(EnableSession:=True)>
    Public Function InsertInsuranceInfo(ByVal InsInsuranceInsert As String, ByVal InsAddress1Insert As String, ByVal InsAddress2Insert As String, ByVal InsCityInsert As String, ByVal InsStateInsert As String,
        ByVal InsZipInsert As String, ByVal InsExtCarID As String,
        ByVal InsEmployer As String, ByVal InsInsCategory As String,
        ByVal InsPolicy As String, ByVal InsGroup As String, ByVal InsertEffDate As String, ByVal InsExpDate As String, ByVal chkInsCounsCarrier As String,
        ByVal chkInsAuth As String, ByVal chkInsReff As String, ByVal InsCarrPhone As String, ByVal InsStatusPhone As String, ByVal InsAuthorization As String, ByVal InsRel As String, ByVal InsInsFirstName As String, ByVal InsLastName As String, ByVal Insssn As String, ByVal InsAdd1 As String, ByVal InsAdd2 As String, ByVal InsertPrimaryDOB As String,
        ByVal InsPrimCity As String, ByVal InsPrimState As String, ByVal InsZipIns As String, ByVal hfInsCarID As String, ByVal hfAmdExtLookupID As String,
        ByVal hfPMInsCarID As String, ByVal hfSelectedGrpID As String, ByVal hfUploadCount As String, ByVal stuIDIns As String,
        ByVal InsFrntFileName As String, ByVal InsFrntFileBase As String, ByVal InsBackFileName As String, ByVal InsBackFileBase As String, ByVal empName As String,
        ByVal InsFrontAttID As String, ByVal InsBackAttID As String, ByVal PrimaryGender As String, ByVal chkComplete As String, ByVal nextDocScanID As String, ByVal notes As String) As String

        'hfUploadCount = "N"
        empName = Trim(empName)
        Dim l_sqlconnstr As New ConnString
        Dim conInsertInsInfo As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdInsertInsInfo As New OracleCommand
        Dim l_msg As OracleParameter
        Dim result As String = "SUCCESS"
        Dim l_amd_ext_car_look_id As OracleParameter
        Dim l_stu_ins_info_id As OracleParameter

        If hfInsCarID = "" And hfAmdExtLookupID = "" And hfPMInsCarID = "" Then
            Try
                Dim l_query As String = " DECLARE " &
                                                " l_amd_ext_car_look_id NUMBER := NULL ; " &
                                        " BEGIN " &
                                                    " /* Check whether this group is amd billing group */" &
                                                    " IF ads_pkg.amd_billing_enabled(:P_GRP_ID) = ecs_pkg.const_true THEN " &
                                                    "   /* Create a record in amd_ext_carr_lookup */ " &
                                                    "   SELECT cla_amd_ext_car_look_seq.nextval INTO l_amd_ext_car_look_id FROM dual ; " &
                                                    "   /* Insert */ " &
                                                    "   INSERT INTO amd_ext_carr_lookup " &
                                                                        " ( amd_ext_car_look_id " &
                                                                        " , carrier_name " &
                                                                        " , address_1 " &
                                                                        " , address_2 " &
                                                                        " , city " &
                                                                        " , state " &
                                                                        " , zip " &
                                                                        " , grp_id) " &
                                                                        " VALUES " &
                                                                        " ( l_amd_ext_car_look_id " &
                                                                        " , :P_CARRIER_NAME " &
                                                                        " , :P_ADDRESS_1 " &
                                                                        " , :P_ADDRESS_2 " &
                                                                        " , :P_CITY " &
                                                                        " , :P_STATE " &
                                                                        " , :P_ZIP " &
                                                                        " , :P_GRP_ID) ; " &
                                                    " END IF ; " &
                                                    " /* Now assign the new id to the student insurance info record */ " &
                                                    " :P_AMD_EXT_CAR_LOOK_ID := l_amd_ext_car_look_id ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ;" &
                                                    " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM; " &
                                                    " ROLLBACK; " &
                                        " END; "

                conInsertInsInfo.Open()
                cmdInsertInsInfo = New OracleCommand(l_query, conInsertInsInfo)
                cmdInsertInsInfo.CommandType = CommandType.Text
                cmdInsertInsInfo.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 60).Value = IIf(InsInsuranceInsert = "", DBNull.Value, InsInsuranceInsert)
                cmdInsertInsInfo.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = IIf(InsAddress1Insert = "", DBNull.Value, InsAddress1Insert)
                cmdInsertInsInfo.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = IIf(InsAddress2Insert = "", DBNull.Value, InsAddress2Insert)
                cmdInsertInsInfo.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = IIf(InsCityInsert = "", DBNull.Value, InsCityInsert)
                cmdInsertInsInfo.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = IIf(InsStateInsert = "", DBNull.Value, InsStateInsert)
                cmdInsertInsInfo.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = IIf(InsZipInsert = "", DBNull.Value, InsZipInsert)
                cmdInsertInsInfo.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(hfSelectedGrpID = "", DBNull.Value, hfSelectedGrpID)

                l_amd_ext_car_look_id = New OracleParameter("P_AMD_EXT_CAR_LOOK_ID", OracleType.Number, 10)
                l_amd_ext_car_look_id.Direction = ParameterDirection.Output
                cmdInsertInsInfo.Parameters.Add(l_amd_ext_car_look_id)

                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                l_msg.Direction = ParameterDirection.Output
                cmdInsertInsInfo.Parameters.Add(l_msg)
                cmdInsertInsInfo.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                If l_msg.Value = "SUCCESS" Then
                    hfAmdExtLookupID = l_amd_ext_car_look_id.Value.ToString
                Else
                    hfAmdExtLookupID = ""
                    result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
                    Return result
                End If

            Catch ex As Exception
                result = "ERROR|" & ex.Message.Replace("""", "'")
                Return result
            Finally
                cmdInsertInsInfo.Dispose()
                conInsertInsInfo.Close()
                conInsertInsInfo.Dispose()
            End Try
        End If

        If hfInsCarID <> "" Or hfPMInsCarID <> "" Or hfAmdExtLookupID <> "" Then

            Dim conInsertIns As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdInsertIns As New OracleCommand
            Try

                Dim l_UpdateQuery As String = " BEGIN " &
                                                         " INSERT INTO " &
                                                                " student_insurance_info ( " &
                                                                       " insurance_carrier " &
                                                                       " , address_1 " &
                                                                       " , address_2 " &
                                                                       " , city " &
                                                                       " , state " &
                                                                       " , zip " &
                                                                       " , ins_car_id " &
                                                                       " , amd_ext_car_look_id " &
                                                                       " , pm_ins_car_id " &
                                                                       " , primary_employer " &
                                                                       " , insurance_category " &
                                                                       " , policy_number " &
                                                                       " , group_number " &
                                                                       " , effective_date " &
                                                                       " , expiration_date " &
                                                                       " , insurance_card_flag " &
                                                                       " , hipaa_ferpa_release_flag " &
                                                                       " , medical_release_signed_flag " &
                                                                       " , medical_release_rejected_flag " &
                                                                       " , stu_id " &
                                                                       " , pre_auth_req_flag " &
                                                                       " , referral_req_flag " &
                                                                       " , counseling_carrier_flag " &
                                                                       " , carrier_phone " &
                                                                       " , status_phone " &
                                                                       " , pre_auth_phone " &
                                                                       " , stu_relationship_to_insured " &
                                                                       " , primary_insured_first_name " &
                                                                       " , primary_insured_name " &
                                                                       " , primary_ssn_id " &
                                                                       " , primary_address_1 " &
                                                                       " , primary_address_2 " &
                                                                       " , primary_birth_date " &
                                                                       " , primary_city " &
                                                                       " , primary_state " &
                                                                       " , primary_zip " &
                                                                       " , delete_flag " &
                                                                       " , primary_gender" &
                                                                       " , notes " &
                                                                       " ) " &
                                                               " VALUES ( " &
                                                                       " :P_INSURANCE_CARRIER " &
                                                                       " , :P_ADDRESS_1 " &
                                                                       " , :P_ADDRESS_2 " &
                                                                       " , :P_CITY " &
                                                                       " , :P_STATE " &
                                                                       " , :P_ZIP " &
                                                                       " , :P_INS_CAR_ID " &
                                                                       " , :P_AMD_EXT_CAR_LOOK_ID " &
                                                                       " , :P_PM_INS_CAR_ID " &
                                                                       " , :P_PRIMARY_EMPLOYER " &
                                                                       " , :P_INSURANCE_CATEGORY  " &
                                                                       " , :P_POLICY_NUMBER  " &
                                                                       " , :P_GROUP_NUMBER   " &
                                                                       " , :P_EFFECTIVE_DATE  " &
                                                                       " , :P_EXPIRATION_DATE  " &
                                                                       " , :P_INSURANCE_CARD_FLAG " &
                                                                       " , 'N' " &
                                                                       " , 'N' " &
                                                                       " , 'N' " &
                                                                       " , :P_STU_ID " &
                                                                       " , :P_PRE_AUTH_REQ_FLAG  " &
                                                                       " , :P_REFERRAL_REQ_FLAG  " &
                                                                       " , :P_COUNSELING_CARRIER_FLAG  " &
                                                                       " , :P_CARRIER_PHONE  " &
                                                                       " , :P_STATUS_PHONE  " &
                                                                       " , :P_PRE_AUTH_PHONE  " &
                                                                       " , :P_STU_RELATIONSHIP_TO_INSURED  " &
                                                                       " , :P_PRIMARY_INSURED_FIRST_NAME  " &
                                                                       " , :P_PRIMARY_INSURED_NAME  " &
                                                                       " , :P_PRIMARY_SSN_ID  " &
                                                                       " , :P_PRIMARY_ADDRESS_1  " &
                                                                       " , :P_PRIMARY_ADDRESS_2  " &
                                                                       " , :P_PRIMARY_BIRTH_DATE  " &
                                                                       " , :P_PRIMARY_CITY   " &
                                                                       " , :P_PRIMARY_STATE  " &
                                                                       " , :P_PRIMARY_ZIP " &
                                                                       " , 'N' " &
                                                                          " , :P_PRIMARY_GENDER " &
                                                                          " , :P_NOTES " &
                                                                      " ) " &
                                                         " RETURNING " &
                                                                  " stu_ins_info_id " &
                                                         " INTO " &
                                                                  " :P_STU_INS_INFO_ID ; " &
                                                         " :P_MESSAGE := 'SUCCESS' ; " &
                                             " EXCEPTION " &
                                                         " WHEN OTHERS THEN " &
                                                                      " :P_MESSAGE := SQLERRM ; " &
                                                                      " ROLLBACK ; " &
                                             " END ; "

                conInsertIns.Open()
                cmdInsertIns = New OracleCommand(l_UpdateQuery, conInsertIns)
                cmdInsertIns.CommandType = CommandType.Text
                cmdInsertIns.Parameters.Add("P_INSURANCE_CARRIER", OracleType.VarChar, 60).Value = IIf(InsInsuranceInsert = "", DBNull.Value, InsInsuranceInsert)
                cmdInsertIns.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = IIf(InsAddress1Insert = "", DBNull.Value, InsAddress1Insert)
                cmdInsertIns.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = IIf(InsAddress2Insert = "", DBNull.Value, InsAddress2Insert)
                cmdInsertIns.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = IIf(InsCityInsert = "", DBNull.Value, InsCityInsert)
                cmdInsertIns.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = IIf(InsStateInsert = "", DBNull.Value, InsStateInsert)
                cmdInsertIns.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = IIf(InsZipInsert = "", DBNull.Value, InsZipInsert)
                cmdInsertIns.Parameters.Add("P_INS_CAR_ID", OracleType.Number, 10).Value = IIf(hfInsCarID = "", DBNull.Value, hfInsCarID)
                cmdInsertIns.Parameters.Add("P_AMD_EXT_CAR_LOOK_ID", OracleType.Number, 10).Value = IIf(hfAmdExtLookupID = "", DBNull.Value, hfAmdExtLookupID)
                cmdInsertIns.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = IIf(hfPMInsCarID = "", DBNull.Value, hfPMInsCarID)

                cmdInsertIns.Parameters.Add("P_PRIMARY_EMPLOYER", OracleType.VarChar, 60).Value = IIf(InsEmployer = "", DBNull.Value, InsEmployer)
                cmdInsertIns.Parameters.Add("P_INSURANCE_CATEGORY", OracleType.VarChar, 10).Value = IIf(InsInsCategory = "", DBNull.Value, InsInsCategory)
                cmdInsertIns.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = IIf(InsPolicy = "", DBNull.Value, InsPolicy)
                cmdInsertIns.Parameters.Add("P_GROUP_NUMBER", OracleType.VarChar, 30).Value = IIf(InsGroup = "", DBNull.Value, InsGroup)
                cmdInsertIns.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(InsertEffDate = "", DBNull.Value, InsertEffDate)
                cmdInsertIns.Parameters.Add("P_EXPIRATION_DATE", OracleType.DateTime).Value = IIf(InsExpDate = "", DBNull.Value, InsExpDate)

                If hfUploadCount = "" Then
                    cmdInsertIns.Parameters.Add("P_INSURANCE_CARD_FLAG", OracleType.VarChar, 1).Value = "Y"
                Else
                    cmdInsertIns.Parameters.Add("P_INSURANCE_CARD_FLAG", OracleType.VarChar, 1).Value = "N"
                End If

                cmdInsertIns.Parameters.Add("P_STU_ID", OracleType.Number, 10).Value = IIf(stuIDIns = "", DBNull.Value, stuIDIns)
                cmdInsertIns.Parameters.Add("P_PRE_AUTH_REQ_FLAG", OracleType.VarChar, 1).Value = IIf(chkInsAuth = "", DBNull.Value, chkInsAuth)
                cmdInsertIns.Parameters.Add("P_REFERRAL_REQ_FLAG", OracleType.VarChar, 1).Value = IIf(chkInsReff = "", DBNull.Value, chkInsReff)
                cmdInsertIns.Parameters.Add("P_COUNSELING_CARRIER_FLAG", OracleType.VarChar, 1).Value = IIf(chkInsCounsCarrier = "", DBNull.Value, chkInsCounsCarrier)

                cmdInsertIns.Parameters.Add("P_CARRIER_PHONE", OracleType.VarChar, 80).Value = IIf(InsCarrPhone = "", DBNull.Value, InsCarrPhone)
                cmdInsertIns.Parameters.Add("P_STATUS_PHONE", OracleType.VarChar, 80).Value = IIf(InsStatusPhone = "", DBNull.Value, InsStatusPhone)
                cmdInsertIns.Parameters.Add("P_PRE_AUTH_PHONE", OracleType.VarChar, 80).Value = IIf(InsAuthorization = "", DBNull.Value, InsAuthorization)
                cmdInsertIns.Parameters.Add("P_STU_RELATIONSHIP_TO_INSURED", OracleType.VarChar, 10).Value = IIf(InsRel = "", DBNull.Value, InsRel)

                cmdInsertIns.Parameters.Add("P_PRIMARY_INSURED_FIRST_NAME", OracleType.VarChar, 60).Value = IIf(InsInsFirstName = "", DBNull.Value, InsInsFirstName)
                cmdInsertIns.Parameters.Add("P_PRIMARY_INSURED_NAME", OracleType.VarChar, 60).Value = IIf(InsLastName = "", DBNull.Value, InsLastName)
                cmdInsertIns.Parameters.Add("P_PRIMARY_SSN_ID", OracleType.VarChar, 20).Value = IIf(Insssn = "", DBNull.Value, Insssn)
                cmdInsertIns.Parameters.Add("P_PRIMARY_ADDRESS_1", OracleType.VarChar, 60).Value = IIf(InsAdd1 = "", DBNull.Value, InsAdd1)
                cmdInsertIns.Parameters.Add("P_PRIMARY_ADDRESS_2", OracleType.VarChar, 60).Value = IIf(InsAdd2 = "", DBNull.Value, InsAdd2)
                cmdInsertIns.Parameters.Add("P_PRIMARY_BIRTH_DATE", OracleType.DateTime).Value = IIf(InsertPrimaryDOB = "", DBNull.Value, InsertPrimaryDOB)
                cmdInsertIns.Parameters.Add("P_PRIMARY_CITY", OracleType.VarChar, 40).Value = IIf(InsPrimCity = "", DBNull.Value, InsPrimCity)
                cmdInsertIns.Parameters.Add("P_PRIMARY_STATE", OracleType.VarChar, 2).Value = IIf(InsPrimState = "", DBNull.Value, InsPrimState)
                cmdInsertIns.Parameters.Add("P_PRIMARY_ZIP", OracleType.VarChar, 10).Value = IIf(InsZipIns = "", DBNull.Value, InsZipIns)
                cmdInsertIns.Parameters.Add("P_PRIMARY_GENDER", OracleType.VarChar, 10).Value = IIf(PrimaryGender = "", DBNull.Value, PrimaryGender)
                cmdInsertIns.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = IIf(notes = "", DBNull.Value, notes)
                l_stu_ins_info_id = New OracleParameter("P_STU_INS_INFO_ID", OracleType.Number, 10)
                l_stu_ins_info_id.Direction = ParameterDirection.Output
                cmdInsertIns.Parameters.Add(l_stu_ins_info_id)

                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                l_msg.Direction = ParameterDirection.Output
                cmdInsertIns.Parameters.Add(l_msg)
                cmdInsertIns.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                If l_msg.Value <> "SUCCESS" Then
                    result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
                    Return result
                Else
                    result = "SUCCESS|" & l_stu_ins_info_id.Value
                End If


            Catch ex As Exception
                result = "ERROR|" & ex.Message.Replace("""", "'")
                Return result
            Finally
                cmdInsertIns.Dispose()
                conInsertIns.Close()
                conInsertIns.Dispose()
            End Try


        End If

        Dim l_attTypID As String = ""
        Dim l_fileName As String = ""
        Dim l_file_desc As String = ""
        Dim fileType As String = ""
        Try

            If InsFrontAttID <> "" Then
                l_attTypID = getAttTypeId("INS_FRONT")
                l_fileName = ExportAttachment(InsFrontAttID)
                l_file_desc = "INS_FRONT" & "-" & empName
            End If

            If InsFrntFileName <> "" And InsFrontAttID = "" Then
                l_fileName = "INS_FRONT" & "_" & empName(empName.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & InsFrntFileName.Split(".")(1)
                l_file_desc = "INS_FRONT" & "-" & empName
                l_attTypID = getAttTypeId("INS_FRONT")
                fileType = InsFrntFileName.Split(".")(1)

                Dim bytes As Byte() = Convert.FromBase64String(InsFrntFileBase.ToString.Split(",")(1))
                Dim fs As New FileStream(HttpContext.Current.Session("blob_dir") & "\" & l_fileName, FileMode.OpenOrCreate)
                fs.Write(bytes, 0, bytes.Length)
                fs.Close()
            End If

            If l_attTypID <> "" Then
                attachInsuranceCard(l_attTypID, l_fileName, l_file_desc, l_stu_ins_info_id.Value)
            End If

            l_attTypID = ""
            l_fileName = ""
            l_file_desc = ""
            fileType = ""

            If InsBackAttID <> "" Then
                l_attTypID = getAttTypeId("INS_BACK")
                l_fileName = ExportAttachment(InsBackAttID)
                l_file_desc = "INS_BACK" & "-" & empName
            End If

            If InsBackFileName <> "" And InsBackAttID = "" Then
                l_fileName = "INS_BACK" & "_" & empName(empName.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & InsBackFileName.Split(".")(1)
                l_file_desc = "INS_BACK" & "-" & empName
                l_attTypID = getAttTypeId("INS_BACK")
                fileType = InsBackFileName.Split(".")(1)

                ' FileCopy(InsBackFileBase, HttpContext.Current.Session("blob_dir") & "\" & l_fileName)
                Dim bytes As Byte() = Convert.FromBase64String(InsBackFileBase.ToString.Split(",")(1))
                Dim fs As New FileStream(HttpContext.Current.Session("blob_dir") & "\" & l_fileName, FileMode.OpenOrCreate)
                fs.Write(bytes, 0, bytes.Length)
                fs.Close()
            End If

            If l_attTypID <> "" Then
                attachInsuranceCard(l_attTypID, l_fileName, l_file_desc, l_stu_ins_info_id.Value)
            End If

        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
            Return result
        End Try

        If chkComplete = "Y" And nextDocScanID <> "" Then
            Dim conInsertIns As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdInsertIns As New OracleCommand

            Try
                Dim completeQuery As String = " BEGIN " &
                                                      " UPDATE nextt_doc_scans SET status='COMPLETED' WHERE nextt_doc_scan_id =:P_NEXTT_DOC_SCAN_ID; " &
                                                       " :P_MESSAGE :='SUCCESS'; " &
                                            " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'ERROR IN UPDATING STATUS IN NEXT_DOC_SCANS' || SQLERRM ; " &
                                                            " ROLLBACK; " &
                                            " END; "

                conInsertIns.Open()
                cmdInsertIns = New OracleCommand(completeQuery, conInsertIns)
                cmdInsertIns.CommandType = Data.CommandType.Text
                cmdInsertIns.Parameters.Add("P_NEXTT_DOC_SCAN_ID", OracleType.Number, 10).Value = nextDocScanID

                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                l_msg.Direction = ParameterDirection.Output
                cmdInsertIns.Parameters.Add(l_msg)
                cmdInsertIns.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                If l_msg.Value <> "SUCCESS" Then
                    result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
                End If


            Catch ex As Exception
                result = "ERROR|" & ex.Message.Replace("""", "'")
            Finally
                cmdInsertIns.Dispose()
                conInsertIns.Close()
                conInsertIns.Dispose()
            End Try

        End If


        Return result
    End Function


    ' Added by Jaiyanthi on 05-16-2016
    <WebMethod(EnableSession:=True)>
    Public Function UpdateInsuranceInfo(ByVal Employer As String, ByVal InsCategory As String,
        ByVal Policy As String, ByVal Group As String, ByVal EffDate As String, ByVal Expiration As String,
        ByVal chkAuth As String, ByVal chkReff As String, ByVal CarrPhone As String, ByVal StatusPhone As String,
        ByVal Authorization As String, ByVal EditRel As String, ByVal EditInsFirstName As String, ByVal EditLastName As String,
        ByVal Editssn As String, ByVal EditAdd1 As String, ByVal EditAdd2 As String, ByVal EditPrimaryDOB As String,
        ByVal EditPrimCity As String, ByVal EditPrimState As String, ByVal EditZip As String, ByVal StuInsInfoId As String, ByVal chkCounselling As String,
        ByVal InsFrntFileName As String, ByVal InsFrntFileBase As String, ByVal InsBackFileName As String, ByVal InsBackFileBase As String, ByVal empName As String,
        ByVal InsFrontAttID As String, ByVal InsBackAttID As String, ByVal DeleteFlag As String, ByVal payerID As String, ByVal PrimaryGender As String, ByVal chkComplete As String, ByVal nextDocScanID As String, ByVal notes As String) As String
        empName = Trim(empName)
        Dim l_sqlconnstr As New ConnString
        Dim conUpdateInsInfo As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdUpdateInsInfo As New OracleCommand
        Dim l_msg As OracleParameter

        Dim result As String = "SUCCESS"


        Try

            Dim l_UpdateQuery As String = " BEGIN " &
                                                     " /* -- Update the needed columns in Stu Ins Info */  " &
                                                     " UPDATE " &
                                                             " student_insurance_info " &
                                                     " SET " &
                                                               "   primary_employer     = :P_PRIMARY_EMPLOYER " &
                                                               " , insurance_category  = :P_INSURANCE_CATEGORY " &
                                                               " , policy_number	  = :P_POLICY_NUMBER " &
                                                               " , group_number	  = :P_GROUP_NUMBER " &
                                                               " , effective_date	  = :P_EFFECTIVE_DATE " &
                                                               " , expiration_date	  = :P_EXPIRATION_DATE " &
                                                               " , pre_auth_req_flag	  = :P_PRE_AUTH_REQ_FLAG " &
                                                               " , referral_req_flag	  = :P_REFERRAL_REQ_FLAG " &
                                                               " , counseling_carrier_flag   = :P_COUNSELING_CARRIER_FLAG " &
                                                               " , carrier_phone            = :P_CARRIER_PHONE " &
                                                               " , status_phone	  = :P_STATUS_PHONE " &
                                                               " , pre_auth_phone	  = :P_PRE_AUTH_PHONE " &
                                                               " , stu_relationship_to_insured = :P_STU_RELATIONSHIP_TO_INSURED " &
                                                               " , primary_insured_first_name = :P_PRIMARY_INSURED_FIRST_NAME " &
                                                               " , primary_insured_name = :P_PRIMARY_INSURED_NAME " &
                                                               " , primary_ssn_id   = :P_PRIMARY_SSN_ID " &
                                                               " , primary_address_1  = :P_PRIMARY_ADDRESS_1 " &
                                                               " , primary_address_2	 = :P_PRIMARY_ADDRESS_2 " &
                                                               " , primary_birth_date   = :P_PRIMARY_BIRTH_DATE " &
                                                               " , primary_city               = :P_PRIMARY_CITY  " &
                                                               " , primary_state	  = :P_PRIMARY_STATE " &
                                                               " , primary_zip      = :P_ZIP " &
                                                               " , delete_flag      = :P_DELETE_FLAG " &
                                                               " , payer_id         = :P_PAYER_ID " &
                                                               " , primary_gender	  = :P_PRIMARY_GENDER " &
                                                               " , notes              = :P_NOTES " &
                                                    " WHERE " &
                                                               " stu_ins_info_id =  :P_STU_INS_INFO_ID ; " &
                                                               " :P_MESSAGE := 'SUCCESS' ; " &
                                          " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                             " :P_MESSAGE := SQLERRM ; " &
                                                             " ROLLBACK ; " &
                                          " END ; "

            conUpdateInsInfo.Open()
            cmdUpdateInsInfo = New OracleCommand(l_UpdateQuery, conUpdateInsInfo)
            cmdUpdateInsInfo.CommandType = CommandType.Text
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_EMPLOYER", OracleType.VarChar, 60).Value = IIf(Employer = "", DBNull.Value, Employer)
            cmdUpdateInsInfo.Parameters.Add("P_INSURANCE_CATEGORY", OracleType.VarChar, 10).Value = IIf(InsCategory = "", DBNull.Value, InsCategory)
            cmdUpdateInsInfo.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = IIf(Policy = "", DBNull.Value, Policy)
            cmdUpdateInsInfo.Parameters.Add("P_GROUP_NUMBER", OracleType.VarChar, 30).Value = IIf(Group = "", DBNull.Value, Group)
            cmdUpdateInsInfo.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(EffDate = "", DBNull.Value, EffDate)
            cmdUpdateInsInfo.Parameters.Add("P_EXPIRATION_DATE", OracleType.DateTime).Value = IIf(Expiration = "", DBNull.Value, Expiration)
            cmdUpdateInsInfo.Parameters.Add("P_PRE_AUTH_REQ_FLAG", OracleType.VarChar, 1).Value = IIf(chkAuth = "", DBNull.Value, chkAuth)
            cmdUpdateInsInfo.Parameters.Add("P_REFERRAL_REQ_FLAG", OracleType.VarChar, 1).Value = IIf(chkReff = "", DBNull.Value, chkReff)
            cmdUpdateInsInfo.Parameters.Add("P_CARRIER_PHONE", OracleType.VarChar, 80).Value = IIf(CarrPhone = "", DBNull.Value, CarrPhone)
            cmdUpdateInsInfo.Parameters.Add("P_STATUS_PHONE", OracleType.VarChar, 80).Value = IIf(StatusPhone = "", DBNull.Value, StatusPhone)
            cmdUpdateInsInfo.Parameters.Add("P_PRE_AUTH_PHONE", OracleType.VarChar, 80).Value = IIf(Authorization = "", DBNull.Value, Authorization)
            cmdUpdateInsInfo.Parameters.Add("P_STU_RELATIONSHIP_TO_INSURED", OracleType.VarChar, 10).Value = IIf(EditRel = "", DBNull.Value, EditRel)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_INSURED_FIRST_NAME", OracleType.VarChar, 60).Value = IIf(EditInsFirstName = "", DBNull.Value, EditInsFirstName)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_INSURED_NAME", OracleType.VarChar, 60).Value = IIf(EditLastName = "", DBNull.Value, EditLastName)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_SSN_ID", OracleType.VarChar, 20).Value = IIf(Editssn = "", DBNull.Value, Editssn)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_ADDRESS_1", OracleType.VarChar, 60).Value = IIf(EditAdd1 = "", DBNull.Value, EditAdd1)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_ADDRESS_2", OracleType.VarChar, 60).Value = IIf(EditAdd2 = "", DBNull.Value, EditAdd2)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_BIRTH_DATE", OracleType.DateTime).Value = IIf(EditPrimaryDOB = "", DBNull.Value, EditPrimaryDOB)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_CITY", OracleType.VarChar, 40).Value = IIf(EditPrimCity = "", DBNull.Value, EditPrimCity)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_STATE", OracleType.VarChar, 2).Value = IIf(EditPrimState = "", DBNull.Value, EditPrimState)
            cmdUpdateInsInfo.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = IIf(EditZip = "", DBNull.Value, EditZip)
            cmdUpdateInsInfo.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = IIf(StuInsInfoId = "", DBNull.Value, StuInsInfoId)
            cmdUpdateInsInfo.Parameters.Add("P_COUNSELING_CARRIER_FLAG", OracleType.VarChar, 1).Value = IIf(chkCounselling = "", DBNull.Value, chkCounselling)
            cmdUpdateInsInfo.Parameters.Add("P_DELETE_FLAG", OracleType.VarChar, 1).Value = IIf(DeleteFlag = "", DBNull.Value, DeleteFlag)
            cmdUpdateInsInfo.Parameters.Add("P_PAYER_ID", OracleType.VarChar, 20).Value = IIf(payerID = "", DBNull.Value, payerID)
            cmdUpdateInsInfo.Parameters.Add("P_PRIMARY_GENDER", OracleType.VarChar, 1).Value = IIf(PrimaryGender = "", DBNull.Value, PrimaryGender)
            cmdUpdateInsInfo.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = IIf(notes = "", DBNull.Value, notes)

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_msg.Direction = ParameterDirection.Output
            cmdUpdateInsInfo.Parameters.Add(l_msg)
            cmdUpdateInsInfo.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()


            Dim l_attTypID As String = ""
            Dim l_fileName As String = ""
            Dim l_file_desc As String = ""
            Dim fileType As String = ""

            If InsFrontAttID <> "" Then
                l_attTypID = getAttTypeId("INS_FRONT")
                l_fileName = ExportAttachment(InsFrontAttID)
                l_file_desc = "INS_FRONT" & "-" & empName
            End If

            If InsFrntFileName <> "" And InsFrontAttID = "" Then
                l_fileName = "INS_FRONT" & "_" & empName(empName.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & InsFrntFileName.Split(".")(1)
                l_file_desc = "INS_FRONT" & "-" & empName
                l_attTypID = getAttTypeId("INS_FRONT")
                fileType = InsFrntFileName.Split(".")(1)

                ' FileCopy(InsFrntFileBase, HttpContext.Current.Session("blob_dir") & "\" & l_fileName)
                Dim bytes As Byte() = Convert.FromBase64String(InsFrntFileBase.ToString.Split(",")(1))
                Dim fs As New FileStream(HttpContext.Current.Session("blob_dir") & "\" & l_fileName, FileMode.OpenOrCreate)
                fs.Write(bytes, 0, bytes.Length)
                fs.Close()
            End If

            If l_attTypID <> "" Then
                UpdateInsuranceCard(l_attTypID, l_fileName, l_file_desc, StuInsInfoId)
            End If

            l_attTypID = ""
            l_fileName = ""
            l_file_desc = ""
            fileType = ""

            If InsBackAttID <> "" Then
                l_attTypID = getAttTypeId("INS_BACK")
                l_fileName = ExportAttachment(InsBackAttID)
                l_file_desc = "INS_BACK" & "-" & empName
            End If

            If InsBackFileName <> "" And InsBackAttID = "" Then
                l_fileName = "INS_BACK" & "_" & empName(empName.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & InsBackFileName.Split(".")(1)
                l_file_desc = "INS_BACK" & "-" & empName
                l_attTypID = getAttTypeId("INS_BACK")
                fileType = InsBackFileName.Split(".")(1)

                ' FileCopy(InsBackFileBase, HttpContext.Current.Session("blob_dir") & "\" & l_fileName)
                Dim bytes As Byte() = Convert.FromBase64String(InsBackFileBase.ToString.Split(",")(1))
                Dim fs As New FileStream(HttpContext.Current.Session("blob_dir") & "\" & l_fileName, FileMode.OpenOrCreate)
                fs.Write(bytes, 0, bytes.Length)
                fs.Close()
            End If

            If l_attTypID <> "" Then
                UpdateInsuranceCard(l_attTypID, l_fileName, l_file_desc, StuInsInfoId)
            End If

            If l_msg.Value <> "SUCCESS" Then
                result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
                Return result
            End If
        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
            Return result
        Finally
            cmdUpdateInsInfo.Dispose()
            conUpdateInsInfo.Close()
            conUpdateInsInfo.Dispose()
        End Try

        If chkComplete = "Y" And nextDocScanID <> "" Then
            Dim conNextInfo As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdNextInfo As New OracleCommand

            Try
                Dim completeQuery As String = " BEGIN " &
                                                      " UPDATE nextt_doc_scans SET status='COMPLETED' WHERE nextt_doc_scan_id =:P_NEXTT_DOC_SCAN_ID; " &
                                                       " :P_MESSAGE :='SUCCESS'; " &
                                            " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'ERROR IN UPDATING STATUS IN NEXT_DOC_SCANS : ' || SQLERRM ; " &
                                                            " ROLLBACK; " &
                                            " END; "

                conNextInfo.Open()
                cmdNextInfo = New OracleCommand(completeQuery, conNextInfo)
                cmdNextInfo.CommandType = Data.CommandType.Text
                cmdNextInfo.Parameters.Add("P_NEXTT_DOC_SCAN_ID", OracleType.Number, 10).Value = nextDocScanID

                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                l_msg.Direction = ParameterDirection.Output
                cmdNextInfo.Parameters.Add(l_msg)
                cmdNextInfo.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                If l_msg.Value <> "SUCCESS" Then
                    result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
                End If

            Catch ex As Exception
                result = "ERROR|" & ex.Message.Replace("""", "'")
            Finally
                cmdNextInfo.Dispose()
                conNextInfo.Close()
                conNextInfo.Dispose()
            End Try

        End If

        Return result
    End Function

    ' Added by Jaiyanthi on 06-23-2016
    <WebMethod(EnableSession:=True)>
    Public Function getBillThroughAmd(ByVal p_grp_id As Integer) As String
        Dim conBillAmd As New OracleConnection
        Dim cmdBillAmd As New OracleCommand
        Dim dtBillThroughAmd As New Data.DataTable
        Dim returnValue As String
        Try
            conBillAmd.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            conBillAmd.Open()
            Dim sQuery As String = "  SELECT " &
                                                     "  BILL_THROUGH_AMD_FLAG " &
                                               " FROM " &
                                                      " group_amd_billing_info " &
                                                " WHERE GRP_ID = " & p_grp_id

            cmdBillAmd = New OracleCommand(sQuery, conBillAmd)
            returnValue = cmdBillAmd.ExecuteScalar()

        Catch ex As Exception
            returnValue = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            If CBool(conBillAmd.State) Then
                cmdBillAmd.Dispose()
                conBillAmd.Close()
            End If
        End Try

        Return returnValue

    End Function

    ' Added by Jaiyanthi on 06-23-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetEnabledAMDBilling(ByVal p_grp_id As Integer) As String
        Dim conBillMethod As New OracleConnection
        Dim cmdBillMethod As New OracleCommand
        Dim dtBillThroughAmd As New Data.DataTable
        Dim returnValue As String
        Try
            conBillMethod.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            conBillMethod.Open()
            Dim sQuery As String = "SELECT ads_pkg.amd_billing_enabled(" & p_grp_id & ") FROM dual "

            cmdBillMethod = New OracleCommand(sQuery, conBillMethod)
            returnValue = cmdBillMethod.ExecuteScalar()

        Catch ex As Exception
            returnValue = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            If CBool(conBillMethod.State) Then
                cmdBillMethod.Dispose()
                conBillMethod.Close()
            End If
        End Try

        Return returnValue

    End Function

    ' Added by Jaiyanthi on 06-23-2016
    <WebMethod(EnableSession:=True)>
    Public Function DeleteInsurance(ByVal flag As String, ByVal prtbinscar As String, ByVal ppolicyn As String, ByVal rdpPdob As String, ByVal pexpd As String, ByVal pssn_n As String, ByVal prtbprimaryinsn As String, ByVal prtbpempr As String, ByVal pcomb As String, ByVal pgrpno As String, ByVal pchb1_text As String, ByVal pchb2_text As String, ByVal pchb3_text As String, ByVal STU_INS_INFO_ID As String, ByVal pAddr1 As String, ByVal pAddr2 As String, ByVal pCity As String, ByVal pState As String, ByVal pZip As String, ByVal insCarID As String, ByVal pryaddr1 As String, ByVal pryaddr2 As String, ByVal pryCity As String, ByVal pryState As String, ByVal pryzip As String, ByVal prystuRel As String, ByVal amdExtLookupId As String, ByVal counselCarrier As String, ByVal inseffdate As String, ByVal subsFName As String, ByVal gender As String, ByVal Carrierph As String, ByVal copay As String, ByVal coinsurance As String, ByVal deductible As String, ByVal hfPMInsCarId As String, ByVal StatusPhone As String, ByVal PreAuth As String, ByVal PreAuthReq As String, ByVal RefReqFlag As String) As String
        Dim conDeleteIns As New OracleConnection
        Dim cmdDeleteIns As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim stuInsInfoId As OracleParameter
        Dim result As String = "SUCCESS"

        Try
            conDeleteIns.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            conDeleteIns.Open()

            cmdDeleteIns = New OracleCommand("ADS_PKG.PORTAL_ADD_INS_INFO", conDeleteIns)
            cmdDeleteIns.CommandType = Data.CommandType.StoredProcedure
            cmdDeleteIns.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = ppolicyn
            If rdpPdob = "" Then
                cmdDeleteIns.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmdDeleteIns.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = ""
            End If
            If pexpd = "" Then
                cmdDeleteIns.Parameters.Add("P_EXP_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmdDeleteIns.Parameters.Add("P_EXP_DATE", OracleType.DateTime).Value = ""
            End If
            cmdDeleteIns.Parameters.Add("P_INSURANCE_CATEGORY", OracleType.VarChar, 10).Value = pcomb
            cmdDeleteIns.Parameters.Add("P_INSURANCE_CARRIER", OracleType.VarChar, 60).Value = prtbinscar
            cmdDeleteIns.Parameters.Add("P_EMPLOYER", OracleType.VarChar, 60).Value = prtbpempr
            cmdDeleteIns.Parameters.Add("P_GROUP_NUMBER", OracleType.VarChar, 30).Value = pgrpno
            cmdDeleteIns.Parameters.Add("P_INSURED_NAME", OracleType.VarChar, 60).Value = prtbprimaryinsn
            cmdDeleteIns.Parameters.Add("P_SSN_ID", OracleType.VarChar, 20).Value = pssn_n
            cmdDeleteIns.Parameters.Add("P_STU_ID", OracleType.VarChar, 10).Value = ""
            cmdDeleteIns.Parameters.Add("P_INS_CARD", OracleType.VarChar, 1).Value = pchb1_text
            cmdDeleteIns.Parameters.Add("P_HIPAA_RELEASE", OracleType.VarChar, 1).Value = pchb2_text
            cmdDeleteIns.Parameters.Add("P_MED_SIGNED", OracleType.VarChar, 1).Value = pchb3_text
            cmdDeleteIns.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            cmdDeleteIns.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = flag
            cmdDeleteIns.Parameters.Add("P_INS_CAR_ID", OracleType.VarChar, 10).Value = insCarID
            cmdDeleteIns.Parameters.Add("P_PM_INS_CAR_ID", OracleType.VarChar, 10).Value = hfPMInsCarId
            cmdDeleteIns.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = pAddr1
            cmdDeleteIns.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = pAddr2
            cmdDeleteIns.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = pCity
            cmdDeleteIns.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = pState
            cmdDeleteIns.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = pZip
            cmdDeleteIns.Parameters.Add("P_STU_RELATIONSHIP_TO_INSURED", OracleType.VarChar, 240).Value = prystuRel
            cmdDeleteIns.Parameters.Add("P_PRIMARY_ADDRESS_1", OracleType.VarChar, 60).Value = pryaddr1
            cmdDeleteIns.Parameters.Add("P_PRIMARY_ADDRESS_2", OracleType.VarChar, 60).Value = pryaddr2
            cmdDeleteIns.Parameters.Add("P_PRIMARY_CITY", OracleType.VarChar, 40).Value = pryCity
            cmdDeleteIns.Parameters.Add("P_PRIMARY_STATE", OracleType.VarChar, 2).Value = pryState
            cmdDeleteIns.Parameters.Add("P_PRIMARY_ZIP", OracleType.VarChar, 10).Value = pryzip
            cmdDeleteIns.Parameters.Add("P_AMD_EXT_CAR_LOOK_ID", OracleType.VarChar, 10).Value = amdExtLookupId
            cmdDeleteIns.Parameters.Add("P_COUNSELING_CARRIER_FLAG", OracleType.VarChar, 1).Value = counselCarrier
            cmdDeleteIns.Parameters.Add("P_PRIMARY_INSURED_FIRST_NAME", OracleType.VarChar, 60).Value = subsFName
            If inseffdate = "" Then
                cmdDeleteIns.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmdDeleteIns.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(inseffdate)
            End If
            cmdDeleteIns.Parameters.Add("P_PRIMARY_GENDER", OracleType.VarChar, 1).Value = gender
            cmdDeleteIns.Parameters.Add("P_CARRIER_PHONE", OracleType.VarChar, 80).Value = Carrierph
            cmdDeleteIns.Parameters.Add("P_CO_PAY", OracleType.VarChar, 30).Value = copay
            cmdDeleteIns.Parameters.Add("P_CO_INSURANCE", OracleType.VarChar, 30).Value = coinsurance
            cmdDeleteIns.Parameters.Add("P_DEDUCTIBLE", OracleType.VarChar, 30).Value = deductible

            cmdDeleteIns.Parameters.Add("P_STATUS_PHONE", OracleType.VarChar, 80).Value = StatusPhone
            cmdDeleteIns.Parameters.Add("P_PRE_AUTH_PHONE", OracleType.VarChar, 80).Value = PreAuth
            cmdDeleteIns.Parameters.Add("P_PRE_AUTH_REQ_FLAG", OracleType.VarChar, 1).Value = PreAuthReq
            cmdDeleteIns.Parameters.Add("P_REFERRAL_REQ_FLAG", OracleType.VarChar, 1).Value = RefReqFlag

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output

            stuInsInfoId = New OracleParameter("P_STU_INS_INFO_ID", OracleType.Char, 20)
            stuInsInfoId.Direction = Data.ParameterDirection.InputOutput
            stuInsInfoId.Value = STU_INS_INFO_ID
            cmdDeleteIns.Parameters.Add(stuInsInfoId)
            cmdDeleteIns.Parameters.Add(ErrMsg)

            cmdDeleteIns.ExecuteNonQuery()
            cmdDeleteIns.Dispose()
            conDeleteIns.Close()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            stuInsInfoId.Value = stuInsInfoId.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "CLAIM_EXISTS" Then
                    result = "ERROR|CLAIM_EXISTS"
                ElseIf ErrMsg.Value = "VOI_EXISTS" Then
                    result = "ERROR|Verification History record found. Can not be deleted" 'Jaiyanthi added on 31-Aug-2016
                Else
                    result = "ERROR|" & ErrMsg.Value.ToString.Replace("""", "'")
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" & ErrMsg.Value.ToString.Replace("""", "'")

        Finally
            '   Checking with connection. If it is open the close the connection.
            If CBool(conDeleteIns.State) Then
                cmdDeleteIns.Dispose()
                conDeleteIns.Close()

            End If
        End Try
        Return result
    End Function

    '' Added by Prasanna on 06-27-2016
    <WebMethod(EnableSession:=True)>
    Public Function UpdateInsuranceCard(ByVal attTypeId As String, ByVal fileName As String, ByVal desc As String, ByVal stuInsInfoId As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Try

            con.Open()
            'Call Oracle Store Procedure to import Attachments
            cmd = New OracleCommand("ATT_PKG.UPDATE_ATTACHMENT", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = attTypeId
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stuInsInfoId
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            Throw ex
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Function

    '' Added by Prasanna on 06-27-2016
    <WebMethod(EnableSession:=True)>
    Public Function getAttTypeId(ByVal typCode As String) As String
        Dim attachQuery As String
        Dim l_att_typ_id As String = ""
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            con.Open()
            attachQuery = "SELECT " &
                                " att_typ_id " &
                           " FROM " &
                                " attachment_types " &
                           "WHERE " &
                                " att_typ_code = '" & typCode & "' "

            cmd = New OracleCommand(attachQuery, con)
            Dim dr As OracleDataReader
            dr = cmd.ExecuteReader()
            If dr.HasRows Then
                While dr.Read
                    l_att_typ_id = dr(0).ToString
                End While
                dr.Close()
            End If

        Catch ex As Exception
            Throw ex
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_att_typ_id
    End Function

    '' Added by Prasanna on 06-27-2016
    <WebMethod(EnableSession:=True)>
    Public Function DeleteInsuranceAttachment(ByVal stuInsInfoID As String, ByVal attType As String) As String
        Dim retMsg As String = "SUCCESS"
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_errMsg As OracleParameter
        Try

            Dim l_query As String = " DECLARE " &
                   " l_att_id NUMBER ; " &
                  " BEGIN " &
                   " BEGIN " &
                    " SELECT  " &
                     " att_id " &
                    " INTO " &
                     " l_att_id  " &
                    " FROM " &
                     " attachments " &
                    " WHERE " &
                     " stu_ins_info_id = :P_STU_INS_INFO_ID  " &
                     " AND att_typ_id = :P_ATT_TYP_ID ; " &
                   " EXCEPTION " &
                    " WHEN NO_DATA_FOUND THEN " &
                     " l_att_id := NULL ; " &
                   " END ;" &
                   " IF l_att_id IS NOT NULL THEN " &
                    " att_pkg.delete_attachment(l_att_id, :P_MESSAGE) ; " &
                " ELSE" &
                    " :P_MESSAGE := 'ATT ID IS NULL FOR STU : ' || :P_STU_INS_INFO_ID || '  AND TYPE : ' || :P_ATT_TYP_ID   ;" &
                   " END IF ;" &
                                    " EXCEPTION " &
                   " WHEN OTHERS THEN " &
                    " :P_MESSAGE := 'ERROR IN DELETING ATTACHMENT : ' || SQLERRM ; " &
                    " ROLLBACK ;  " &
                  " END ;"
            con.Open()
            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stuInsInfoID
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = getAttTypeId(attType)


            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_errMsg)

            cmd.ExecuteNonQuery()
            l_errMsg.Value = l_errMsg.Value.ToString().Trim()
            If l_errMsg.Value <> "SUCCESS" Then
                retMsg = "ERROR|" & l_errMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            retMsg = "ERROR|" & ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function

    '' Added by Prasanna on 06-28-2016
    <WebMethod(EnableSession:=True)>
    Public Function attachInsuranceCard(ByVal attTypeId As String, ByVal fileName As String, ByVal desc As String, ByVal stuInsInfoId As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            con.Open()
            'Call Oracle Store Procedure to import Attachments
            cmd = New OracleCommand("att_pkg.import_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = attTypeId
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stuInsInfoId
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            Throw ex
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Function

    '' Added by Prasanna on 06-28-2016
    <WebMethod(EnableSession:=True)>
    Public Function ExportAttachment(ByVal att_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_fileName As String = ""
        Dim Report_file_name As OracleParameter
        Try
            'Open Database Connecton
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)

            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()
            l_fileName = Report_file_name.Value
        Catch ex As Exception
            Throw ex
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        Return l_fileName
    End Function

    '' Added by Kumar on 05-27-2016
    Public Class StuInsInfo
        Private _stu_ins_info_id As String
        Private _stu_id As String

        Private _primary_insured_name As String
        Private _primary_insured_first_name As String
        Private _stu_relationship_to_insured As String
        Private _insurance_carrier As String
        Private _ins_car_id As String
        Private _pm_ins_car_id As String
        Private _carrier_name As String
        Private _vivature_payer_desc As String
        Private _payer_id As String
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String


        Private _siaddress_1 As String
        Private _siaddress_2 As String
        Private _sicity As String
        Private _sistate As String
        Private _sizip As String

        ''Private _ins_car_zip As String
        ''Private _pm_ins_car_zip As String
        Private _amd_ext_car_look_id As String
        Private _insurance_category As String
        Private _policy_number As String
        Private _primary_employer As String
        Private _group_number As String
        Private _effective_date As String
        Private _expiration_date As String
        Private _counseling_carrier_flag As Boolean
        Private _pre_auth_req_flag As Boolean
        Private _referral_req_flag As Boolean
        Private _carrier_phone As String
        Private _status_phone As String
        Private _pre_auth_phone As String
        Private _primary_birth_date As String
        Private _primary_address_1 As String
        Private _primary_address_2 As String
        Private _primary_city As String
        Private _primary_state As String
        Private _primary_zip As String
        Private _primaryGender As String
        Private _primary_ssn_id As String
        Private _delete_flag As String
        Private _regnizedByCarrier As String
        Private _InsFrntAttID, _InsBackAttID As String
        Private _notes As String
        Private _err_msg As String


        Public Property si_address_1() As String
            Get
                Return Me._siaddress_1
            End Get
            Set(value As String)
                If Me._siaddress_1 <> value Then
                    Me._siaddress_1 = value
                End If
            End Set
        End Property

        Public Property si_address_2() As String
            Get
                Return Me._siaddress_2
            End Get
            Set(value As String)
                If Me._siaddress_2 <> value Then
                    Me._siaddress_2 = value
                End If
            End Set
        End Property

        Public Property si_city() As String
            Get
                Return Me._sicity
            End Get
            Set(value As String)
                If Me._sicity <> value Then
                    Me._sicity = value
                End If
            End Set
        End Property

        Public Property si_state() As String
            Get
                Return Me._sistate
            End Get
            Set(value As String)
                If Me._sistate <> value Then
                    Me._sistate = value
                End If
            End Set
        End Property

        Public Property si_zip() As String
            Get
                Return Me._sizip
            End Get
            Set(value As String)
                If Me._sizip <> value Then
                    Me._sizip = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._stu_id
            End Get
            Set(value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property

        Public Property stu_ins_info_id() As String
            Get
                Return Me._stu_ins_info_id
            End Get
            Set(value As String)
                If Me._stu_ins_info_id <> value Then
                    Me._stu_ins_info_id = value
                End If
            End Set
        End Property

        Public Property primary_insured_name() As String
            Get
                Return Me._primary_insured_name
            End Get
            Set(value As String)
                If Me._primary_insured_name <> value Then
                    Me._primary_insured_name = value
                End If
            End Set
        End Property

        Public Property primary_insured_first_name() As String
            Get
                Return Me._primary_insured_first_name
            End Get
            Set(value As String)
                If Me._primary_insured_first_name <> value Then
                    Me._primary_insured_first_name = value
                End If
            End Set
        End Property

        Public Property stu_relationship_to_insured() As String
            Get
                Return Me._stu_relationship_to_insured
            End Get
            Set(value As String)
                If Me._stu_relationship_to_insured <> value Then
                    Me._stu_relationship_to_insured = value
                End If
            End Set
        End Property

        Public Property insurance_carrier() As String
            Get
                Return Me._insurance_carrier
            End Get
            Set(value As String)
                If Me._insurance_carrier <> value Then
                    Me._insurance_carrier = value
                End If
            End Set
        End Property

        Public Property ins_car_id() As String
            Get
                Return Me._ins_car_id
            End Get
            Set(value As String)
                If Me._ins_car_id <> value Then
                    Me._ins_car_id = value
                End If
            End Set
        End Property

        Public Property pm_ins_car_id() As String
            Get
                Return Me._pm_ins_car_id
            End Get
            Set(value As String)
                If Me._pm_ins_car_id <> value Then
                    Me._pm_ins_car_id = value
                End If
            End Set
        End Property

        Public Property carrier_name() As String
            Get
                Return Me._carrier_name
            End Get
            Set(value As String)
                If Me._carrier_name <> value Then
                    Me._carrier_name = value
                End If
            End Set
        End Property

        Public Property vivature_payer_desc() As String
            Get
                Return Me._vivature_payer_desc
            End Get
            Set(value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
                End If
            End Set
        End Property

        Public Property payer_id() As String
            Get
                Return Me._payer_id
            End Get
            Set(value As String)
                If Me._payer_id <> value Then
                    Me._payer_id = value
                End If
            End Set
        End Property

        Public Property address_1() As String
            Get
                Return Me._address_1
            End Get
            Set(value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property


        Public Property address_2() As String
            Get
                Return Me._address_2
            End Get
            Set(value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property

        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property


        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property



        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property



        Public Property amd_ext_car_look_id() As String
            Get
                Return Me._amd_ext_car_look_id
            End Get
            Set(value As String)
                If Me._amd_ext_car_look_id <> value Then
                    Me._amd_ext_car_look_id = value
                End If
            End Set
        End Property

        Public Property insurance_category() As String
            Get
                Return Me._insurance_category
            End Get
            Set(value As String)
                If Me._insurance_category <> value Then
                    Me._insurance_category = value
                End If
            End Set
        End Property

        Public Property policy_number() As String
            Get
                Return Me._policy_number
            End Get
            Set(value As String)
                If Me._policy_number <> value Then
                    Me._policy_number = value
                End If
            End Set
        End Property

        Public Property primary_employer() As String
            Get
                Return Me._primary_employer
            End Get
            Set(value As String)
                If Me._primary_employer <> value Then
                    Me._primary_employer = value
                End If
            End Set
        End Property

        Public Property group_number() As String
            Get
                Return Me._group_number
            End Get
            Set(value As String)
                If Me._group_number <> value Then
                    Me._group_number = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property expiration_date() As String
            Get
                Return Me._expiration_date
            End Get
            Set(value As String)
                If Me._expiration_date <> value Then
                    Me._expiration_date = value
                End If
            End Set
        End Property

        Public Property counseling_carrier_flag() As Boolean
            Get
                Return Me._counseling_carrier_flag
            End Get
            Set(value As Boolean)
                If Me._counseling_carrier_flag <> value Then
                    Me._counseling_carrier_flag = value
                End If
            End Set
        End Property

        Public Property pre_auth_req_flag() As Boolean
            Get
                Return Me._pre_auth_req_flag
            End Get
            Set(value As Boolean)
                If Me._pre_auth_req_flag <> value Then
                    Me._pre_auth_req_flag = value
                End If
            End Set
        End Property

        Public Property referral_req_flag() As Boolean
            Get
                Return Me._referral_req_flag
            End Get
            Set(value As Boolean)
                If Me._referral_req_flag <> value Then
                    Me._referral_req_flag = value
                End If
            End Set
        End Property

        Public Property carrier_phone() As String
            Get
                Return Me._carrier_phone
            End Get
            Set(value As String)
                If Me._carrier_phone <> value Then
                    Me._carrier_phone = value
                End If
            End Set
        End Property

        Public Property status_phone() As String
            Get
                Return Me._status_phone
            End Get
            Set(value As String)
                If Me._status_phone <> value Then
                    Me._status_phone = value
                End If
            End Set
        End Property

        Public Property pre_auth_phone() As String
            Get
                Return Me._pre_auth_phone
            End Get
            Set(value As String)
                If Me._pre_auth_phone <> value Then
                    Me._pre_auth_phone = value
                End If
            End Set
        End Property

        Public Property primary_birth_date() As String
            Get
                Return Me._primary_birth_date
            End Get
            Set(value As String)
                If Me._primary_birth_date <> value Then
                    Me._primary_birth_date = value
                End If
            End Set
        End Property

        Public Property primary_address_1() As String
            Get
                Return Me._primary_address_1
            End Get
            Set(value As String)
                If Me._primary_address_1 <> value Then
                    Me._primary_address_1 = value
                End If
            End Set
        End Property

        Public Property primary_address_2() As String
            Get
                Return Me._primary_address_2
            End Get
            Set(value As String)
                If Me._primary_address_2 <> value Then
                    Me._primary_address_2 = value
                End If
            End Set
        End Property

        Public Property primary_city() As String
            Get
                Return Me._primary_city
            End Get
            Set(value As String)
                If Me._primary_city <> value Then
                    Me._primary_city = value
                End If
            End Set
        End Property

        Public Property primary_state() As String
            Get
                Return Me._primary_state
            End Get
            Set(value As String)
                If Me._primary_state <> value Then
                    Me._primary_state = value
                End If
            End Set
        End Property

        Public Property primary_zip() As String
            Get
                Return Me._primary_zip
            End Get
            Set(value As String)
                If Me._primary_zip <> value Then
                    Me._primary_zip = value
                End If
            End Set
        End Property
        Public Property primary_gender() As String
            Get
                Return Me._primaryGender
            End Get
            Set(value As String)
                If Me._primaryGender <> value Then
                    Me._primaryGender = value
                End If
            End Set
        End Property
        Public Property primary_ssn_id() As String
            Get
                Return Me._primary_ssn_id
            End Get
            Set(value As String)
                If Me._primary_ssn_id <> value Then
                    Me._primary_ssn_id = value
                End If
            End Set
        End Property


        Public Property FrontAttID() As String
            Get
                Return Me._InsFrntAttID
            End Get
            Set(value As String)
                If Me._InsFrntAttID <> value Then
                    Me._InsFrntAttID = value
                End If
            End Set
        End Property

        Public Property BackAttID() As String
            Get
                Return Me._InsBackAttID
            End Get
            Set(value As String)
                If Me._InsBackAttID <> value Then
                    Me._InsBackAttID = value
                End If
            End Set
        End Property

        Public Property delete_flag() As String
            Get
                Return Me._delete_flag
            End Get
            Set(value As String)
                If Me._delete_flag <> value Then
                    Me._delete_flag = value
                End If
            End Set
        End Property
        Public Property recognized_by_carrier() As String
            Get
                Return Me._regnizedByCarrier
            End Get
            Set(value As String)
                If Me._regnizedByCarrier <> value Then
                    Me._regnizedByCarrier = value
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
        Public Property err_msg() As String
            Get
                Return Me._err_msg
            End Get
            Set(value As String)
                If Me._err_msg <> value Then
                    Me._err_msg = value
                End If
            End Set
        End Property
    End Class

    ' Added by Jaiyanthi on 06-23-2016
    Public Class imgDetailsList
        Private _description, _ErrMsg, _fileName, _DownloadDate As String
        Private _att_id, _edi_ext_img_id, _student_id As Integer
        Public Property att_id() As Integer
            Get
                Return Me._att_id
            End Get
            Set(ByVal value As Integer)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property
        Public Property student_id() As Integer
            Get
                Return Me._student_id
            End Get
            Set(ByVal value As Integer)
                If Me._student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property
        Public Property edi_ext_img_id() As Integer
            Get
                Return Me._edi_ext_img_id
            End Get
            Set(ByVal value As Integer)
                If Me._edi_ext_img_id <> value Then
                    Me._edi_ext_img_id = value
                End If
            End Set
        End Property
        Public Property file_name() As String
            Get
                Return Me._fileName
            End Get
            Set(ByVal value As String)
                If Me._fileName <> value Then
                    Me._fileName = value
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
        Public Property DownloadDate() As String
            Get
                Return Me._DownloadDate
            End Get
            Set(value As String)
                If Me._DownloadDate <> value Then
                    Me._DownloadDate = value
                End If
            End Set
        End Property
    End Class

    ' Added by Jaiyanthi on 08-29-2016
    <WebMethod(EnableSession:=True)>
    Public Function updateFlippedImages(ByVal NextDocScnId As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim conNexttDocScan As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdNexttDocScan As New OracleCommand
        Dim l_msg As OracleParameter
        Dim result As String = "SUCCESS"
        If NextDocScnId <> "" Then
            Try
                Dim query As String = " DECLARE " &
                                                 " l_front_image	CLOB ; " &
                                                 " l_back_image	CLOB ; " &
                                            " BEGIN " &
                                                 " SELECT front_image, back_image INTO l_front_image, l_back_image FROM nextt_doc_scans WHERE nextt_doc_scan_id = :P_NEXTT_DOC_SCAN_ID ; " &
                                                 " /* 	-- Flipping the images */  " &
                                                 " UPDATE nextt_doc_scans SET front_image = l_back_image, back_image = l_front_image WHERE nextt_doc_scan_id = :P_NEXTT_DOC_SCAN_ID ; " &
                                                 " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                 " WHEN OTHERS THEN " &
                                                      " :P_MESSAGE := SQLERRM ; " &
                                                      " ROLLBACK ; " &
                                            " END ; "

                conNexttDocScan.Open()
                cmdNexttDocScan = New OracleCommand(query, conNexttDocScan)
                cmdNexttDocScan.CommandType = CommandType.Text
                cmdNexttDocScan.Parameters.Add("P_NEXTT_DOC_SCAN_ID", OracleType.Number, 10).Value = NextDocScnId

                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                l_msg.Direction = ParameterDirection.Output
                cmdNexttDocScan.Parameters.Add(l_msg)
                cmdNexttDocScan.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                If l_msg.Value <> "SUCCESS" Then
                    result = "ERROR|" & l_msg.Value.ToString.Replace("""", "'")
                End If

            Catch ex As Exception
                result = "ERROR|" & ex.Message.Replace("""", "'")
            Finally
                cmdNexttDocScan.Dispose()
                conNexttDocScan.Close()
                conNexttDocScan.Dispose()
            End Try
        End If
        Return result
    End Function

    '' ----------------------------------- Added by Kumar, Jaiyanthi and Prasanna For ucInsuranceInfoClient user control - End --------------------------------

    '' Malathy Added for Getting Attachment Image From Attachment - 06-Oct-2016 
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentImage(ByVal att_id As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim pMessage, Report_file_name As New OracleParameter
        Dim l_Result As String = ""
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        If att_id <> "" Then
            Try
                con.Open()
                'Call Oracle Store Procedure to retrieve attachments
                cmd = New OracleCommand("att_pkg.export_attachment", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                'Set the INPUT and OUTPUT Parameters
                cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
                Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
                Report_file_name.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(Report_file_name)
                cmd.ExecuteNonQuery()
                Report_file_name.Value = Report_file_name.Value.ToString().Trim()
                If Report_file_name.Value.ToString() <> "" Then
                    l_Result = String.Format("{0}|{1}", "SUCCESS", Report_file_name.Value.ToString())
                End If

            Catch ex As Exception
                l_Result = String.Format("{0}|{1}", ex.Message.ToString.Replace("""", "'"), Server.MapPath("EmptyFile.txt"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return l_Result

    End Function

    '' Malathy Added for Getting EDI Image From Attachment - 06-Oct-2016 
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentEDIImage(ByVal clmHdrID As String, ByVal report_type As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim pMessage, pFileName As New OracleParameter
        Dim l_Result As String = ""
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        If clmHdrID <> "" Then
            Try
                Dim sQuery As String = " DECLARE " &
                                              " 	l_orig_clm_hdr_id	NUMBER 	:= NULL ; " &
                                              " 	l_frm_type 	VARCHAR2 (10) ;  " &
                                              " 	l_msg 	VARCHAR2 (4000) ; " &
                                              " 	l_report_name 	VARCHAR2 (60) ; " &
                                              " 	l_edi_clm_hdr_id	NUMBER ; " &
                                              "     l_file_name VARCHAR(100) ; " &
                                          " BEGIN " &
                                              " 	/* Check if the Claim EDI Source for the CLM_HDR_ID */ " &
                                              " 	IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " &
                                              " 		l_edi_clm_hdr_id := :P_CLM_HDR_ID ; " &
                                              " 	END IF ; " &
                                              " 	/* Check it is an Adjustment */ " &
                                              " 	SELECT  " &
                                              " 		clm_hdr_id  " &
                                              " 	INTO  " &
                                              " 		l_orig_clm_hdr_id " &
                                              " 	FROM  " &
                                              " 		claim_hdrs  " &
                                              " 	WHERE  " &
                                              " 		orig_clm_hdr_id IS NULL " &
                                              " 	CONNECT BY PRIOR  " &
                                              " 		orig_clm_hdr_id = clm_hdr_id " &
                                              " 	START WITH  " &
                                              " 		clm_hdr_id = :P_CLM_HDR_ID ; " &
                                              " 	IF clm_pkg.get_clm_edi_source(l_orig_clm_hdr_id) IS NOT NULL THEN " &
                                              " 		l_edi_clm_hdr_id := l_orig_clm_hdr_id ; " &
                                              " 	END IF ; " &
                                              "  " &
                                              "  BEGIN " &
                                                  " 		SELECT " &
                                                  " 			repr_clm_hdr_id " &
                                                  " 		INTO " &
                                                  " 			l_orig_clm_hdr_id " &
                                                  " 		FROM " &
                                                  " 			claim_hdrs " &
                                                  " 		WHERE " &
                                                  " 			clm_hdr_id = :P_CLM_HDR_ID; " &
                                                  " 	EXCEPTION " &
                                                  " 		WHEN NO_DATA_FOUND THEN " &
                                                  " 			l_orig_clm_hdr_id := NULL; " &
                                              " 	END; " &
                                              "  " &
                                              " 	IF l_orig_clm_hdr_id IS NOT NULL THEN " &
                                              " 		IF clm_pkg.get_clm_edi_source(l_orig_clm_hdr_id) IS NOT NULL THEN " &
                                              " 			l_edi_clm_hdr_id := l_orig_clm_hdr_id ; " &
                                              " 		END IF ; " &
                                              " 	END IF ; " &
                                              "  " &
                                              " 	BEGIN " &
                                                  " 		:P_FILE_NAME := NULL ; " &
                                                  " 		/* Get the Form type code */ " &
                                                  " 		 SELECT   " &
                                                  " 			frm_typ_code   " &
                                                  " 		INTO   " &
                                                  " 			l_frm_type   " &
                                                  " 		FROM   " &
                                                  " 			claim_hdrs ch   " &
                                                  " 			, claim_form_types cft   " &
                                                  " 		WHERE   " &
                                                  " 			ch.clm_hdr_id = l_edi_clm_hdr_id  " &
                                                  " 			AND cft.frm_typ_id = ch.frm_typ_id ;   " &
                                                  " 		/*-- Determine report name */   " &
                                                  " 		IF l_frm_type = 'UB92' THEN   " &
                                                  " 			IF :P_REPORT_TYPE = 'rdf' THEN   " &
                                                  "                 l_report_name := 'edi_ub92_clm.rdf' ;  " &
                                                  "             ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                  "                 l_report_name := 'EdiUb92Clm' ; " &
                                                  "             END IF ; " &
                                                  " 		ELSIF l_frm_type = 'HCFA' THEN   " &
                                                  " 			IF :P_REPORT_TYPE = 'rdf' THEN   " &
                                                  "                 l_report_name := 'edi_hcfa_clm.rdf' ;  " &
                                                  "             ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                  "                 l_report_name := 'EdiHcfaClm' ; " &
                                                  "             END IF ; " &
                                                  " 		ELSIF l_frm_type = 'DENTAL' THEN   " &
                                                  " 			IF :P_REPORT_TYPE = 'rdf' THEN   " &
                                                  "                 l_report_name := 'edi_dent_clm.rdf' ;  " &
                                                  "             ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                  "                 l_report_name := 'EdiDentClm' ; " &
                                                  "             END IF ; " &
                                                  " 		END IF ;   " &
                                                  " 		/*-- Call report*/   " &
                                                  "         IF :P_REPORT_TYPE = 'rdf' THEN " &
                                                  " 		    sch_rep_pkg.run_report( " &
                                                  " 			    l_report_name " &
                                                  " 			    , 'FILE' " &
                                                  " 			    , 'PDF' " &
                                                  " 			    , ecs_pkg.get_blob_dir('FILE')    " &
                                                  " 	                             	|| l_edi_clm_hdr_id     " &
                                                  " 	                             	|| '.pdf', '+P_CLM_HDR_ID='   " &
                                                  " 	                             	|| l_edi_clm_hdr_id " &
                                                  " 			    ) ;   " &
                                                  " 		    :P_FILE_NAME := l_edi_clm_hdr_id || '.pdf'  ;   " &
                                                  "         ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                  "             telerik_rep_pkg.run_trdx_report('ECS' " &
                                                  "                 , ecs_pkg.get_database_name " &
                                                  "                 , NULL " &
                                                  "                 , l_report_name " &
                                                  "                 , '+P_CLM_HDR_ID=' " &
                                                  "                     || :P_CLM_HDR_ID " &
                                                  "                 , 'BS' " &
                                                  "                 , 'PDF' " &
                                                  "                 , '' " &
                                                  "                 , '' " &
                                                  "                 , '' " &
                                                  "                 , '' " &
                                                  "                 , '' " &
                                                  "                 , '' " &
                                                  "                 , '' " &
                                                  "                 , l_msg " &
                                                  "                 , l_file_name ) ;" &
                                                  "             :P_FILE_NAME := l_file_name ; " &
                                                  "         END IF ; " &
                                                  " 		    :P_MESSAGE := 'SUCCESS' ; " &
                                                  " 	EXCEPTION " &
                                                  " 		WHEN OTHERS THEN " &
                                                  " 			:P_MESSAGE := 'Problem in generating report - ' || SQLERRM ; " &
                                              " 	END ; " &
                                          " EXCEPTION " &
                                              " 	WHEN OTHERS THEN " &
                                              " 		:P_MESSAGE := 'Problem in getting Claim Source - ' || SQLERRM ; " &
                                          " END ; "
                con.Open()
                cmd = New OracleCommand(sQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 50).Value = clmHdrID
                cmd.Parameters.Add("P_REPORT_TYPE", OracleType.VarChar, 50).Value = report_type

                pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
                pMessage.Direction = ParameterDirection.Output
                cmd.Parameters.Add(pMessage)

                pFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 1200)
                pFileName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(pFileName)
                cmd.ExecuteNonQuery()

                pMessage.Value = pMessage.Value.ToString().Trim()
                pFileName.Value = pFileName.Value.ToString().Trim()

                If pMessage.Value.ToString() = "SUCCESS" Then
                    l_Result = String.Format("{0}|{1}", pMessage.Value.ToString(), pFileName.Value.ToString())
                End If

            Catch ex As Exception
                l_Result = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return l_Result

    End Function

    '' Added by Karthik on 10-20-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetServerCurrentDate() As Date
        Return Date.Today
    End Function


    '' Added by Sridevi on 26-Mar-2018
    <WebMethod(EnableSession:=True)>
    Public Function RemoveSpecialChar(ByVal CharSet As String) As String
        Dim RmvCharcon As New OracleConnection
        Dim RmvCharcmd As New OracleCommand
        Dim returnValue As String
        Try
            RmvCharcon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            RmvCharcon.Open()
            Dim sQuery As String = " SELECT " &
                                        " REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE( " &
                                        " REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE( " &
                                        " REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE( " &
                                        " REPLACE('" & CharSet & "',  '%', '%25'), '>', '%3e'), '#', '%23'), '<', '%3c'), " &
                                        " '{', '%7b'), '}', '%7d'), '|', '%7c'), '\', '%5c'), '^', '%5e'), '~', '%7e'), " &
                                        " '[', '%5b'), ']', '%5d'), '`', '%60'), '$', '%24'), '&', '%26'), '+', '%2b'), ',', '%2c'), " &
                                        " '/', '%2f'), ':', '%3a'), ';', '%3b'), '=', '%3d'), '?', '%3f') " &
                                    " FROM dual "

            RmvCharcmd = New OracleCommand(sQuery, RmvCharcon)
            returnValue = RmvCharcmd.ExecuteScalar()

        Catch ex As Exception
            returnValue = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            RmvCharcmd.Dispose()
            RmvCharcon.Close()
        End Try

        Return returnValue

    End Function

    'Added by Balkis on 23-Apr-2018
    <WebMethod(EnableSession:=True)>
    Public Function GetSelfPayReasons(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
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
                            " selfpay_rea_id " &
                            ", reason_code " &
                            ", reason " &
                " FROM " &
                            " selfpay_reasons " &
                " ORDER BY " &
                            " reason_code "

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
                itemData.Text = dtRow("reason").ToString()
                itemData.Value = dtRow("selfpay_rea_id").ToString()
                itemData.Attributes.Add("code", dtRow("reason_code").ToString())
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.ToString().Replace("""", "'")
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

    'Added by Suganya on 21-Jan-2020
    <WebMethod(EnableSession:=True)>
    Public Function GetDiagnosisCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboDI As New ComboBoxItem()
        Dim query As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("Text") = "Select" Then
            matchStr = ""
        Else
            matchStr = context("Text").ToString.ToUpper.Replace("'", "''")
        End If
        If matchStr <> "" Then
            query = " SELECT " &
                                " dx_id " &
                                ", display_dx_code      dx_code " &
                                ", long_description     description " &
                                " , ICD_TYPE            icd_type " &
                    " FROM " &
                                " diagnosis_codes " &
                    " WHERE " &
                                " ( UPPER (display_dx_code) LIKE '%" & matchStr & "%') " &
                    " ORDER BY " &
                                " display_dx_code "
        End If
        If matchStr = "" Then
            query = " SELECT " &
                                " dx_id " &
                                ", display_dx_code      dx_code " &
                                ", long_description     description " &
                                " , ICD_TYPE            icd_type " &
                    " FROM " &
                                " diagnosis_codes " &
                    " WHERE " &
                            " rownum < 15 " &
                    " ORDER BY " &
                                " display_dx_code "
        End If

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim rcbItem As New Generic.List(Of ComboBoxItem)()

        If query <> "" Then
            con.Open()
            cmd = New OracleCommand(query, con)
            Dim dataAdapter As New OracleDataAdapter(cmd)
            Dim dataTable As New DataTable()

            Try
                dataAdapter.Fill(dataTable)
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                If endOffset > dataTable.Rows.Count Then
                    endOffset = dataTable.Rows.Count
                End If

                If endOffset = dataTable.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                Dim DataItem As Integer = itemOffset

                While DataItem < endOffset
                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dataTable.Rows(DataItem)("dx_code").ToString() + " - " + dataTable.Rows(DataItem)("description").ToString()
                    rcbItemData.Value = dataTable.Rows(DataItem)("dx_code").ToString()
                    rcbItemData.Attributes.Add("dx_code", dataTable.Rows(DataItem)("dx_code").ToString())
                    rcbItemData.Attributes.Add("description", dataTable.Rows(DataItem)("description").ToString())
                    result.Add(rcbItemData)
                    DataItem = DataItem + 1
                End While
            Catch ex As Exception

            Finally
                dataTable.Dispose()
                dataAdapter.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
            comboData.Items = result.ToArray()
        End If
        Return comboData

    End Function

    'Added by Priyadharshini on 21-Jan-2020
    <WebMethod(EnableSession:=True)>
    Public Function GetProcedureCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboDI As New ComboBoxItem()
        Dim query As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("Text") = "Select" Then
            matchStr = ""
        Else
            matchStr = context("Text").ToString.ToUpper.Replace("'", "''")
        End If
        If matchStr <> "" Then
            query = " SELECT " &
                                " prc_id " &
                                ", prc_code " &
                                ", description " &
                    " FROM " &
                                " procedure_codes " &
                    " WHERE " &
                                " ( UPPER (prc_code) LIKE '%" & matchStr & "%' ) " &
                    " ORDER BY " &
                                " prc_code "
        End If
        If matchStr = "" Then
            query = " SELECT " &
                                " prc_id " &
                                ", prc_code " &
                                ", description " &
                    " FROM " &
                                " procedure_codes " &
                    " WHERE " &
                            " rownum < 15 " &
                    " ORDER BY " &
                                " prc_code "
        End If

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim rcbItem As New Generic.List(Of ComboBoxItem)()

        If query <> "" Then
            con.Open()
            cmd = New OracleCommand(query, con)
            Dim dataAdapter As New OracleDataAdapter(cmd)
            Dim dataTable As New DataTable()

            Try
                dataAdapter.Fill(dataTable)
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                If endOffset > dataTable.Rows.Count Then
                    endOffset = dataTable.Rows.Count
                End If

                If endOffset = dataTable.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                Dim DataItem As Integer = itemOffset

                While DataItem < endOffset
                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dataTable.Rows(DataItem)("prc_code").ToString() + " - " + dataTable.Rows(DataItem)("description").ToString()
                    rcbItemData.Value = dataTable.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Attributes.Add("prc_code", dataTable.Rows(DataItem)("prc_code").ToString())
                    rcbItemData.Attributes.Add("description", dataTable.Rows(DataItem)("description").ToString())
                    result.Add(rcbItemData)
                    DataItem = DataItem + 1
                End While
            Catch ex As Exception

            Finally
                dataTable.Dispose()
                dataAdapter.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
            comboData.Items = result.ToArray()
        End If
        Return comboData

    End Function

    ' Added by Santhi on 20-Jan-2020 for Member ID
    <WebMethod(EnableSession:=True)>
    Public Function GetMembersList(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Memberquery As String
        Dim l_SqlConnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Memberquery = " SELECT " &
                         " cscp.pty_id                                                     pty_id" &
                         " , CASE " &
                                " WHEN  cscp.pty_id = '" & context("p_pty_id") & "' THEN " &
                                        " 'EMPLOYEE' " &
                                " ELSE " &
                                        " ( SELECT " &
                                            " rt.rel_code " &
                                        " FROM " &
                                            " party_relationships           pr " &
                                            " JOIN relationship_types rt    ON    ( rt.rel_typ_id = pr.rel_typ_id ) " &
                                        " WHERE " &
                                            " pr.principal_pty_id = '" & context("p_pty_id") & "' " &
                                            " AND pr.related_pty_id = cscp.pty_id ) " &
                            " END || ' - '  " &
                            " || cscp.first_name || ' ' " &
                            " || cscp.name || ', ' " &
                            " || TO_CHAR(cscp.birth_date, 'MM-DD-RRRR') " &
                            " || DECODE(cscp.gender, 'M', ', MALE', 'F', ', FEMALE', '') " &
                            " || ' (' || cscp.pty_id || ') '                                     name " &
                    " FROM  " &
                            " parties cscp " &
                    " WHERE " &
                            " cscp.pty_id IN ( " &
                                                 " SELECT " &
                                                        " pty.pty_id " &
                                                 " FROM " &
                                                        "  plans p " &
                                                        "  JOIN plan_participants  pp  ON  ( p.pln_id = pp.pln_id)" &
                                                        "  JOIN parties                   pty ON  ( pty.pty_id = pp.pty_id ) " &
                                                  " WHERE " &
                                                        "   pp.grp_ins_id = '" & context("p_grp_ins_id") & "'  " &
                                                        "   AND TRUNC(SYSDATE) BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " &
                                                        "   AND p.id_card_flag = 'Y'    " &
                                                " ) " &
                    " ORDER BY " &
                            " cscp.dep_id "

        Dim Membercon As New OracleConnection(l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim Membercmd As New OracleCommand(Memberquery, Membercon)
        Dim daMember As New OracleDataAdapter(Membercmd)
        Dim dtMember As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            Membercon.Open()
            daMember.Fill(dtMember)
            Dim i As Integer = 0

            For Each dtRow As DataRow In dtMember.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("name").ToString()
                itemdata.Value = dtRow("pty_id").ToString()
                result.Add(itemdata)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            comboData.Items = result.ToArray
        Finally
            dtMember.Dispose()
            daMember.Dispose()
            Membercmd.Dispose()
            Membercon.Close()
        End Try

        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetStudentNameList(ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpression As String, ByVal ShowAll As String, ByVal pageSize As Int32) As System.Collections.Generic.IList(Of Student)
        Dim conStud As New OracleConnection
        conStud.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdStud As New OracleCommand
        Dim fromRecNo, toRecNo As Integer
        Dim daStud As New OracleDataAdapter
        Dim dsStud As New DataSet()
        Dim StudList As New System.Collections.Generic.List(Of Student)
        Dim stud As New Student
        Dim query As String = String.Empty


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                            " SELECT " &
                                                                    " p.name LastName " &
                                                                    " , p.first_name FirstName " &
                                                                    " , p.middle_initial MiddleInitial " &
                                                                     " , p.suffix Suffix " &
                                                                    " , s.stu_id " &
                                                                    " , s.student_id StudentID " &
                                                                    " , p.birth_date BirthDate " &
                                                                    " , s.pty_id " &
                                                                    " , s.sport_id " &
                                                                    " , gi.grp_ins_id " &
                                                                    " , s.grp_id    GrpID " &
                                                                    " , (SELECT grp_num FROM groups g WHERE g.grp_id = gi.grp_id)  GrpNum " &
                                                                    " , portal_pkg.get_pty_cont_info(p.pty_id, 'CELL') Cell " &
                                                            " FROM " &
                                                                    " students s " &
                                                                    " JOIN parties p ON ( p.pty_id = s.pty_id ) " &
                                                                    " JOIN group_insured gi ON ( gi.pty_id = p.pty_id AND gi.grp_id = s.grp_id ) " &
                                                                    If(Not CBool(ShowAll),
                                                            " WHERE " &
                                                                    " ( TRUNC(SYSDATE) BETWEEN gi.hire_date AND NVL(gi.termination_date, TRUNC(SYSDATE)) OR ( gi.hire_date > TRUNC(SYSDATE) )  ) ", "") &
                                                            " ORDER BY  " &
                                                                    " LastName, FirstName " &
                                                    " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdStud = New OracleCommand(query, conStud)
            daStud.SelectCommand = cmdStud
            daStud.Fill(dsStud)

            For Each drStud As DataRow In dsStud.Tables(0).Rows
                stud = New Student
                stud.LastName = drStud("LastName").ToString
                stud.FirstName = drStud("FirstName").ToString
                stud.MiddleInitial = drStud("MiddleInitial").ToString
                stud.Suffix = drStud("Suffix").ToString
                stud.StudentID = drStud("StudentID").ToString

                If drStud("BirthDate").ToString <> "" Then
                    stud.BirthDate = Format(drStud("BirthDate"), "MM-dd-yyyy")
                End If
                stud.StuID = drStud("stu_id").ToString
                stud.RowCount = drStud("rows_count")
                stud.ErrMsg = "SUCCESS"
                StudList.Add(stud)
            Next
        Catch ex As Exception
            stud = New Student
            stud.ErrMsg = "Problem in retrieving student List. Please contact Administrator"
            StudList.Add(stud)
        Finally
            dsStud.Clear()
            daStud.Dispose()
            cmdStud.Dispose()
            conStud.Close()
        End Try

        Return StudList
    End Function
End Class
