''========================================================================
' Purpose : To get the List of IRS Payee where irs_year=0
''
''Called From Page : IRSPayeeMaster.aspx
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya          17-Nov-15             Initial
''
''Vijayalakshmi      26-Jul-2016           Added auto complete off
''
''M.Ushanandhini     24-Oct-2017           In IRSPayeeTextBoxKeyPress event ,restrict Enterkey  
''=======================================================================
Partial Class Tools_ucIRSPayee
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub
End Class
