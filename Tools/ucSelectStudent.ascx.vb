
''==========================================================================================
'' Purpose :  To Select a Student
''
'' Assign the values to following Parameters
''      
'' -----------------------------------------------------------------------------------------------
'' In Javascript
''
'' Following code should be added in Calling Program

'' Function ucSelectedStudentDetails(selStuID) =>      SelStuID this parameter returns 'stu_id' value.
''
'' Function ucSelStudentWindow()                    =>      Its will call while closing window.
''
'' Following Function should be called in Calling Program when user control need to be shown
'' 
''  ucSelectStudent()                               =>      To show the select student radwindow
''
''================================================================================================
'' Modification History
''-------------------------------------------------------------------------------------------------
''  Who                 When                        What
''-------------------------------------------------------------------------------------------------
'' Prasanna            20-Mar-2013                 Initial
''
'' Mahalakshmi C       13-Sep-2022                 Allow special character(single quote) while filtering firstname and lastname.
''
'' Mahalakshmi C       14-Sep-2022                 To Change the filter condition. 
''--------------------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Partial Class ucSelectStudent
    Inherits System.Web.UI.UserControl


    Protected Sub ucSelectStudent_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), Telerik.Web.UI.RadComboBox)
        rcbGroup.TabIndex = "6"
        rtbLastName.Attributes.Add("onkeydown", String.Format("return TextBoxKeyEvent('{0}' , event , '{1}' , '{2}');", rtbLastName.ClientID, rtbFirstName.ClientID, lnkFind.ClientID))
        rtbFirstName.Attributes.Add("onkeydown", String.Format("return TextBoxKeyEvent('{0}' , event , '{1}' , '{2}');", rtbFirstName.ClientID, rtbStudID.ClientID, rtbLastName.ClientID))
        rtbStudID.Attributes.Add("onkeydown", String.Format("return TextBoxKeyEvent('{0}' , event , '{1}' , '{2}');", rtbStudID.ClientID, rcbGroup.ClientID, rtbFirstName.ClientID))

        If hfCellSearch.Value = "No" Then
            rcbGroup.Attributes.Add("onkeydown", String.Format("return LoadStudentsDate('{0}' , event , '{1}' , '{2}');", rcbGroup.ClientID, lnkFind.ClientID, rtbStudID.ClientID))
            lnkFind.Attributes.Add("onkeydown", String.Format("return TextBoxKeyEvent('{0}' , event , '{1}' , '{2}');", lnkFind.ClientID, rtbLastName.ClientID, rcbGroup.ClientID))
        Else
            rcbGroup.Attributes.Add("onkeydown", String.Format("return LoadStudentsDate('{0}' , event , '{1}' , '{2}');", rcbGroup.ClientID, rmtStudentCell.ClientID, rtbStudID.ClientID))
            rmtStudentCell.Attributes.Add("onkeydown", String.Format("return TextBoxKeyEvent('{0}' , event , '{1}' , '{2}');", rmtStudentCell.ClientID, lnkFind.ClientID, rcbGroup.ClientID))
            lnkFind.Attributes.Add("onkeydown", String.Format("return TextBoxKeyEvent('{0}' , event , '{1}' , '{2}');", lnkFind.ClientID, rtbLastName.ClientID, rmtStudentCell.ClientID))
        End If


        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"

        rgStudents.MasterTableView.GetColumn("Cell").Display = (hfCellSearch.Value = "Yes")
        trCellSearch.Visible = (hfCellSearch.Value = "Yes")
    End Sub
End Class
