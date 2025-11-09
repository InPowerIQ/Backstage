''Purpose : To get PM/ReceiptBatch

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi         06-Jun-2015            Initial
''
'' Vijayalakshmi         02-Nov-2015            Refresh Text set as empty
''
'' vijayalakshmi         18-Nov-2015            Added Backspace restriction and tabindex
''
''Vijayalakshmi          07-Jan-2016            While Clicking Post button to show alert
''
'' Santhi                11-Apr-2016            Added ReclaimAmt and AfterReclaimAmt columns for ReclaimAMDUnapplied Page
''
'' Vignesh Babu.S.S      23-Dec-2016            To Hide Ajax in ReclaimSuccess,ReclaimFailure function to show Oracle Error
''
'' Karthik               09-Mar-2017            Fixed issue when reclaiming amount greater than 999.
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_ucClaimPosting
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim l_oracleConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dtClaimPosting As New DataTable
    Dim Amount As Double = "0.00"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsReceiptApplications.ConnectionString = l_ConnStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PMReceiptModel")

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
    End Sub

    Protected Sub btnPosting_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPosting.Click
        rgReceiptApplication.Rebind()
    End Sub


    Protected Sub rgReceiptApplication_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReceiptApplication.ItemCommand
        If e.CommandName = "InitInsert" Then
            edsReceiptApplications.InsertParameters("PM_REC_ID").DefaultValue = hfPostingRecID.Value
            edsReceiptApplications.InsertParameters("GRP_ID").DefaultValue = hfPostingGrpID.Value
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("ReclaimAmt")
            newValues.Remove("AfterReclaim")
        End If

        If e.CommandName = "Update" Then
            edsReceiptApplications.UpdateParameters("PM_REC_ID").DefaultValue = hfPostingRecID.Value
            edsReceiptApplications.UpdateParameters("GRP_ID").DefaultValue = hfPostingGrpID.Value
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            Dim oldvalues As Hashtable = argument.OldValues
            newValues.Remove("ReclaimAmt")
            newValues.Remove("AfterReclaim")
        End If

        If e.CommandName = "Delete" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            Dim oldvalues As Hashtable = argument.OldValues
            newValues.Remove("ReclaimAmt")
            newValues.Remove("AfterReclaim")
        End If
    End Sub

    Protected Sub rgReceiptApplication_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReceiptApplication.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DelCmdClmn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Receipt Application - {0}?');", TryCast(dataItem.FindControl("lblAppliedAmount"), Label).Text)
            End If

            Amount = Amount + e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REC_APPLIED_AMOUNT")
            rntbAppliedTotal.Text = Amount

        End If

    End Sub

    Protected Sub rgReceiptApplication_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceiptApplication.PreRender
        If hfPageName.Value = "ReClaim" Then
            If rgReceiptApplication.MasterTableView.DataKeyValues.Count > 1 Then
                rntbAppliedTotal.Visible = True
                rntbReclaimTotal.Visible = True
                rntbReclaimTotal.Text = ""
                rntbAfterReclaimTotal.Visible = True
                rntbAfterReclaimTotal.Text = ""
            Else
                rntbAppliedTotal.Visible = False
                rntbReclaimTotal.Visible = False
                rntbAfterReclaimTotal.Visible = False
            End If
        End If
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        rgReceiptApplication.Rebind()
    End Sub
End Class
