'=====================================================================================
'' Purpose : To select group - Used inside editItemTemplate of Radgrid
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
'' Enroll.aspx                                             Prasanna
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis              16-Oct-2014            Initial

''  Yogesh              10-Sep-2015            Fixed the Enter key issue while selecting the group.
''
''  karthik             30-Dec-2015            Added context("additionalWhere"), hfAddWhere.
''  
''  Surendar            18-Nov-2016            Added keycode value on rcbGroup_OnClientKeyPressing.
''
''  Yohapriya S         30-Aug-2019            Changed filter property in rcbGroup
''================================================================================================  

Imports Telerik.Web.UI

Partial Class ucGroupForGrid
    Inherits System.Web.UI.UserControl

End Class
