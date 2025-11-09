'=====================================================================================
'' Purpose : Copy Contract
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna               18-May-2015           Initial
''  
''  Prasanna               19-Aug-2015          Contracts and Groups combobox loded by WebService.
''  Jaiyanthi              17-09-2015           In all Combo Box did changes for dropdown selection using tab
''
''  Prasanna                09-Oct-2015          Added Page_Unload Event  
''
''  Vijaya Vaishnavi.J.M    13-Sep-2016          Add StyleSheet
''
''  Poorna K                06-Apr-2020          Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                               To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Data

Partial Class PM_CopyContract
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsContracts.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsHealthCenter.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsGroups.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        'TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        'Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        'rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged1"
        'rcbGroup.Width = Unit.Pixel(200)
        'rcbGroup.AutoPostBack = True
        'AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_SelectedIndexChanged

    End Sub

    Protected Sub rcbContracts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbContracts.ItemDataBound
        e.Item.Attributes.Add("termination_date", e.Item.DataItem("termination_date"))
    End Sub

    Protected Sub rcbGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If TryCast(sender, RadComboBox).SelectedValue = "" Then
            hfGroupId.Value = "0"
            rtbCopyGrpName.Text = ""
        Else
            hfGroupId.Value = TryCast(sender, RadComboBox).SelectedValue
        End If


        '  rcbHealthCenter.DataBind()
    End Sub

    Protected Sub rbCopyContract_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopyContract.Click
        Dim conContract As New OracleConnection(l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
        Dim cmdContract As New OracleCommand
        Dim l_errMsg As OracleParameter

        Try
            conContract.Open()
            cmdContract = New OracleCommand("pm_inv_pkg.copy_contract", conContract)
            cmdContract.CommandType = Data.CommandType.StoredProcedure
            cmdContract.Parameters.Add("P_SRC_PM_CONTRACT_ID", OracleType.Number).Value = rcbContracts.SelectedValue
            cmdContract.Parameters.Add("P_DEST_HC_ID", OracleType.Number).Value = rcbGroupWithHC.SelectedValue
            cmdContract.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = rdpNewEffDate.SelectedDate
            cmdContract.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = rdpNewTermDate.SelectedDate
            cmdContract.Parameters.Add("P_COPY_PROC_GROUP", OracleType.Char).Value = If(chkProcGrp.Checked, "Y", "N")
            cmdContract.Parameters.Add("P_COPY_MET_VALUE", OracleType.Char).Value = "N"
            cmdContract.Parameters.Add("P_COPY_COMMISSION", OracleType.Char).Value = If(chkCommission.Checked, "Y", "N")
            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_errMsg.Direction = Data.ParameterDirection.Output
            cmdContract.Parameters.Add(l_errMsg)
            cmdContract.ExecuteNonQuery()

            l_errMsg.Value = l_errMsg.Value.ToString().Trim()
            If l_errMsg.Value = "SUCCESS" Then
                ramCopyContract.Alert("Contract Copied Successfully.")
                ResetControls()
            Else
                ramCopyContract.Alert(l_errMsg.Value)
            End If

        Catch ex As Exception
            ramCopyContract.Alert(ex.Message)
        Finally
            cmdContract.Dispose()
            conContract.Close()
        End Try

    End Sub

    Public Sub ResetControls()
        rcbGroupWithHC.ClearSelection()
        rcbGroupWithHC.Text = ""
        rcbContracts.Text = ""
        rtbCopyHealthCenter.Text = ""
        rtbCopyGrpName.Text = ""
        rtbEffDate.Text = ""
        rtbGrpName.Text = ""
        rtbHCName.Text = ""
        rtbInvType.Text = ""
        rtbNewInvType.Text = ""
        rtbNewTierType.Text = ""
        rtbTermDate.Text = ""
        rtbTierType.Text = ""

        rdpNewEffDate.SelectedDate = Nothing
        rdpNewTermDate.SelectedDate = Nothing

        chkCommission.Checked = True
        chkProcGrp.Checked = True

    End Sub

    Protected Sub rcbGroupWithHC_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbGroupWithHC.ItemDataBound
        e.Item.Attributes.Add("GrpID", e.Item.DataItem("grp_id"))
    End Sub

    '    Protected Sub rcbGroupWithHC_ItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs) Handles rcbGroupWithHC.ItemsRequested
    '        If e.Context("MatchStr") <> "" Then
    '            sdsGroups.SelectCommand = String.Format(" SELECT " & _
    '" g.grp_num " & _
    '" , g.name " & _
    '" , hc.hc_name " & _
    '" , g.grp_id " & _
    '" , hc.hc_id " & _
    '" FROM " & _
    '" groups			g " & _
    '" JOIN health_centers	hc	ON	(hc.grp_id = g.grp_id) " & _
    '" WHERE " & _
    '" hc.display_flag = 'Y' " & _
    '" AND (UPPER(g.grp_num) LIKE '%{0}' OR UPPER(g.name) LIKE '%{0}' OR UPPER(hc.hc_name) LIKE '%{0}') " & _
    '" ORDER BY " & _
    '" g.grp_num, hc.hc_name ", e.Context("MatchStr"))
    '            rcbGroupWithHC.DataTextField = "grp_num"
    '            rcbGroupWithHC.DataValueField = "hc_id"
    '            rcbGroupWithHC.DataSource = sdsGroups.ID
    '            rcbGroupWithHC.DataBind()
    '        End If
    '    End Sub

    Protected Sub rcbGroupWithHC_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbGroupWithHC.SelectedIndexChanged
        '  rtbGrpName.Text = TryCast(rcbGroupWithHC.SelectedItem.FindControl("lblGrpNameValue"), Label).Text
    End Sub

    ' Protected Sub rcbHealthCenter_ItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs) Handles rcbHealthCenter.ItemsRequested
    '    sdsHealthCenter.SelectParameters("P_GRP_ID").DefaultValue = e.Context("GroupID")
    '   rcbHealthCenter.DataSourceID = sdsHealthCenter.ID
    '  rcbHealthCenter.DataBind()
    ' End Sub

    ''<WebMethod(EnableSession:=True)> _
    ''Public Shared Function GetGropsWithHC(ByVal context As RadComboBoxContext) As RadComboBoxData
    ''    Dim l_sqlConnStr As New ConnString
    ''    Dim comboData As New RadComboBoxData
    ''    Dim itemData As New RadComboBoxItemData
    ''    Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

    ''    Dim query As String
    ''    Dim match As String = ""
    ''    Dim wherecond As String = ""

    ''    If HttpContext.Current.Session("UserName") Is Nothing Then
    ''        itemData = New RadComboBoxItemData()
    ''        itemData.Text = "Session Expired"
    ''        itemData.Value = "0"
    ''        result.Add(itemData)
    ''        comboData.Items = result.ToArray()
    ''        Return comboData
    ''    End If

    ''    If context("MatchStr").ToString <> "" Then
    ''        query = String.Format(" SELECT " & _
    ''                                    " g.grp_num " & _
    ''                                    " , g.name " & _
    ''                                    " , hc.hc_name " & _
    ''                                    " , g.grp_id " & _
    ''                                    " , hc.hc_id " & _
    ''                            " FROM " & _
    ''                                    " groups			g " & _
    ''                                    " JOIN health_centers	hc	ON	(hc.grp_id = g.grp_id AND hc.display_flag = 'Y') " & _
    ''                            " WHERE " & _
    ''                                    " (UPPER(g.grp_num) LIKE '{0}%' OR UPPER(g.name) LIKE '{0}%' OR UPPER(hc.hc_name) LIKE '{0}%') " & _
    ''                            " ORDER BY " & _
    ''                                    " g.grp_num, hc.hc_name ", context("MatchStr").ToString.ToUpper)

    ''        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

    ''        Dim cmd As New OracleCommand(query, con)
    ''        Dim daCarrier As New OracleDataAdapter(cmd)
    ''        Dim dtCarrier As New DataTable()

    ''        Try

    ''            Dim lt As New Generic.List(Of RadComboBoxItem)
    ''            con.Open()
    ''            daCarrier.Fill(dtCarrier)
    ''            Dim i As Integer = 0
    ''            For Each dtRow As DataRow In dtCarrier.Rows
    ''                itemData = New RadComboBoxItemData()
    ''                itemData.Text = dtRow("grp_num").ToString()
    ''                itemData.Attributes("GrpID") = dtRow("grp_id").ToString()
    ''                itemData.Attributes("GrpName") = dtRow("name").ToString()
    ''                itemData.Attributes("HCName") = dtRow("hc_name").ToString()
    ''                itemData.Value = dtRow("hc_id").ToString()
    ''                result.Add(itemData)
    ''            Next
    ''            comboData.Items = result.ToArray()

    ''        Catch ex As Exception
    ''            itemData = New RadComboBoxItemData()
    ''            itemData.Text = "Error"
    ''            itemData.Value = "0"
    ''            result.Add(itemData)
    ''            comboData.Items = result.ToArray()
    ''        Finally
    ''            dtCarrier.Dispose()
    ''            daCarrier.Dispose()
    ''            con.Close()
    ''        End Try
    ''    End If

    ''    Return comboData
    ''End Function

    ''<WebMethod(EnableSession:=True)> _
    ''Public Shared Function GetContracts(ByVal context As RadComboBoxContext) As RadComboBoxData
    ''    Dim l_sqlConnStr As New ConnString
    ''    Dim comboData As New RadComboBoxData
    ''    Dim itemData As New RadComboBoxItemData
    ''    Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

    ''    Dim query As String
    ''    Dim match As String = ""
    ''    Dim wherecond As String = ""

    ''    If HttpContext.Current.Session("UserName") Is Nothing Then
    ''        itemData = New RadComboBoxItemData()
    ''        itemData.Text = "Session Expired"
    ''        itemData.Value = "0"
    ''        result.Add(itemData)
    ''        comboData.Items = result.ToArray()
    ''        Return comboData
    ''    End If

    ''    If context("MatchStr").ToString <> "" Then
    ''        query = String.Format(" SELECT " & _
    ''                                    " g.grp_num " & _
    ''                                    " , g.name " & _
    ''                                    " , hc.hc_name " & _
    ''                                    " , pc.tier_type " & _
    ''                                    " , pc.invoicing_type " & _
    ''                                    " , TO_CHAR(pc.effective_date, 'MM-DD-RRRR') EffDate " & _
    ''                                    " , TO_CHAR(pc.termination_date, 'MM-DD-RRRR') TermDate " & _
    ''                                    " , pc.termination_date " & _
    ''                                    " , pc.pm_contract_id " & _
    ''                            " FROM " & _
    ''                                    " pm_contracts		pc " & _
    ''                                    " JOIN health_centers	hc	ON	( hc.hc_id = pc.hc_id ) " & _
    ''                                    " JOIN groups		    g	ON	( g.grp_id = hc.grp_id ) " & _
    ''                            " WHERE " & _
    ''                                    " (UPPER(g.grp_num) like '{0}%' OR UPPER(g.name) like '{0}%' OR UPPER(hc.hc_name) like '{0}%') " & _
    ''                            " ORDER BY " & _
    ''                                    " pc.effective_date desc ", context("MatchStr").ToString.ToUpper)

    ''        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

    ''        Dim cmd As New OracleCommand(query, con)
    ''        Dim daCarrier As New OracleDataAdapter(cmd)
    ''        Dim dtCarrier As New DataTable()

    ''        Try

    ''            Dim lt As New Generic.List(Of RadComboBoxItem)
    ''            con.Open()
    ''            daCarrier.Fill(dtCarrier)
    ''            Dim i As Integer = 0
    ''            For Each dtRow As DataRow In dtCarrier.Rows
    ''                itemData = New RadComboBoxItemData()
    ''                itemData.Text = dtRow("grp_num").ToString()
    ''                itemData.Attributes("TierType") = dtRow("tier_type").ToString().Replace("_", " ")
    ''                itemData.Attributes("InvoicingType") = dtRow("invoicing_type").ToString().Replace("_", " ")
    ''                itemData.Attributes("GrpName") = dtRow("name").ToString()
    ''                itemData.Attributes("HCName") = dtRow("hc_name").ToString()
    ''                itemData.Attributes("EffDate") = dtRow("EffDate").ToString()
    ''                itemData.Attributes("TermDate") = dtRow("TermDate").ToString()
    ''                itemData.Value = dtRow("pm_contract_id").ToString()
    ''                result.Add(itemData)
    ''            Next
    ''            comboData.Items = result.ToArray()

    ''        Catch ex As Exception
    ''            itemData = New RadComboBoxItemData()
    ''            itemData.Text = "Error"
    ''            itemData.Value = "0"
    ''            result.Add(itemData)
    ''            comboData.Items = result.ToArray()
    ''        Finally
    ''            dtCarrier.Dispose()
    ''            daCarrier.Dispose()
    ''            con.Close()
    ''        End Try
    ''    End If

    ''    Return comboData
    ''End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
