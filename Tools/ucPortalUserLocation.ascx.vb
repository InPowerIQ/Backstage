''================================================================================================================================
' Purpose : To search Reporting location based on groups.
''
''  This user control is being called from the following page:
'' 
'' Page Name                         Menu Name
'' -------------------------------------------------------------------------------------------
'' PortalUser.aspx               Admim - Portal


'     Who              When           What
''  --------         -------        -------
'' Yogesh          17-Jul-15        Intial
'' Yogesh           23-Dec-15       change the caption Group No. to Group Num
'' Yogesh          22-Apr-16        Added Billable_flag column and removed the grp_num colmn. And also by heirarichal wise we changed the reporting locations. 
'' Ramsekar.K      07-Jul-16        Changes for Filter Expression. 
'' Poorna K        29-Dec-2016      Changed Return List for Portal User
'' Kavitha.M.H     20-Aug-2018      Alignment Changes in rtbPrtUserLoc
''================================================================================================================================
Partial Class Tools_ucPortalUserLocation
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rwPortalUserLocations.VisibleOnPageLoad = False
    End Sub
End Class
