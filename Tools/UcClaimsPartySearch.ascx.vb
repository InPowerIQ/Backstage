'======================================================================================
'' Purpose : To Add Address for Group Reporting Locations
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj,  03-July-2015           Initial
''  Anandhi
''
'' Malathy                  19-May-2016           Initial
''
'' Malathy                  31-May-2016           Added functions for accumulator buckets
''
'' Vijayalakshmi            23-Dec-2016           Replace "'" into "''" in first and last name textbox.
''
'' Sangeetha M              02-Jan-2020           Added Member ID column 
'=======================================================================================
' Need to Pass Parameters to this 1 hidden fields.
'
' hfSelGrpID     --- "PTY_ID" ' Need to get Pty ID
'
'=======================================================================================

Partial Class Tools_UcClaimsPartySearch
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
