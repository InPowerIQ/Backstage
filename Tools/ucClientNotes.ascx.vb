'=====================================================================================================
'' Purpose : To ADD and VIEW Notes from all screens in Backstage Apllications based on the Context
''
'=====================================================================================================
'' Following Parameter value should be assigned in calling programs :
''
''Parameters:
''        hfContextId                    -        
''        hfGrpId                        -  
''        hfPlnClmInfoId                 -  
''        hfProviderPtyId                -
''        hfPtyId                        -  
''        hfClmHdrID                     -  
''        hfBnkAccID                     -
''        hfExecFlag                     -
'====================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' --------------------------------------------------------------------------------------------------
'' Notes.ascx                                              Siddharth
'' 
''===================================================================================================
'' Modification History :
''
''   Who                    When                   What  
'' --------------------------------------------------------------------------------------------------
'' Siddharth              13-Apr-2015           Initial
'' Anandhi                18-Sep-2015           Fixed Radcombobox tab and enter key issue
'' Siddharth              04-Nov-2015           Fixed the comment Linkbutton issues.
'' Siddharth              05-Nov-2015           Fixed the comment Linkbutton issues for IE browser.
'' Siddharth              11-Nov-2015           Changed the script in lnkCSComment_OnClientClick event.
'' Siddharth              24-Nov-2015           Fixed the comments saving problem.
'' Siddharth              03-May-2016           Implemented the show filter option.
'' Siddharth              10-May-2016           Convert the functionality into client side
'' Siddharth              26-May-2016           Fixed the Email formats issues in comments Radwindow
'' Siddharth              31-May-2016           Fixed the second time click the notes button,
''                                              means grid not properly binding. because of table property defaultly set Display "none".
'' Siddharth              17-Jun-2016           Fixed the drop down issue, and changed the Comments controls name, because it conflicts with 
''                                              other controls in Enroll page
''
'' Karthik                21-Jul-2016           Fixed notes not saving issue.
''
''Vijayalakshmi.R.S       06-Sep-2016           To Preview the letter
''
'' Malathy                04-Oct-2016           Fixed problem in inserting. While insert the note, pass one foreign key based on context.
''
'' Malathy                07-Oct-2016           Fixed problem in paging
''
'' Karthik                20-Oct-2016           Changed default date for rdpEffDate, rdpReviewDate from client to server date.
''
'' Karthik                11-Nov-2016           Added loading panel while add and update.
''
'' Vijayalakshmi          11-Jan-2017           Added hide loading panel for GetBindNotesFailure()
''
'' Balkis                 29-Mar-2017           Added Maximize, resize functionality and increase the height for rwCSComment radwindow.
''
''=============================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucClientNotes
    Inherits System.Web.UI.UserControl
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        hfCurrentUser.Value = Session("username")
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
