'=====================================================================================
'' Purpose : To select group with Office Key - 
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Set cient ID of label in which you want to set group name as attribute - ( Attribute Name = lblEditGroupName )
''
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' ClaimInbox.aspx                                             Prasanna
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Dhamu              1-Oct-2015            Initial
''
'' Dhamu                07-Oct-2015         Added "Contains" for Group Filter
''
'' Priyanka C.S.        11-Dec-2017         Remove amdofficekey attributes
''================================================================================================  

Partial Class ucGroupForGridWithOfficeKey
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

    End Sub
End Class
