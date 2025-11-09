'================================================================================================================================
' Purpose : Inactivated Students.

' Who             When           What
''--------        -------        -------
''Manimaran.M     14-Oct-15      Intial
''
''Miranda,Mohana  07-Apr-20     Changed to Char datatype for the output oracle parameter for cloud migration
'================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports Telerik.Web.UI
Imports System.Drawing
Imports System.Web.Services
Imports System.Web.Configuration
Partial Class PM_StudentsInactivation
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim cmd As New OracleCommand
    Dim daGetCount As New OracleDataAdapter
    Dim dsGetCount As New DataSet

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsClassification.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid1.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.TabIndex = 1
        rcbGrp.Focus()
        TryCast(ucGroupForGrid1.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "DropDownClosed"
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBatches(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim l_connstr As New ConnString


        query = "SELECT " & _
                    " sb.stu_bch_id " & _
                    " , sb.description  " & _
                    " , sb.stu_bch_date  " & _
                    " , sb.stu_bch_date - 1  def_inactive_date " & _
                " FROM " & _
                    " student_batches sb" & _
                " WHERE " & _
                    " grp_id =  " & context("grpid") & _
                    " AND file_error_exists_flag = 'N' "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanNum As New OracleDataAdapter(cmd)
        Dim dtPlanNum As New DataTable()

        Try
            Dim items As New Generic.List(Of ComboBoxItem)()
            con.Open()
            daPlanNum.Fill(dtPlanNum)

            For Each dtRow As DataRow In dtPlanNum.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("stu_bch_id").ToString()
                itemData.Value = dtRow("stu_bch_id").ToString()

                itemData.Attributes("BatchId") = dtRow("stu_bch_id").ToString()
                itemData.Attributes("BatchDate") = Format(Convert.ToDateTime(dtRow("stu_bch_date")), "MM-dd-yyyy")
                itemData.Attributes("Description") = dtRow("description").ToString()
                itemData.Attributes("termdate") = Format(Convert.ToDateTime(dtRow("def_inactive_date")), "MM-dd-yyyy")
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
            dtPlanNum.Dispose()
            daPlanNum.Dispose()
            con.Close()
        End Try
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

    Protected Sub rcbbatches_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbbatches.SelectedIndexChanged
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String = ""
        Dim Result As String = ""
        Try
            con.Open()
            Query = "Select " & _
                        " COUNT(*) " & _
                    " FROM " & _
                        " students			stu " & _
                        " JOIN group_insured	gi	ON (gi.grp_id = stu.grp_id AND gi.pty_id = stu.pty_id) " & _
                    " WHERE " & _
                        " gi.grp_id = " & hfGroupId.Value & _
                        " AND gi.termination_date IS NULL " & _
                        " AND stu.student_id NOT IN ( " & _
                                " SELECT " & _
                                    " student_id " & _
                                " FROM " & _
                                    " student_interface si " & _
                                " WHERE " & _
                                    " si.stu_bch_id = " & rcbbatches.SelectedValue & _
                                " ) "
            cmd = New OracleCommand(Query, con)
            Result = cmd.ExecuteScalar().ToString
            lblcount.Text = Result

        Catch ex As Exception
            lblErrMsg.Text = ""
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Dim currentdate As Date = DateTime.ParseExact(hfBatchDate.Value, "MM-dd-yyyy", Nothing)
        rdptermdate.MaxDate = currentdate
        lblinform.Visible = True
        rgclassification.Rebind()
    End Sub

    Protected Sub rbupdate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbupdate.Click
        Dim ErrMsg As OracleParameter
        Dim l_message As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Try
            query = "BEGIN " & _
                                    " UPDATE " & _
                                        " group_insured " & _
                                    " SET  " & _
                                        " termination_date = '" & Format(rdptermdate.SelectedDate, "dd-MMM-yy") & "'" & _
                                   " WHERE " & _
                                        " grp_id = " & hfGroupId.Value & _
                                        " AND termination_date IS NULL " & _
                                        " AND pty_id in (  " & _
                                                " SELECT  " & _
                                                    " pty_id " & _
                                                " FROM " & _
                                                    " students " & _
                                                " WHERE " & _
                                                    " grp_id =  " & hfGroupId.Value & _
                                                    " AND  student_id NOT IN (  " & _
                                                            " SELECT  " & _
                                                                    " student_id " & _
                                                            " FROM " & _
                                                                    " student_interface " & _
                                                            " WHERE " & _
                                                                    " stu_bch_id = " & hfbatchID.Value & ") ); " & _
                               " :P_MESSAGE :='Students Inactivated Successfully'; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        ":P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " & _
                                        " ROLLBACK; " & _
                                " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            rgclassification.Rebind()
            ramstuinactive.Alert(ErrMsg.Value.Replace("""", "'"))
            rdptermdate.Enabled = False
            lblcount.Text = ""
        Catch ex As Exception
            ramstuinactive.Alert(ErrMsg.Value.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub
End Class
