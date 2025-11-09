'=======================================================================================
'' Purpose : To Attch The Doc AR Records

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar               23-Nov-2015           Initial
''
''  Kavikumar               11-May-2016           Fix the Filter Issue
''
''  Kavikumar               08-Jul-2016           To remove delete flag and ins order in query
''
''  Vijaya Vaishnavi.J.M    13-Sep-2016           Add StyleSheet
''
''  Balkis                  26-Sep-2016           In rcbSearchStudents_OnClientItemsRequesting pass "true" for "ShowAll" context - 
''                                                To show all active and inactive students.
''
''  Karthik                 05-Oct-2016           Changed ucAttachment to ucClientAttachments.
''
''  Balkis                  14-Dec-2016           Load ajax while click attach document button.
''
''  Saranya. A              23-Apr-2018           Change JOIN in query(sdsCorrespondence) 
''
''  Saranya. A              07-May-2018           Added two column Category and AR Age 
''
''  Deepika G               01-Aug-2018           To add Nutrition as application name for nutrition claims
''
'' Sridevi K R              06-Apr-2020           Changed OracleOutputParameter datatype from Varchar To Char For Cloud migration
''
'' Prema Latha R            11-Aug-2022           Added covid claim checkbox for medical record attachment
''
''Mahalakshmi C             31-Aug-2022            Change the filter condition in rcbSearchStud.
''
''Mahalakshmi C             31-Aug-2022            Reverted the changes back to changeset #16191.
''
''Mahalakshmi C,            02-Sep-2022            Added search button imgSearch for student search
''Prema Latha R
''
''Mahalakshmi C             09-Sep-2022            Set studentid in rcbSearchStud combobox.
'========================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Partial Class PM_PMInboundCorrespondence
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        sdsCorrespondence.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rdpDos.MaxDate = Today.Date
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
    End Sub

    Protected Sub rbGetClaims_Click(sender As Object, e As System.EventArgs) Handles rbGetClaims.Click
        rgARQueue.Rebind()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetARTxnId(ByVal clmhdrid As String, ByVal stu_ins_info_id As String, ByVal covidclaimflag As String)


        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim result As String = ""
        Dim Errmsg, PmArQueueid, AttCount As OracleParameter
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("pm_ar_pkg.create_ar_audit_txn", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = "CREATE_TXN"
            cmd.Parameters.Add("P_CLM_HDRS_XML", OracleType.Clob).Value = clmhdrid
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stu_ins_info_id
            cmd.Parameters.Add("P_COVID_CLAIM_FLAG", OracleType.VarChar, 1).Value = covidclaimflag
            PmArQueueid = New OracleParameter("P_PM_AR_Q_TXN_ID", OracleType.Char, 20)
            PmArQueueid.Direction = ParameterDirection.InputOutput
            PmArQueueid.Value = DBNull.Value

            AttCount = New OracleParameter("P_COUNT", OracleType.Char, 20)
            AttCount.Direction = ParameterDirection.InputOutput
            AttCount.Value = DBNull.Value

            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = ParameterDirection.Output

            cmd.Parameters.Add(Errmsg)
            cmd.Parameters.Add(PmArQueueid)
            cmd.Parameters.Add(AttCount)
            cmd.ExecuteNonQuery()

            PmArQueueid.Value = PmArQueueid.Value.ToString().Trim()
            AttCount.Value = AttCount.Value.ToString().Trim()
            Errmsg.Value = Errmsg.Value.ToString().Trim()

            If Errmsg.Value = "SUCCESS" Then
                result = Errmsg.Value + "|" + PmArQueueid.Value + "|" + AttCount.Value
            Else
                result = Errmsg.Value
            End If
        Catch ex As Exception
            result = ex.Message
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub rgARQueue_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARQueue.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgARQueue.AllowFilteringByColumn = True
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgARQueue.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgARQueue.AllowFilteringByColumn = False
            InBoundAttachClearFilter(rgARQueue)
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgARQueue.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            InBoundAttachClearFilter(rgARQueue)
            rgARQueue.Rebind()
            rgARQueue.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgARQueue.Rebind()
        End If
    End Sub

    Protected Sub InBoundAttachClearFilter(filtergrid As RadGrid)
        For Each InboundAttachcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf InboundAttachcol Is GridTemplateColumn Then
                Dim ARAttachClumn As GridTemplateColumn = TryCast(InboundAttachcol, GridTemplateColumn)
                ARAttachClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgARQueue_PreRender(sender As Object, e As System.EventArgs) Handles rgARQueue.PreRender

        If rgARQueue.AllowFilteringByColumn Then
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgARQueue.AllowFilteringByColumn Then
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARClearFilter"), LinkButton).Visible = False
        End If


        If rgARQueue.MasterTableView.GetColumn("Application_name").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("Application_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("DateOfService").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("DateOfService").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueue.MasterTableView.GetColumn("claim_no").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("claim_no").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueue.MasterTableView.GetColumn("provider_name").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("provider_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("total_charge").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("total_charge").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueue.MasterTableView.GetColumn("cat_desc").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("cat_desc").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("ar_age").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("ar_age").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    ' Commented by Karthik on 10-05-2016
    'Protected Sub btnAttach_Click(sender As Object, e As System.EventArgs) Handles btnAttach.Click
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Title = " AR Attachments for " + rcbSearchStud.Text
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    'End Sub


    Protected Sub sdsCorrespondence_Selecting(sender As Object, e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsCorrespondence.Selecting
        If rdpDos.SelectedDate IsNot Nothing Then
            e.Command.Parameters("P_DOS").Value = Format(rdpDos.SelectedDate, "dd-MMM-yyyy")
        End If
    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function AttachCloseARTxns(ByVal clmhdrid As String, ByVal ARTxnId As String, ByVal attachcount As String, ByVal stu_ins_info_id As String)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim result As String = ""
        Dim Errmsg, PmArQueueid, AttCount As OracleParameter
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If clmhdrid <> "" Then


            Try
                con.Open()
                cmd = New OracleCommand("pm_ar_pkg.create_ar_audit_txn", con)
                cmd.CommandType = Data.CommandType.StoredProcedure

                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = "CANCEL"
                cmd.Parameters.Add("P_CLM_HDRS_XML", OracleType.Clob).Value = clmhdrid
                cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stu_ins_info_id
                PmArQueueid = New OracleParameter("P_PM_AR_Q_TXN_ID", OracleType.Char, 20)
                PmArQueueid.Direction = ParameterDirection.InputOutput
                PmArQueueid.Value = ARTxnId

                AttCount = New OracleParameter("P_COUNT", OracleType.Char, 20)
                AttCount.Direction = ParameterDirection.InputOutput
                AttCount.Value = attachcount


                Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                Errmsg.Direction = ParameterDirection.Output

                cmd.Parameters.Add(Errmsg)
                cmd.Parameters.Add(PmArQueueid)
                cmd.Parameters.Add(AttCount)
                cmd.ExecuteNonQuery()

                PmArQueueid.Value = PmArQueueid.Value.ToString().Trim()
                AttCount.Value = AttCount.Value.ToString().Trim()
                Errmsg.Value = Errmsg.Value.ToString().Trim()

                If Errmsg.Value = "SUCCESS" Then
                    result = Errmsg.Value + "|" + PmArQueueid.Value + AttCount.Value
                Else
                    result = Errmsg.Value
                End If
            Catch ex As Exception
                result = ex.Message
                cmd.Dispose()
                con.Close()
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarrierName(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim l_sqlConnStr As New ConnString
        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match") <> "" Then
            match = "%" & context("match").ToString.ToUpper & "%"
            wherecond = String.Format(" AND (UPPER(pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)) LIKE '{0}' OR UPPER(NVL(pic.address_1, ic.address_1)) LIKE '{0}' OR UPPER(pic.emcid) LIKE '{0}') ", match)
        Else
            wherecond = ""
        End If


        '' If wherecond <> "" Then

        query = " SELECT " & _
                                "  sii.ins_car_id                                                                       ins_car_id " & _
                                " , sii.amd_ext_car_look_id                                                             amd_ext_car_look_id " & _
                                " , pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)          carrier_name " & _
                                " , NVL(pic.address_1, ic.address_1)                                                    address_1 " & _
                                " , NVL(pic.address_2, ic.address_2)                                                    address_2   " & _
                                " , NVL(pic.city, ic.city)                                                              city   " & _
                                " , NVL(pic.addr_state, ic.state)                                                       state   " & _
                                " , NVL(pic.zip, ic.zip)                                                                zip " & _
                                " , sii.pm_ins_car_id                                                                   pm_ins_car_id " & _
                                " , ic.amd_car_id                                                                       amd_car_id " & _
                                " , ic.amd_car_code                                                                     amd_car_code " & _
                                " , pic.emcid                                                                           payer_id " & _
                                " ,sii.stu_ins_info_id                                                                   stu_ins_info_id " & _
                " FROM " & _
                                 " students				stu " & _
                                 " JOIN student_insurance_info		sii	    ON ( sii.stu_id = stu.stu_id ) " & _
                                 " LEFT JOIN pm_insurance_carriers	pic 	ON ( pic.pm_ins_car_id = sii.pm_ins_car_id ) " & _
                                 " LEFT JOIN insurance_carriers	ic	    ON ( ic.ins_car_id = sii.ins_car_id ) " & _
                " WHERE " & _
                                " ( sii.pm_ins_car_id IS NOT NULL OR sii.ins_car_id IS NOT NULL ) " & _
                                " AND stu.stu_id = " & context("StuID") & " " & _
                                wherecond



        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCarrier As New OracleDataAdapter(cmd)
        Dim dtCarrier As New DataTable()

        Try

            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daCarrier.Fill(dtCarrier)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtCarrier.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("carrier_name").ToString()
                itemData.Value = dtRow("stu_ins_info_id").ToString()
                itemData.Attributes("address_1") = dtRow("address_1").ToString()
                itemData.Attributes("address_2") = dtRow("address_2").ToString()
                itemData.Attributes("city") = dtRow("city").ToString()
                itemData.Attributes("state") = dtRow("state").ToString()
                itemData.Attributes("zip") = dtRow("zip").ToString()
                itemData.Attributes("carrier_name") = dtRow("carrier_name").ToString()
                itemData.Attributes("ins_car_id") = dtRow("ins_car_id").ToString()
                itemData.Attributes("pm_ins_car_id") = dtRow("pm_ins_car_id").ToString()
                itemData.Attributes("amd_car_id") = dtRow("amd_car_id").ToString()
                itemData.Attributes("amd_car_code") = dtRow("amd_car_code").ToString()
                itemData.Attributes("payer_id") = dtRow("payer_id").ToString()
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
            dtCarrier.Dispose()
            daCarrier.Dispose()
            con.Close()
        End Try
        '' End If

        Return comboData
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
