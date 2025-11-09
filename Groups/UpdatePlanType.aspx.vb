'========================================================================
' Purpose : For Update Plan Type and Rate Type
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          25-Jul-16        Initial 
''
''  R.MANOHARAN     09-Apr-2020     Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''=======================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Partial Class Groups_UpdatePlanType
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbGroup.Focus()
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Query to get Groups
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " & _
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
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("grp_id").ToString + "|" + dr("grp_num").ToString + "|" + dr("name").ToString + "|" + dr("school_flag").ToString + "|" + dr("k_12_flag").ToString + "|" + dr("corporate_flag").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Query to get Plans based on the group id
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlans(ByVal PlnID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " & _
                            "   p.pln_id" & _
                            " , p.pln_typ_id " & _
                            " , pt.pln_typ_code " & _
                            " , p.pln_num                pln_num" & _
                            " , p.description " & _
                            " , pft.pln_fnd_typ_code     pln_fnd_typ_code" & _
                            " , p.rate_schedule_type     rate_schedule_type" & _
                            " , p.effective_date         effective_date" & _
                            " , p.termination_date       termination_date " & _
                            " , p.id_card_flag  " & _
                    " FROM " & _
                            " plans p " & _
                            " JOIN plan_types             pt   ON ( pt.pln_typ_id = p.pln_typ_id ) " & _
                            " JOIN plan_funding_types     pft  ON ( pft.pln_fnd_id = p.pln_fnd_id ) " & _
                    " WHERE " & _
                            " p.pln_id = " & PlnID


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("pln_id").ToString + "|" + dr("pln_typ_id").ToString + "|" + dr("pln_typ_code").ToString + "|" + dr("pln_num").ToString + "|" + dr("description").ToString + "|" + dr("pln_fnd_typ_code").ToString + "|" + dr("rate_schedule_type").ToString + "|" + Format(dr("effective_date"), "MM-dd-yyyy").ToString + "|" + Format(dr("termination_date"), "MM-dd-yyyy").ToString + "|" + dr("id_card_flag").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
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
    Public Shared Function IDCardValidation(ByVal plnTypID As String) As String
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            retMsg = "ERROR| Session Expired"
        End If

        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = " SELECT count(*) FROM txn_plan_types WHERE pln_typ_id=" & plnTypID & " AND txn_type = 'C'"
            cmd = New OracleCommand(query, con)
            Dim l_Count As String = cmd.ExecuteScalar.ToString

            retMsg = retMsg + l_Count

        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdatePlan(ByVal planID As String, ByVal planTypeID As String, ByVal rateTypeID As String, idCard As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim result = "SUCCESS"
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            query = " BEGIN " & _
                                " UPDATE plans p " & _
                                " SET " & _
                                    "   pln_typ_id=  :P_PLN_TYP_ID " & _
                                    " , rate_schedule_type = :P_RATE_SCHEDULE_TYPE  " & _
                                    " , id_card_flag = :P_ID_CARD_FLAG" & _
                                " WHERE " & _
                                     " pln_id= :P_PLN_ID ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                     " EXCEPTION " & _
                           " WHEN OTHERS THEN " & _
                              " :P_MESSAGE := SQLERRM ; " & _
                              " ROLLBACK ;" & _
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = planID
            cmd.Parameters.Add("P_PLN_TYP_ID", OracleType.Number, 10).Value = planTypeID
            cmd.Parameters.Add("P_RATE_SCHEDULE_TYPE", OracleType.VarChar, 10).Value = rateTypeID
            cmd.Parameters.Add("P_ID_CARD_FLAG", OracleType.VarChar, 1).Value = idCard

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}", ErrMsg.Value)

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

End Class
