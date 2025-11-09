'===================================================================================
' Purpose : To retrieve the party details based on the party type code
''
''Parameters : hfPtyType  -  Need to assign the  PTY_TYP_CODE 
''===================================================================================
'    Who                    When                     What
''--------                  -------------        ----------------------
'' Anupriya                  18-MAR-2015            Initial
''   
'' Saravanan Thangaraj       25-Mar-2016            Column Visiblity Changed as  telerik 2015.
'' Siddharth.R               25-Mar-2016            Changed the function name 'EmptyGrid' conflicts the other user control.
''
'' Saravanan Thangaraj       02-Jun-2016            Pty_Info column added for Inbound RMI Page and paging Implemented
''
'' Mohanapriya               13-Nov-2017            Changed the sortExpression from birth_date to DOB
''
'' Gowtham RK                31-Dec-2019            Member ID changes
''
'' Sruthi G, B.Renuka        08-Jan-2020            Implemented member id
''==================================================================================
Partial Class ucPartyTypeSearch
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
