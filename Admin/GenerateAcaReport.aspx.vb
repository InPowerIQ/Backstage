'========================================================================
' Purpose : Generate ACA Report
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya           25-May-15           Initial 
''   
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Admin_GenerateAcaReport
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As OracleCommand   
    Dim dr As OracleDataReader

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Not Page.IsPostBack Then
            rcb1094C.Style.Add("display", "none")
            rcb1094B.Style.Add("display", "none")
            rcb1095B.Style.Add("display", "none")
            rcb1095C.Style.Add("display", "none")
        End If

    End Sub

    Protected Sub rcbGroup_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbGroup.SelectedIndexChanged

        Try
            con.Open()
            Dim Query As String = "SELECT aca_report_basis FROM groups WHERE grp_id = " & rcbGroup.SelectedValue
            cmd = con.CreateCommand
            cmd.CommandText = Query
            If cmd.ExecuteScalar() IsNot Nothing Then
                If cmd.ExecuteScalar() = "LOCATION" Then
                    tdlocation.Style.Add("display", "")
                    rcbLocation.ClearSelection()
                    rcbLocation.Visible = True
                    rfvLocation.Enabled = True
                    sdsLocation.DataBind()
                    ChkDisplaygroup.Visible = False
                    rcbAcaForm.Text = ""
                    rcbAcaForm.ClearSelection()
                    rcb1094C.Text = ""
                    rcb1094C.ClearSelection()
                    rcb1095C.Text = ""
                    rcb1095C.ClearSelection()
                    rcb1095B.Text = ""
                    rcb1095B.ClearSelection()
                    rcb1094B.Text = ""
                    rcb1094B.ClearSelection()
                Else
                    tdlocation.Style.Add("display", "none")
                    rcbLocation.Visible = False
                    rfvLocation.Enabled = False
                    ChkDisplaygroup.Visible = True
                    rcbAcaForm.Text = ""
                    rcbAcaForm.ClearSelection()
                    rcb1094C.Text = ""
                    rcb1094C.ClearSelection()
                    rcb1095C.Text = ""
                    rcb1095C.ClearSelection()
                    rcb1095B.Text = ""
                    rcb1095B.ClearSelection()
                    rcb1094B.Text = ""
                    rcb1094B.ClearSelection()
                    getform2()                 
                End If
            End If

        Catch ex As Exception
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        rcb1094C.Style.Add("display", "none")
        rcb1094B.Style.Add("display", "none")
        rcb1095B.Style.Add("display", "none")
        rcb1095C.Style.Add("display", "none")
    End Sub

    Private Sub getform1()
        Dim Query As String
        Query = " SELECT " & _
                          " aar.aca_ann_rep_id " & _
                          " ,aar.report" & _
                 " FROM " & _
                          "aca_annual_reports	aar " & _
                          "JOIN aca_reporting_info	ari	ON (ari.aca_rep_info_id = aar.aca_rep_info_id) " & _
                          "JOIN aca_reporting_year	ary	ON (ary.aca_rep_year_id = aar.aca_rep_year_id) " & _
                 " WHERE " & _
                          " ary.report_year = TO_CHAR(SYSDATE, 'YYYY') " & _
                           " AND ari.rep_loc_id = " & rcbLocation.SelectedValue
        sdsformtype.SelectCommand = Query
        sdsformtype.DataBind()


    End Sub

    Private Sub getform2()

        Dim Query As String
        Query = " SELECT " & _
                          " aar.aca_ann_rep_id " & _
                          " ,aar.report" & _
                 " FROM " & _
                          "aca_annual_reports	aar " & _
                          "JOIN aca_reporting_info	ari	ON (ari.aca_rep_info_id = aar.aca_rep_info_id) " & _
                          "JOIN aca_reporting_year	ary	ON (ary.aca_rep_year_id = aar.aca_rep_year_id) " & _
                 " WHERE " & _
                          " ary.report_year = TO_CHAR(SYSDATE, 'YYYY') " & _
                           " AND ari.grp_id = " & rcbGroup.SelectedValue
        sdsformtype.SelectCommand = Query
        sdsformtype.DataBind()


    End Sub

    Protected Sub rcbAcaForm_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbAcaForm.SelectedIndexChanged

        If rcbAcaForm.SelectedItem.Text = "1094C" Then
            rcb1094C.Style.Add("display", "")
        Else
            rcb1094C.Style.Add("display", "none")
        End If

        If rcbAcaForm.SelectedItem.Text = "1094B" Then
            rcb1094B.Style.Add("display", "")          
        Else
            rcb1094B.Style.Add("display", "none")
        End If

        If rcbAcaForm.SelectedItem.Text = "1095C" Then
            rcb1095C.Style.Add("display", "")           
        Else
            rcb1095C.Style.Add("display", "none")
        End If

        If rcbAcaForm.SelectedItem.Text = "1095B" Then
            rcb1095B.Style.Add("display", "")          
        Else
            rcb1095B.Style.Add("display", "none")
        End If

       
    End Sub

    Protected Sub rbGenerate_Click(sender As Object, e As System.EventArgs) Handles rbGenerate.Click

        Try
            con.Open()
            cmd = New OracleCommand("ACA_REP_PKG.ACA_GENERATE_REPORT", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            If rcbGroup.SelectedValue <> "" Then
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = rcbGroup.SelectedValue
            ElseIf rcbGroup.SelectedValue <> "" And rcbLocation.SelectedValue <> "" Then
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = rcbGroup.SelectedValue
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = rcbLocation.SelectedValue
            End If

            cmd.Parameters.Add("P_GEN_SOURCE_FROM", OracleType.VarChar, 60).Value = "GENERATION"

            If rcbAcaForm.SelectedItem.Text = "1095B" Then
                If rcb1095B.SelectedValue = "ALL" Then
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1095B.SelectedValue
                Else
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1095B.SelectedValue
                End If
           
            End If

            If rcbAcaForm.SelectedItem.Text = "1095C" Then
                If rcb1095C.SelectedValue = "ALL" Then
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1095C.SelectedValue
                Else
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1095C.SelectedValue
                End If
           
            End If

            If rcbAcaForm.SelectedItem.Text = "1094C" Then
                If rcb1094C.SelectedValue = "ALL" Then
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1094C.SelectedValue
                Else
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1094C.SelectedValue
                End If
           
            End If

            If rcbAcaForm.SelectedItem.Text = "1094B" Then
                If rcb1094B.SelectedValue = "ALL" Then
                    cmd.Parameters.Add("P_GENERATE_PARAM", OracleType.VarChar, 60).Value = rcb1094B.SelectedValue
                End If
            End If


            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = ""

        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rcbLocation_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbLocation.SelectedIndexChanged
        If rcbLocation.SelectedValue <> "" Then
            getform1()
        End If
    End Sub
End Class
