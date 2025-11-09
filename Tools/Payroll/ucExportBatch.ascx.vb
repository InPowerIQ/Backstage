''========================================================================
' Purpose : To enter the batch
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            02-Apr-15       Initial 
''   
'' Bala                 06-Oct-15       Added New Model Changes (PayrollDetailModel)
''
'' Bala                 02-Dec-15       changed Alignment Issues
''
'' Ramsekar.K           07-Apr-16       EXPORT_DATE default value implemented in edsReconciliationTaxSummary_Inserting and 
''                                      also Filename format ".txt" is added. BATCH_DATE column insert and Update - NO. So 
''                                      change read only column. implemented rdfReconciliationTaxSummaryRTS_ItemInserted and 
''                                      rdfReconciliationTaxSummaryRTS_ItemUpdated.
''
'' Ramsekar.K           01-Sep-16       Clear hfMtExpBchID value while Delete.
''
'' Ramsekar.K           16-Jan-17       Added hidden field hfCallingFromMRTS. To Check the page name and to add '.txt' with filename in
''                                      edsReconciliationTaxSummary_Inserting. 
''=======================================================================
''Grid Used
'' 1. ucExportBatch  - EntityDataSource  - edsReconciliationTaxSummary
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucExportBatch
    Inherits System.Web.UI.UserControl
    Dim l_oracleConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsReconciliationTaxSummary.ConnectionString = l_oracleConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
    End Sub

    Protected Sub rdfReconciliationTaxSummaryRTS_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfReconciliationTaxSummaryRTS.ItemCreated

        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim insertitem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            Dim rdpBatchDate As RadDatePicker = TryCast(insertitem.FindControl("rdpBatchDate"), RadDatePicker)
            rdpBatchDate.SelectedDate = Date.Today
            TryCast(insertitem.FindControl("rtbBatchName"), RadTextBox).Focus()
        End If

    End Sub

    Protected Sub rdfReconciliationTaxSummaryRTS_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfReconciliationTaxSummaryRTS.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfReconciliationTaxSummaryRTS_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfReconciliationTaxSummaryRTS.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfReconciliationTaxSummaryRTS_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfReconciliationTaxSummaryRTS.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfReconciliationTaxSummaryRTS_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfReconciliationTaxSummaryRTS.PreRender

        If rdfReconciliationTaxSummaryRTS.Items.Count > 0 Then
            rdfReconciliationTaxSummaryRTS.Items(0).FireCommandEvent("Edit", "")
            rdfReconciliationTaxSummaryRTS.Rebind()
        Else
            rdfReconciliationTaxSummaryRTS.IsItemInserted = True
            rdfReconciliationTaxSummaryRTS.Rebind()
        End If
    End Sub

    Protected Sub btnSelExportBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelExportBatch.Click
        rdfReconciliationTaxSummaryRTS.IsItemInserted = False
        rdfReconciliationTaxSummaryRTS.Rebind()
    End Sub

    Protected Sub edsReconciliationTaxSummary_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReconciliationTaxSummary.Inserted
        If e.Exception Is Nothing Then
            hfMtExpBchID.Value = TryCast(e.Entity, PayrollDetailModel.MASTER_TAX_EXPORT_BATCHES).MT_EXP_BCH_ID
            rdfReconciliationTaxSummaryRTS.Rebind()
        End If
    End Sub

    Protected Sub edsReconciliationTaxSummary_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReconciliationTaxSummary.Inserting
        Dim l_FileName = TryCast(e.Entity, PayrollDetailModel.MASTER_TAX_EXPORT_BATCHES)
        If hfCallingFromMRTS.Value = "Y" Then
            If l_FileName.FILENAME = "" Then
                l_FileName.FILENAME = l_FileName.FILENAME_WO_EXT + ".txt"
            End If
            hfFILENAME_WO_EXT.Value = l_FileName.FILENAME
        Else
            If l_FileName.FILENAME = "" Then
                l_FileName.FILENAME = l_FileName.FILENAME_WO_EXT
            End If
            hfFILENAME.Value = l_FileName.FILENAME_WO_EXT
        End If
        TryCast(e.Entity, PayrollDetailModel.MASTER_TAX_EXPORT_BATCHES).EXPORT_DATE = Date.Today
    End Sub
End Class
