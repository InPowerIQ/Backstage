Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.Services
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsReinsurance
    Inherits System.Web.Services.WebService

    'Added By Saranya.K on 01-Dec-2015- to get treaties 
    'Updated By Vijaya Vaishnavi.J.M on 15-Dec-2016 - To Change the TO_CHAR to TRUNC 
    <WebMethod(EnableSession:=True)> _
    Public Function GetCarrierName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("PageName") = "AggregateSummary" Then
            whereCond = " rag_type = 'AGG' "
        ElseIf context("PageName") = "GroupSpecificReport" Then
            whereCond = " rag_type = 'SPEC' "
        ElseIf context("PageName") = "PatientSpecificReport" Then
            whereCond = " rag_type = 'SPEC' "
        ElseIf context("PageName") = "RiskPoolClaimsReport" Then
            whereCond = " rag_type = 'RISK' "
        ElseIf context("PageName") = "RiskPoolPremiumReport" Then
            whereCond = " rag_type = 'RISK' "
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( t.description like '{0}' OR substr(pty_pkg.get_pty_name(t.pty_id),1,255) LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                         " t.try_id " & _
                         " , t.description " & _
                         " , TRUNC(t.effective_date)                       effective_date " & _
                         " , TRUNC(t.termination_date)                     termination_date " & _
                         " , substr(pty_pkg.get_pty_name(t.pty_id),1,255)  carrier " & _
                        " FROM " & _
                        " 	treaties t " & _
                        "   JOIN parties p ON ( p.pty_id = t.pty_id ) " & _
                        " WHERE " & _
                        "   t.try_id in ( " & _
                                " SELECT try_id " & _
                                " FROM  reins_Agreements " & _
                                " WHERE " & _
                                    whereCond & _
                                    " )" & _
                        " AND " & EnterKeyCond &
                        " ORDER BY " & _
                                  " t.effective_date DESC "

            Dim con As New OracleConnection
            Dim l_connstr As New ConnString
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()

            Try
                con.Open()
                daCarrier.Fill(dtCarrier)
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("carrier").ToString()
                    itemData.Value = dtRow("try_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    If dtRow("effective_date").ToString() <> "" Then
                        itemData.Attributes("effective_date") = Format(dtRow("effective_date"), "dd-MMM-yy").ToUpper
                    End If
                    If dtRow("termination_date").ToString <> "" Then
                        itemData.Attributes("termination_date") = Format(dtRow("termination_date"), "dd-MMM-yy").ToUpper
                    End If
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    'Added By Ramsekar.K - 12-15-2016 - To get Groups
    <WebMethod(EnableSession:=True)> _
    Public Function GetReInsGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' ) ", matchStr)

        If context("PageName") = "AggregateSummary" Then
            whereCond = " AND rg.rag_type = 'AGG' "
        ElseIf context("PageName") = "GroupSpecificReport" Then
            whereCond = " AND rg.rag_type = 'SPEC' "
        ElseIf context("PageName") = "PatientSpecificReport" Then
            whereCond = " AND rg.rag_type = 'SPEC' "
        ElseIf context("PageName") = "RiskPoolClaimsReport" Then
            whereCond = " AND rg.rag_type = 'RISK' "
        ElseIf context("PageName") = "RiskPoolPremiumReport" Then
            whereCond = " AND rg.rag_type = 'RISK' "
        End If

        If context("TryID") <> "" Then
            query = " SELECT " & _
                           " rg.rag_id " & _
                           " , TRUNC(rg.incurred_effective_date)	    incurred_effective_date " & _
                           " , TRUNC(rg.incurred_term_date)	            incurred_term_date " & _
                           " , TRUNC(rg.paid_effective_date) 	        paid_effective_date " & _
                           " , TRUNC(rg.paid_term_date) 	            paid_term_date " & _
                           " , g.grp_id " & _
                           " , g.grp_num                                grp_num " & _
                           " , g.name                                   name " & _
                  " FROM " & _
                           " reins_agreements   rg " & _
                           " JOIN groups         g ON ( g.grp_id = rg.grp_id )" & _
                  " WHERE " & _
                            " rg.try_id = " & context("TryID") & _
                            whereCond &
                            " AND " & EnterKeyCond &
                  " ORDER BY " & _
                            " g.grp_num "

            Dim con As New OracleConnection
            Dim l_connstr As New ConnString
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daGrp.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString
                    itemData.Value = dtRow("rag_id").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
                    If dtRow("incurred_effective_date").ToString <> "" Then
                        itemData.Attributes("incurred_effective_date") = Format(dtRow("incurred_effective_date"), "dd-MMM-yy").ToUpper
                    End If
                    If dtRow("incurred_term_date").ToString <> "" Then
                        itemData.Attributes("incurred_term_date") = Format(dtRow("incurred_term_date"), "dd-MMM-yy").ToUpper
                    End If
                    If dtRow("paid_effective_date").ToString <> "" Then
                        itemData.Attributes("paid_effective_date") = Format(dtRow("paid_effective_date"), "dd-MMM-yy").ToUpper
                    End If
                    If dtRow("paid_term_date").ToString <> "" Then
                        itemData.Attributes("paid_term_date") = Format(dtRow("paid_term_date"), "dd-MMM-yy").ToUpper
                    End If
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daGrp.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    'Added By Ramsekar.K - 12-26-2016 - To get Parties
    'Changed by Ramsekar.K - 01-03-2020 - For Member ID.
    <WebMethod(EnableSession:=True)> _
    Public Function GetReInsParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper

        If context("matchStr").ToString <> "" Then
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" AND ( SUBSTR(pty_pkg.get_pty_name(pty_id), 1, 30) LIKE '{0}%' OR fid_ssn LIKE '{0}' OR member_id LIKE '{0}' ) ", matchStr)
            Else
                EnterKeyCond = String.Format(" AND ( SUBSTR(pty_pkg.get_pty_name(pty_id), 1, 30) LIKE '{0}%' OR fid_ssn LIKE '%{0}%' OR member_id LIKE '%{0}%' ) ", matchStr)
            End If
        End If

        If context("RagID") <> "" Then
            query = " SELECT " &
                    " 	fid_ssn                                         ssn " &
                    " 	, birth_date                                    dob " &
                    " 	, pty_id                                        ptyid " &
                    " 	, gender                                        gender " &
                    " 	, SUBSTR(pty_pkg.get_pty_name(pty_id), 1, 30)   name " &
                    "   , member_id                                     member_id " &
                    " FROM " &
                    " 	parties  " &
                    " WHERE	 " &
                    " 	pty_id in (  " &
                    " 		SELECT  " &
                    " 			clm_det.patient_pty_id " &
                    " 		FROM   " &
                    " 			claim_details                   clm_det " &
                    " 			, reins_transactions            rtr " &
                    " 		WHERE  " &
                    " 			clm_det.clm_det_id = rtr.clm_det_id  " &
                    " 			and rtr.rag_id = " & context("RagID") &
                    " 		) " &
                        EnterKeyCond &
                    " ORDER BY " &
                    " 	name, ssn, dob "

            Dim con As New OracleConnection
            Dim l_connstr As New ConnString
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPty As New OracleDataAdapter(cmd)
            Dim dtPty As New DataTable()

            Try
                con.Open()
                daPty.Fill(dtPty)
                For Each dtRow As DataRow In dtPty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString
                    itemData.Value = dtRow("ptyid").ToString
                    itemData.Attributes("ssn") = dtRow("ssn").ToString
                    If dtRow("dob").ToString <> "" Then
                        itemData.Attributes("dob") = Format(dtRow("dob"), "dd-MMM-yy").ToUpper
                    End If
                    itemData.Attributes("gender") = dtRow("gender").ToString
                    itemData.Attributes("member_id") = dtRow("member_id").ToString
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPty.Dispose()
                daPty.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

End Class

