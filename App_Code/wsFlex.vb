''===========================================================================================================
''   Who                    When                What  
'' ----------            -----------           -------
'' Shahithya.J          29-Dec-2015         Created for Flex Menus
'' Uma.H                25-Jan-2016         OrderBy changes
'' Uma.H                23-Feb-2016         Query  review changes
'' Freeda               17-Nov-2016         Added the session expiration
'' Surendar.R           18-Nov-2016         Attributes for the Eff date ,Term date and added session expired 
''==========================================================================================================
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
Public Class wsFlex
    Inherits System.Web.Services.WebService
    Dim l_sqlConstr As New ConnString

    <WebMethod()> _
    Public Function HelloWorld() As String
        Return "Hello World"
    End Function

    'Modified the Attributes for the Eff date ,Term date and addded session expired  by Surendar.R on (11-18-2016)
    <WebMethod(EnableSession:=True)> _
    Public Function GetFlexPlan(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_SortExperssion As String

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String
        If context("GrpID") <> "" Then
            query = "SELECT " & _
                            " p.pln_id PlnID" & _
                            " , p.pln_num  PlnNum " & _
                            " , p.status  Status " & _
                            " , p.description   Descrip " & _
                            " , p.effective_date  EffDate " & _
                            " , p.termination_date TermDate " & _
                    " FROM " & _
                            " Plans p " & _
                    " WHERE " & _
                            " EXISTS(SELECT 1 FROM plan_types pt WHERE pt.pln_typ_code =  'FLEX' AND p.pln_typ_id = pt.pln_typ_id ) " & _
                            " AND p.grp_id = " & context("GrpID") & _
                            " AND p.pln_num LIKE '" & l_SortExperssion & "'" & _
                    " ORDER BY " & _
                            " effective_date desc " & _
                            " ,termination_date desc " & _
                            " ,pln_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("PlnID").ToString()
                    itemData.Text = dtRow("plnNum").ToString()
                    itemData.Attributes("EffDate") = Format(dtRow("EffDate"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("plnNum") = dtRow("PlnNum").ToString()
                    itemData.Attributes("TermDate") = Format(dtRow("TermDate"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("Descrip") = dtRow("Descrip").ToString()
                    itemData.Attributes("plnID") = dtRow("PlnID").ToString()
                    itemData.Attributes("Status") = dtRow("Status").ToString()
                    itemData.Attributes("effective_date") = dtRow("EffDate")
                    itemData.Attributes("termination_date") = dtRow("TermDate")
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
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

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

    'Added the session expiration By Freeda.S.N on (11-17-2016)

    <WebMethod(EnableSession:=True)> _
    Public Function GetFlexParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlConstr As New ConnString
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

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.fid_ssn like '{0}' OR p.first_name LIKE '{0}' OR p.name LIKE '{0}')", matchStr)

        If context("PLN_ID").ToString <> "" Then

            query = " SELECT " & _
                                    " pty_id     " & _
                                    " , fid_ssn    " & _
                                    " , first_name " & _
                                    " , name " & _
                                    " , middle_initial " & _
                                    " , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 30)	PTY_NAME" & _
                            " FROM " & _
                                    " parties p " & _
                            " WHERE " & _
                                    " EXISTS ( " & _
                                                " SELECT " & _
                                                        " 1 " & _
                                                " FROM  " & _
                                                        " plan_participants pp, plan_types pt, plans pl    " & _
                                                " WHERE " & _
                                                        " pl.pln_typ_id = pt.pln_typ_id " & _
                                                        " AND  pp.pln_id = pl.pln_id " & _
                                                        " AND  pt.pln_typ_code ='FLEX'  " & _
                                                        " AND  pp.pln_id  = " & context("PLN_ID") & " " & _
                                                        " AND  pp.pty_id = p.pty_id " & _
                                                        " AND " & EnterKeyCond & "" & _
                                                        " )" & _
                            " ORDER BY " & _
                                " fid_ssn "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPty As New OracleDataAdapter(cmd)
            Dim dtPty As New DataTable()
            Try
                con.Open()
                daPty.Fill(dtPty)
                For Each dtRow As DataRow In dtPty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("middle_initial") = dtRow("middle_initial").ToString()
                    itemData.Attributes("PTY_NAME") = dtRow("PTY_NAME").ToString()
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
                dtPty.Dispose()
                daPty.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
            Return comboData
        End If
    End Function
End Class