

'=====================================================================================
'' Purpose : To get PM/ReceiptBatch

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi         18-Jun-2015            Initial
''
'' Vijayalakshmi         30-Nov-2015            Added De-Link button for deassociates the Receipts
''
'' Vijayalakshmi         03-Dec-2015            Request("Context")=View to restrict ERA attachment
''
'' Vijayalakshmi         04-Jan-2016            While clicking ERA button,if group id is null to show alert
''
'' Vijayalakshmi         10-Feb-2016            Changed filter condition
''
'' Balkis                20-Apr-2016            Show document number in radwindow title and filter options.
''
'====================================================================================

Partial Class Tools_ucImagingEra
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        hfViewContextImaging.value = Request("Context")
        rwImagingEra.VisibleOnPageLoad = False
    End Sub
End Class
