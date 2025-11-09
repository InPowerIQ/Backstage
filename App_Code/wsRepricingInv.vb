'================================================================================================================================
''   Who                   When                What  
'' ----------           -----------          -------------------
'' K.Jusmitha           26-Jun-2018            Initial
'================================================================================================================================
Imports System.Web
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services.Protocols

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsRepricingInv
    Inherits System.Web.Services.WebService

    <WebMethod(EnableSession:=True)>
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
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

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                                " g.grp_id " &
                                " , g.grp_num " &
                                " , g.name " &
                    " FROM " &
                                " groups g " &
                    " WHERE " &
                                EnterKeyCond &
                               "AND g.school_flag='Y'" &
                      " ORDER BY " &
                                " g.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrps As New OracleDataAdapter(cmd)
            Dim dtGrps As New DataTable()
            Try
                con.Open()
                daGrps.Fill(dtGrps)
                For Each dtRow As DataRow In dtGrps.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtGrps.Dispose()
                daGrps.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    ''To show the groups which have active contracts
    <WebMethod(EnableSession:=True)>
    Public Function ActiveContractGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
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

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                            " grc.grp_id " &
                            " , g.grp_num " &
                            " , g.name " &
                    " FROM " &
                            " group_repricing_contracts grc  " &
                            " JOIN groups g ON ( g.grp_id = grc.grp_id) " &
                    " WHERE " &
                            EnterKeyCond &
                    " GROUP BY " &
                            " grc.grp_id " &
                            " , g.grp_num " &
                            " , g.name " &
                   " ORDER BY " &
                            " g.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daActiveGrps As New OracleDataAdapter(cmd)
            Dim dtActiveGrps As New DataTable()
            Try
                con.Open()
                daActiveGrps.Fill(dtActiveGrps)
                For Each dtActiveRow As DataRow In dtActiveGrps.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtActiveRow("grp_num").ToString()
                    itemData.Value = dtActiveRow("grp_id").ToString()
                    itemData.Attributes("name") = dtActiveRow("name").ToString()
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
                dtActiveGrps.Dispose()
                daActiveGrps.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
End Class