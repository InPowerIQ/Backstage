
'=====================================================================================
'' Purpose : To Update Payer id for student

''   Who                    When                What  
'' ----------            -----------           -------
'' Vigneshwari            13- Mar-2015           Initial
''
'' Vigneshwari            23-Sep-2015            Added CancelAction function
''
'' Vigneshwari            25-Sep-2015            pass hfClaimSource value to ucInsuranceInfo usercontrol  
''
'' Jeyashree              09-Oct-2015            Added Page_Unload Event  
''
'' Vijaya Vaishnavi.J.M   13-Sep-2016            Add StyleSheet

'' Following Usercontrols are called from this page
''
'' ucInsuranceInfo.ascx 
'' ucSelectStudent.ascx
'' ucSearchInsuranceCarrier

'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_UpdatePayerID
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim conUpdatePayID As OracleConnection
    Dim cmdUpdatePayID As OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        TryCast(ucInsuranceInfo.FindControl("hfAddInsurance"), HiddenField).Value = "No"
        TryCast(ucInsuranceInfo.FindControl("hfClaimSource"), HiddenField).Value = "All"  'Added by Vigneshwari on 25-Sep-2015

    End Sub

    Protected Sub btnSelStudent_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelStudent.Click
        Try

            conUpdatePayID = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim drStudent As OracleDataReader
            Dim query As String = " SELECT " & _
                                         " s.student_id " & _
                                         " , p.first_name " & _
                                         " , p.name     LastName" & _
                                         " , TO_CHAR(p.birth_date, 'MM-dd-yyyy') DOB " & _
                                         " , s.grp_id " & _
                                         " , g.grp_num " & _
                                         " , g.name GrpName " & _
                                " FROM " & _
                                        " students	s " & _
                                        " JOIN groups	g	ON	(g.grp_id = s.grp_id) " & _
                                        " JOIN parties	p	ON	(p.pty_id = s.pty_id) " & _
                                " WHERE " & _
                                        " s.stu_id =" & hfSelStuID.Value

            conUpdatePayID.Open()
            cmdUpdatePayID = New OracleCommand(query, conUpdatePayID)
            drStudent = cmdUpdatePayID.ExecuteReader()

            If drStudent.HasRows Then
                drStudent.Read()
                rtbStudentID.Text = drStudent("student_id").ToString
                rtbFirstName.Text = drStudent("first_name").ToString
                rtbLastName.Text = drStudent("LastName").ToString
                rtbDOB.Text = drStudent("DOB").ToString
                rtbGroupNum.Text = drStudent("grp_num").ToString
                rtbName.Text = drStudent("GrpName").ToString
                TryCast(ucInsuranceInfo.FindControl("hfSelectedGrpID"), HiddenField).Value = drStudent("grp_id").ToString

                drStudent.Close()
            End If

            drStudent.Dispose()
            TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = hfSelStuID.Value
            TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()


        Catch ex As Exception
            lblErrStuInfo.Text = "Problem in gettting Student Info. Please contact administrator."
        Finally
            cmdUpdatePayID.Dispose()
            conUpdatePayID.Close()
        End Try
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()

    End Sub

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
