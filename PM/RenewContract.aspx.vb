'=====================================================================================
'' Purpose : Renew Contract
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna               20-May-2015           Initial
'' 
''  Prasanna               19-Aug-2015          Contracts combobox loaded by WebService
''
''  Santhi                 18-Sep-2015          Did Dropdown Changes for tab selection
''
''
'' Jeyashree               09-Oct-2015          Added Page_Unload Event  
''
'' Vijaya Vaishnavi.J.M    13-Sep-2016          Add StyleSheet
''
'' KKSri                    25-Mar-2020         Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
'=====================================================================================
Imports System.Data.OracleClient

Partial Class PM_RenewContract
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsContracts.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rcbContracts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbContracts.ItemDataBound
        e.Item.Attributes.Add("termination_date", e.Item.DataItem("termination_date"))
        e.Item.Attributes.Add("hc_id", e.Item.DataItem("hc_id"))
    End Sub

    Protected Sub rbRenewContract_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRenewContract.Click
        Dim conContract As New OracleConnection(l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
        Dim cmdContract As New OracleCommand
        Dim l_errMsg As OracleParameter

        Try
            conContract.Open()
            cmdContract = New OracleCommand("pm_inv_pkg.copy_contract", conContract)
            cmdContract.CommandType = Data.CommandType.StoredProcedure
            cmdContract.Parameters.Add("P_SRC_PM_CONTRACT_ID", OracleType.Number).Value = rcbContracts.SelectedValue
            cmdContract.Parameters.Add("P_DEST_HC_ID", OracleType.Number).Value = hfDestHCID.Value
            cmdContract.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = rdpNewEffDate.SelectedDate
            cmdContract.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = rdpNewTermDate.SelectedDate
            cmdContract.Parameters.Add("P_COPY_PROC_GROUP", OracleType.Char).Value = If(chkProcGrp.Checked, "Y", "N")
            cmdContract.Parameters.Add("P_COPY_MET_VALUE", OracleType.Char).Value = If(chkMetValue.Checked, "Y", "N")
            cmdContract.Parameters.Add("P_COPY_COMMISSION", OracleType.Char).Value = If(chkCommission.Checked, "Y", "N")
            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)    ' kksri modified on 3/25/2020  250 to 500
            l_errMsg.Direction = Data.ParameterDirection.Output
            cmdContract.Parameters.Add(l_errMsg)
            cmdContract.ExecuteNonQuery()
            l_errMsg.Value = l_errMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If l_errMsg.Value = "SUCCESS" Then
                ramRenewContract.Alert("Contract Renewed Successfully.")
                ResetControls()
            Else
                ramRenewContract.Alert(l_errMsg.Value)
            End If

        Catch ex As Exception
            ramRenewContract.Alert(ex.Message)
        Finally
            cmdContract.Dispose()
            conContract.Close()
        End Try

    End Sub

    Public Sub ResetControls()
        '  rcbContracts.DataBind()
        rcbContracts.Text = ""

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
        chkMetValue.Checked = False

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
