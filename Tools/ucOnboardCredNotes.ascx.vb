'' -----------------------------------------------
'' Purpose : To Add Notes
''------------------------------------------------
'' Who                      When            What
'' -----------------------------------------------------
'' Anuranjana             21-Nov-2018     Initial
'' 
'' Anuranjana             06-Dec-2018     Removed the function rwucNotes_OnClientBeforeShow.
''
'' Anuranjana             02-Jan-2019     Added for column.
''
'' M.Ushanandhini,        25-Jan-2019     Added report option for Group Level Credential Notes and hide the edit & delete column when wf_task_txn_dtl_id is not null, 
'' Anuranjana                             Removed hfContext in saveCredNotes function.Also added Paging for rgucNotes.
''
'' Vijaya Vaishnavi J M   11-Feb-2019     Changed rgucNotes_OnRowDataBound function to hide and show Edit and Delete button.
''
'' Anuranjana A           19-Feb-2019     To show and hide columns based on the context in BindEmptyUCCredNotes.
''
'' Karthika K K           21-Oct-2019     Added ActiveFlag parameter in BindUCCredNotes().
''-------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Web.Services

Partial Class Tools_ucOnboardCredNotes
    Inherits System.Web.UI.UserControl
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        rdpNotesDate.SelectedDate = Date.Today
        rdpNotesDate.MaxDate = Date.Today
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsOnboarding.asmx"))
    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
