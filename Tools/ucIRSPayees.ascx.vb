'=====================================================================================
'' Purpose : To List IRS Payees
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Call ucIRSPayeeSearch() from javascript to bind groups in the grid.
''
'' Add this function in javascript of calling page :
''      ucIRSPayeeSearchReturn(IRSPayeeID,TIN, Year, FirstName, SecondName, Address, ECSAddress, City, State, Zip, Phone, AccNum)
''          'Action after select the Payee
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' IRSPayees.aspx                  1099/IRS Payees                      Karthik
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis                  03-Feb-2016            Initial
''
''  Vijayalakshmi           20-Sep-2016            Removed Selected row Backcolor
''================================================================================================  

Partial Class Tools_ucIRSPayees
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/ws1099.asmx"))
    End Sub
End Class
