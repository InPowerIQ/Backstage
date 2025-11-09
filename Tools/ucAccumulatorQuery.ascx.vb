'================================================================================================================================
' Purpose : To view Accumulator Query.

' Who              When           What
''--------        -------        -------
''Siddharth      12-jan-15        Intial
''Siddharth      25-Mar-16        Implemented the filter functionality.
''Siddharth      02-May-16        Called the ucVWAttachments.ascx user control view attachment in client side
''Siddharth      16-Jun-16        Revist the page.
''Siddharth      20-Jun-16        Set Attachment window title.  
''Siddharth      27-jun-16        Implemented the Show filter/Hide filter option.
''Nandhinidevi   22-Nov-16        Active flag CheckboxColumn change into GridTemplateColumn.
''M.Ushanandhini 05-Jan-17        Changed DateFilter Column into GridDateTimeColumn
''
''Malathy        21-Nov-18        Removed the page size 1000 in rgAccTranscations grid
''
''Sathish.S      10-Dec-19        Added New column in rgAccTranscations grid and Text box for Member ID changes.

''Sahimeenal K   01-Jan-2020      Implemented memberId for rbAccmFind and rbSearch
''================================================================================================================================
' Grid used
' 1.) rgAccumBucket            - "GetAccrualTransactions" using this function to bind the Grid (wsBackstage.vb).
' 2.) rgAccTranscations        - "GetAccrualTransactions" using this function to bind the Grid (wsBackstage.vb).
'================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucAccumulatorQuery
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        cbCoInsu.Attributes.Add("onClick", "return cbCoInsu_onClick(this);")
        cbCoPay.Attributes.Add("onClick", "return cbCoPay_onClick(this);")
        'TryCast(ucPartyTypeSearch.FindControl("hfPtyType"), HiddenField).Value = "INS"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
End Class
