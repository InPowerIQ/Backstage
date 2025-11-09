Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Web.Services.Protocols
Partial Class ADS_BillGenerationReports
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim imgEdit As ImageButton
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand
    Dim rd As OracleDataReader

    Dim report As New wsBackStage

    Protected Sub rcbGroup_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbGroup.SelectedIndexChanged
        Dim grpName As String = ""
        Try
            con.Open()
            Dim query As String = "SELECT name FROM groups WHERE grp_id = " & sender.SelectedValue.ToString & " "
            cmd = New OracleCommand(query, con)
            grpName = cmd.ExecuteScalar.ToString
        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        sender.NamingContainer.FindControl("lblGroupName").Text = grpName
    End Sub

    Protected Sub rtbReport_Click(sender As Object, e As System.EventArgs) Handles rtbReport.Click
        Dim grp_id As String = rcbGroup.SelectedValue
        Dim datefrom As String = rdpFromdate.SelectedDate
        Dim dateto As String = rdptodate.SelectedDate
        Dim reportname As String = "ads_generate_bill"
        Dim paramlist As String = "+P_GRP_ID=" + grp_id + "+P_FROM_DATE=" + datefrom + "+P_END_DATE=" + dateto
        report.RunReport(reportname, "PDF", paramlist)
    End Sub
End Class
