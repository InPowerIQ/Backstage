'===============================================================================================================================================
'' Purpose : To Set up Datalys Codes for a Sport Actions

''   Who                    When                What  
'' ----------            -----------           -------
''  Revathy.P             05-07-2015           Initial
''
''  Revathy.p             08-20-2015           Changed Connection String Configuration 
''
''  Revathy.p             01-10-2015           Changed Model Configuration in to DatalyscodeModel.
''
''  Revathy.p             10-05-2015           Make Change of Show / Hide Filter For single grid.
''
''  Manimaran.M           09-10-2015          To add Upload Function    
''
'' Revathy.p              11-02-2015           Changes for Upper Case,Small case characters 
''
''Manimaran.M             03-Feb-16            To add Order by in rgActivities.Change all code column from Radtextbox to Radnumerictextbox 
''
'' Surendar.R             13-Sep-16            To add style sheet 
'================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Web.Configuration


Partial Class ADS_DatalysCodes
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim InjuryMech, Act, Location, segevent, Position, ConQues, ConRes, Datasim, Outcomes As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsActivities.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsDataLocations.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsDataSegevents.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsDatalysInjury.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsDatalysSim.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsDataPositions.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsOutcomes.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsConcussions.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        edsResolutions.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "DatalysCodeModel")
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfSaveChanges.Value = ""
        hfRowSelect.Value = ""

    End Sub
    ''Added Orderby by Manimaran - 02-Feb-16
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDatalysFindList(ByVal sortExpression As String, ByVal code As String, ByVal desc As String) As System.Collections.Generic.IList(Of DatalysFind)
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daDatalysFind As New OracleDataAdapter
        Dim dsDatalysFind As New DataSet()
        Dim DatalysFindlist As New System.Collections.Generic.List(Of DatalysFind)
        Dim l_DatalysFind As New DatalysFind
        Dim query As String = String.Empty
        Dim whereCond As String = ""
        If code <> "" Then
            whereCond = "AND  UPPER(st.datalys_sport_code)  like ('" & UCase(Trim(code)) & "%' )"
        ElseIf desc <> "" Then
            whereCond = "AND  UPPER(st.description)  like('" & UCase(Trim(desc)) & "%' )"
        End If

        If whereCond <> "" Then
            query = " SELECT " & _
                        " st.datalys_sport_code   Scode" & _
                        " ,st.description          Sdesc" & _
                        " , st.sport_id            SID" & _
                    " FROM " & _
                        "student_sports st" & _
                    " WHERE " & _
                        " st.datalys_reporting_flag = 'Y' " & _
                        " AND st.datalys_sport_code IS NOT NULL " & _
                        whereCond & _
                    " ORDER BY " & _
                        " st.description "

            Try
                cmd = New OracleCommand(query, con)
                daDatalysFind.SelectCommand = cmd
                daDatalysFind.Fill(dsDatalysFind)

                For Each drPortal As DataRow In dsDatalysFind.Tables(0).Rows
                    l_DatalysFind = New DatalysFind
                    l_DatalysFind.DataCode = drPortal("Scode").ToString
                    l_DatalysFind.DataDesc = drPortal("Sdesc").ToString
                    l_DatalysFind.sportid = drPortal("SID").ToString
                    l_DatalysFind.ErrMsg = "SUCCESS"
                    DatalysFindlist.Add(l_DatalysFind)
                Next
            Catch ex As Exception
                l_DatalysFind = New DatalysFind
                l_DatalysFind.ErrMsg = ex.Message.Replace("""", "'")
                DatalysFindlist.Add(l_DatalysFind)
            Finally
                dsDatalysFind.Clear()
                daDatalysFind.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return DatalysFindlist
    End Function

    Public Class DatalysFind
        Private _DataCode As String
        Private _DataDesc As String
        Private _sportid As String
        Private _errMsg As String

        Public Property DataCode() As String
            Get
                Return Me._DataCode
            End Get
            Set(ByVal value As String)
                If Me._DataCode <> value Then
                    Me._DataCode = value
                End If
            End Set
        End Property

        Public Property DataDesc() As String
            Get
                Return Me._DataDesc
            End Get
            Set(ByVal value As String)
                If Me._DataDesc <> value Then
                    Me._DataDesc = value
                End If
            End Set
        End Property

        Public Property sportid() As String
            Get
                Return Me._sportid
            End Get
            Set(ByVal value As String)
                If Me._sportid <> value Then
                    Me._sportid = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        Dim sdr As OracleDataReader
        Try

            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                     " st.datalys_sport_code   Scode " & _
                                     " ,st.description          Sdesc " & _
                                     " , st.sport_id            SID " & _
                              " FROM " & _
                                    " student_sports st " & _
                              " WHERE " & _
                                    " st.sport_id =" & hfDatalysFind.Value

            con.Open()
            sdr = cmd.ExecuteReader()
            sdr.Read()
            Dim rtbDataCode As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbDataCode"), RadTextBox)
            Dim rtbName As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbName"), RadTextBox)
            rtbDataCode.Text = sdr("Scode").ToString
            rtbName.Text = sdr("Sdesc").ToString
            sdr.Close()

            rgActivities.Rebind()
            rgLocations.Rebind()
            rgSegevents.Rebind()
            rgPositions.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Datalys Codes")

        Finally
            sdr.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgActivities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgActivities.ItemCommand

        Dim CHKDatalysAct As CheckBox = DirectCast(e.Item.FindControl("CHKDatalysAct"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsActivities.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysAct.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsActivities.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysAct.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Act = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_ACT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Act = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgActivities.AllowFilteringByColumn = True
            ClearFilterExpression(rgActivities)
            rgActivities.Rebind()
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgActivities.AllowFilteringByColumn = False
            rgActivities.Rebind()
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgActivities)
        End If

        If e.CommandName = "InitInsert" Then
            rgActivities.AllowFilteringByColumn = False
            ClearFilterExpression(rgActivities)
            rgActivities.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgActivities.ClientSettings.Selecting.AllowRowSelect = False
            rgActivities.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgActivities.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgActivities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgActivities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgActivities.EditIndexes.Count > 0 Or rgActivities.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddAthletic As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAthletic"), LinkButton)
                lnkAddAthletic.Text = "Edit Activity : " + DataBinder.Eval(e.Item.DataItem, "ACTIVITY_CODE").ToString
                lnkAddAthletic.OnClientClick = "return false"
                lnkAddAthletic.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAthleticClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAthleticShowHideFilter"), LinkButton).Visible = False
            End If
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddAthletic"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAthleticShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAthleticClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgActivities.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbActvityCode As RadNumericTextBox = TryCast(edititem("ACTIVITY_CODE").FindControl("rntbActvityCode"), RadNumericTextBox)
                rntbActvityCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgActivities.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbActvityCode As RadNumericTextBox = TryCast(edititem("ACTIVITY_CODE").FindControl("rntbActvityCode"), RadNumericTextBox)
                rntbActvityCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgActivities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgActivities.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActivities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgActivities.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgActivities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgActivities.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsActivities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsActivities.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.SPORT_ID =" & If(hfDatalysFind.Value = "", "0", hfDatalysFind.Value)

        If rgActivities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgActivities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsActivities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsActivities.Inserted, edsActivities.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Act = DirectCast(e.Entity, DatalysCodesModel.DATALYS_ACTIVITIES).DAT_ACT_ID
        End If

    End Sub

    Protected Sub rgActivities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgActivities.PreRender
        If Act = "" Then
            If rgActivities.MasterTableView.Items.Count <> 0 And rgActivities.SelectedIndexes.Count = 0 And rgActivities.EditIndexes.Count = 0 And Not rgActivities.MasterTableView.IsItemInserted Then
                rgActivities.SelectedIndexes.Add(0)
                rgActivities.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgActivities.MasterTableView.FindItemByKeyValue("DAT_ACT_ID", Convert.ToInt32(Act)) IsNot Nothing Then
                rgActivities.MasterTableView.FindItemByKeyValue("DAT_ACT_ID", Convert.ToInt32(Act)).Selected = True
            End If
        End If

        If rgActivities.EditIndexes.Count > 0 Then
            rgActivities.EditItems(0).Selected = True
        End If

        If rgActivities.AllowFilteringByColumn Then
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgActivities.AllowFilteringByColumn Then
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgActivities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAthleticClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgLocations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLocations.ItemCommand
        Dim CHKDatalysLoc As CheckBox = DirectCast(e.Item.FindControl("CHKDatalysLoc"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsDataLocations.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysLoc.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsDataLocations.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysLoc.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgLocations.AllowFilteringByColumn = True
            ClearFilterExpression(rgLocations)
            rgLocations.Rebind()
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgLocations.AllowFilteringByColumn = False
            rgLocations.Rebind()
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLocations)
        End If

        If e.CommandName = "InitInsert" Then
            rgLocations.AllowFilteringByColumn = False
            ClearFilterExpression(rgLocations)
            rgLocations.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgLocations.ClientSettings.Selecting.AllowRowSelect = False
            rgLocations.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLocations.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgLocations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLocations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgLocations.EditIndexes.Count > 0 Or rgLocations.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddLocation As LinkButton = DirectCast(cmdItem.FindControl("lnkAddLocation"), LinkButton)
                lnkAddLocation.Text = "Edit Location : " + DataBinder.Eval(e.Item.DataItem, "LOCATION_CODE").ToString
                lnkAddLocation.OnClientClick = "return false"
                lnkAddLocation.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddLocationClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddLocationShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddLocation"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddLocationClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddLocationShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLocations.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportLocCode As RadNumericTextBox = TryCast(edititem("LOCATION_CODE").FindControl("rntbSportLocCode"), RadNumericTextBox)
                rntbSportLocCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLocations.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportLocCode As RadNumericTextBox = TryCast(edititem("LOCATION_CODE").FindControl("rntbSportLocCode"), RadNumericTextBox)
                rntbSportLocCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgLocations_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLocations.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLocations_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLocations.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLocations_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLocations.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDataLocations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDataLocations.Inserted, edsDataLocations.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Location = DirectCast(e.Entity, DatalysCodesModel.DATALYS_LOCATIONS).DAT_LOC_ID
        End If

    End Sub

    Protected Sub edsDataLocations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDataLocations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.SPORT_ID =" & If(hfDatalysFind.Value = "", "0", hfDatalysFind.Value)

        If rgLocations.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgLocations, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgLocations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLocations.PreRender
        If Location = "" Then
            If rgLocations.MasterTableView.Items.Count <> 0 And rgLocations.SelectedIndexes.Count = 0 And rgLocations.EditIndexes.Count = 0 And Not rgLocations.MasterTableView.IsItemInserted Then
                rgLocations.SelectedIndexes.Add(0)
                rgLocations.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgLocations.MasterTableView.FindItemByKeyValue("DAT_LOC_ID", Convert.ToInt32(Location)) IsNot Nothing Then
                rgLocations.MasterTableView.FindItemByKeyValue("DAT_LOC_ID", Convert.ToInt32(Location)).Selected = True
            End If
        End If

        If rgLocations.EditIndexes.Count > 0 Then
            rgLocations.EditItems(0).Selected = True
        End If

        If rgLocations.AllowFilteringByColumn Then
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgLocations.AllowFilteringByColumn Then
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLocations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddLocationClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgSegevents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSegevents.ItemCommand
        Dim CHKDatalySegevents As CheckBox = DirectCast(e.Item.FindControl("CHKDatalySegevents"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsDataSegevents.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalySegevents.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsDataSegevents.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalySegevents.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                segevent = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_SEG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            segevent = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSegevents.AllowFilteringByColumn = True
            ClearFilterExpression(rgSegevents)
            rgSegevents.Rebind()
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSegevents.AllowFilteringByColumn = False
            rgSegevents.Rebind()
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSegevents)
        End If

        If e.CommandName = "InitInsert" Then
            rgSegevents.AllowFilteringByColumn = False
            ClearFilterExpression(rgSegevents)
            rgSegevents.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgSegevents.ClientSettings.Selecting.AllowRowSelect = False
            rgSegevents.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSegevents.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgSegevents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSegevents.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSegevents.EditIndexes.Count > 0 Or rgSegevents.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkSegevents As LinkButton = DirectCast(cmdItem.FindControl("lnkSegevents"), LinkButton)
                lnkSegevents.Text = "Edit Segevent: " + DataBinder.Eval(e.Item.DataItem, "SEGEVENT_CODE").ToString
                lnkSegevents.OnClientClick = "return false"
                lnkSegevents.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkSegeventsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSegeventsShowHideFilter"), LinkButton).Visible = False
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkSegevents"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkSegeventsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkSegeventsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSegevents.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportSegCode As RadNumericTextBox = TryCast(edititem("SEGEVENT_CODE").FindControl("rntbSportSegCode"), RadNumericTextBox)
                rntbSportSegCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSegevents.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportSegCode As RadNumericTextBox = TryCast(edititem("SEGEVENT_CODE").FindControl("rntbSportSegCode"), RadNumericTextBox)
                rntbSportSegCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSegevents_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSegevents.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSegevents_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSegevents.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSegevents_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSegevents.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDataSegevents_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDataSegevents.Inserted, edsDataSegevents.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            segevent = DirectCast(e.Entity, DatalysCodesModel.DATALYS_SEGEVENTS).DAT_SEG_ID
        End If

    End Sub

    Protected Sub edsDataSegevents_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDataSegevents.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgSegevents.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSegevents, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.SPORT_ID =" & If(hfDatalysFind.Value = "", "0", hfDatalysFind.Value)
    End Sub

    Protected Sub rgSegevents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSegevents.PreRender
        If segevent = "" Then
            If rgSegevents.MasterTableView.Items.Count <> 0 And rgSegevents.SelectedIndexes.Count = 0 And rgSegevents.EditIndexes.Count = 0 And Not rgSegevents.MasterTableView.IsItemInserted Then
                rgSegevents.SelectedIndexes.Add(0)
                rgSegevents.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgSegevents.MasterTableView.FindItemByKeyValue("DAT_SEG_ID", Convert.ToInt32(segevent)) IsNot Nothing Then
                rgSegevents.MasterTableView.FindItemByKeyValue("DAT_SEG_ID", Convert.ToInt32(segevent)).Selected = True
            End If
        End If

        If rgSegevents.EditIndexes.Count > 0 Then
            rgSegevents.EditItems(0).Selected = True
        End If

        If rgSegevents.AllowFilteringByColumn Then
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSegevents.AllowFilteringByColumn Then
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSegevents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSegeventsClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgPositions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPositions.ItemCommand
        Dim CHKDatalysPosition As CheckBox = DirectCast(e.Item.FindControl("CHKDatalysPosition"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsDataPositions.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysPosition.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsDataPositions.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysPosition.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Position = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_POS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Position = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPositions.AllowFilteringByColumn = True
            ClearFilterExpression(rgPositions)
            rgPositions.Rebind()
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgPositions.AllowFilteringByColumn = False
            rgPositions.Rebind()
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPositions)
        End If

        If e.CommandName = "InitInsert" Then
            rgPositions.AllowFilteringByColumn = False
            ClearFilterExpression(rgPositions)
            rgPositions.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPositions.ClientSettings.Selecting.AllowRowSelect = False
            rgPositions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPositions.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgPositions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPositions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPositions.EditIndexes.Count > 0 Or rgPositions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddPositions As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPositions"), LinkButton)
                lnkAddPositions.Text = "Edit Position: " + DataBinder.Eval(e.Item.DataItem, "POSITION_CODE").ToString
                lnkAddPositions.OnClientClick = "return false"
                lnkAddPositions.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddPositionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddPositionsShowHideFilter"), LinkButton).Visible = False
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPositions"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddPositionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddPositionsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPositions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportPosCode As RadNumericTextBox = TryCast(edititem("POSITION_CODE").FindControl("rntbSportPosCode"), RadNumericTextBox)
                rntbSportPosCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPositions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportPosCode As RadNumericTextBox = TryCast(edititem("POSITION_CODE").FindControl("rntbSportPosCode"), RadNumericTextBox)
                rntbSportPosCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPositions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPositions.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPositions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPositions.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDataPositions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDataPositions.Inserted, edsDataPositions.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Position = DirectCast(e.Entity, DatalysCodesModel.DATALYS_POSITIONS).DAT_POS_ID
        End If

    End Sub

    Protected Sub edsDataPositions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDataPositions.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPositions.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPositions, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.SPORT_ID =" & If(hfDatalysFind.Value = "", "0", hfDatalysFind.Value)

    End Sub

    Protected Sub rgPositions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPositions.PreRender
        If Position = "" Then
            If rgPositions.MasterTableView.Items.Count <> 0 And rgPositions.SelectedIndexes.Count = 0 And rgPositions.EditIndexes.Count = 0 And Not rgPositions.MasterTableView.IsItemInserted Then
                rgPositions.SelectedIndexes.Add(0)
                rgPositions.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPositions.MasterTableView.FindItemByKeyValue("DAT_POS_ID", Convert.ToInt32(Position)) IsNot Nothing Then
                rgPositions.MasterTableView.FindItemByKeyValue("DAT_POS_ID", Convert.ToInt32(Position)).Selected = True
            End If
        End If

        If rgPositions.EditIndexes.Count > 0 Then
            rgPositions.EditItems(0).Selected = True
        End If

        If rgPositions.AllowFilteringByColumn Then
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPositions.AllowFilteringByColumn Then
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPositions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddPositionsClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgInjMech_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjMech.ItemCommand
        Dim cbInjSpecDisplay As CheckBox = DirectCast(e.Item.FindControl("cbInjSpecDisplay"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsDatalysSim.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjSpecDisplay.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsDatalysSim.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjSpecDisplay.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgInjMech.AllowFilteringByColumn = True
            ClearFilterExpression(rgInjMech)
            rgInjMech.Rebind()
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgInjMech.AllowFilteringByColumn = False
            rgInjMech.Rebind()
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInjMech)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "Specific"
            rgInjMech.ClientSettings.Selecting.AllowRowSelect = False
            rgInjMech.Rebind()
        Else
            rgInjMech.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Datasim = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_SIM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Datasim = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgInjMech)
            rgInjMech.AllowFilteringByColumn = False
            ClearFilterExpression(rgInjMech)
            rgInjMech.MasterTableView.ClearSelectedItems()
        End If

    End Sub

    Protected Sub rgInjMech_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjMech.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgInjMech.EditIndexes.Count > 0 Or rgInjMech.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddinjmechSpec As LinkButton = DirectCast(cmdItem.FindControl("lnkAddinjmechSpec"), LinkButton)
                lnkAddinjmechSpec.Text = "Edit Injury Mechanism[Specific] : " + DataBinder.Eval(e.Item.DataItem, "DATALYS_SIM_CODE").ToString
                lnkAddinjmechSpec.OnClientClick = "return false"
                lnkAddinjmechSpec.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuryMechShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuryMechClearFilter"), LinkButton).Visible = False

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkInjuryMechShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuryMechClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjMech.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportInjCode As RadNumericTextBox = TryCast(edititem("DATALYS_SIM_CODE").FindControl("rntbSportInjCode"), RadNumericTextBox)
                rntbSportInjCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInjMech.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSportInjCode As RadNumericTextBox = TryCast(edititem("DATALYS_SIM_CODE").FindControl("rntbSportInjCode"), RadNumericTextBox)
                rntbSportInjCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgInjMech_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInjMech.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjMech_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInjMech.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjMech_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInjMech.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDatalysSim_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDatalysSim.Inserted, edsDatalysSim.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Datasim = DirectCast(e.Entity, DatalysCodesModel.DATALYS_SIM).DAT_SIM_ID
        End If

    End Sub

    Protected Sub edsDatalysSim_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDatalysSim.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += String.Format(" it.SPORT_ID = {0} AND it.DAT_INJ_MEC_ID = {1}", If(hfDatalysFind.Value = "", "0", hfDatalysFind.Value), If(rgInjuryMechanisms.SelectedValue Is Nothing, "0", rgInjuryMechanisms.SelectedValue))

        If rgInjMech.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInjMech, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgInjMech_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjMech.PreRender
        If rgInjMech.AllowFilteringByColumn Then
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInjMech.AllowFilteringByColumn Then
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjMech.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryMechClearFilter"), LinkButton).Visible = False
        End If

        If Datasim = "" Then
            If rgInjMech.MasterTableView.Items.Count <> 0 And rgInjMech.SelectedIndexes.Count = 0 And rgInjMech.EditIndexes.Count = 0 And Not rgInjMech.MasterTableView.IsItemInserted Then
                rgInjMech.SelectedIndexes.Add(0)
                rgInjMech.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgInjMech.MasterTableView.FindItemByKeyValue("DAT_SIM_ID", Convert.ToInt32(Datasim)) IsNot Nothing Then
                rgInjMech.MasterTableView.FindItemByKeyValue("DAT_SIM_ID", Convert.ToInt32(Datasim)).Selected = True
            End If
        End If

    End Sub

    Protected Sub rgInjuryMechanisms_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInjuryMechanisms.ItemCommand

        Dim cbInjDisplay As CheckBox = DirectCast(e.Item.FindControl("cbInjDisplay"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsDatalysInjury.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjDisplay.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsDatalysInjury.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbInjDisplay.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "General"
            rgInjuryMechanisms.ClientSettings.Selecting.AllowRowSelect = False
            rgInjuryMechanisms.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInjuryMechanisms.ClientSettings.Selecting.AllowRowSelect = True
            rgInjuryMechanisms.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RowClick" Then
            InjuryMech = ""
            rgInjMech.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgInjuryMechanisms.AllowFilteringByColumn = False
            ClearFilterExpression(rgInjuryMechanisms)
            rgInjuryMechanisms.MasterTableView.ClearSelectedItems()
            rgInjMech.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                InjuryMech = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_INJ_MEC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            InjuryMech = ""
        End If

        'If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
        '    hfRowSelect.Value = "Yes"
        'End If

        If e.CommandName = "ShowFilter" Then
            rgInjuryMechanisms.AllowFilteringByColumn = True
            ClearFilterExpression(rgInjuryMechanisms)
            rgInjuryMechanisms.Rebind()
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgInjuryMechanisms.AllowFilteringByColumn = False
            rgInjuryMechanisms.Rebind()
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInjuryMechanisms)
        End If
    End Sub

    Protected Sub rgInjuryMechanisms_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInjuryMechanisms.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgInjuryMechanisms.EditIndexes.Count > 0 Or rgInjuryMechanisms.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddinjmech As LinkButton = DirectCast(cmdItem.FindControl("lnkAddinjmech"), LinkButton)
                lnkAddinjmech.Text = "Edit Injury Mechanism[General] : " + DataBinder.Eval(e.Item.DataItem, "DATALYS_INJ_MEC_CODE").ToString
                lnkAddinjmech.OnClientClick = "return false"
                lnkAddinjmech.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuryShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuryClearFilter"), LinkButton).Visible = False

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddinjmech"), LinkButton)
                linkInsbtn.OnClientClick = "return false"
                linkInsbtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkInjuryShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkInjuryClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInjuryMechanisms.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbInjCode As RadTextBox = TryCast(edititem("DATALYS_INJ_MEC_CODE").FindControl("rtbInjCode"), RadTextBox)
                rtbInjCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInjuryMechanisms.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbInjCode As RadTextBox = TryCast(edititem("DATALYS_INJ_MEC_CODE").FindControl("rtbInjCode"), RadTextBox)
                rtbInjCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgInjuryMechanisms_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInjuryMechanisms.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjuryMechanisms_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInjuryMechanisms.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInjuryMechanisms_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInjuryMechanisms.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDatalysInjury_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDatalysInjury.Inserted, edsDatalysInjury.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            InjuryMech = DirectCast(e.Entity, DatalysCodesModel.DATALYS_INJURY_MECHANISMS).DAT_INJ_MEC_ID
        End If

    End Sub

    Protected Sub edsDatalysInjury_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDatalysInjury.Selecting
        If rgInjuryMechanisms.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInjuryMechanisms, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgInjuryMechanisms_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInjuryMechanisms.PreRender
        If InjuryMech = "" Then
            If rgInjuryMechanisms.MasterTableView.Items.Count <> 0 And rgInjuryMechanisms.SelectedIndexes.Count = 0 And rgInjuryMechanisms.EditIndexes.Count = 0 And Not rgInjuryMechanisms.MasterTableView.IsItemInserted Then
                rgInjuryMechanisms.SelectedIndexes.Add(0)
                rgInjuryMechanisms.MasterTableView.Items(0).Selected = True
                rgInjuryMechanisms.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                rgInjMech.Rebind()

            End If
        Else
            If rgInjuryMechanisms.MasterTableView.FindItemByKeyValue("DAT_INJ_MEC_ID", Convert.ToInt32(InjuryMech)) IsNot Nothing Then
                rgInjuryMechanisms.MasterTableView.FindItemByKeyValue("DAT_INJ_MEC_ID", Convert.ToInt32(InjuryMech)).Selected = True
            End If
        End If

        If rgInjuryMechanisms.SelectedIndexes.Count = 0 Then
            rgInjMech.Rebind()
        End If

        If rgInjuryMechanisms.EditItems.Count <> 0 Then
            rgInjuryMechanisms.SelectedIndexes.Add(rgInjuryMechanisms.EditItems.Item(0).ItemIndex)
            rgInjuryMechanisms.MasterTableView.Items(rgInjuryMechanisms.EditItems.Item(0).ItemIndex).Selected = True
            rgInjuryMechanisms.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgInjuryMechanisms.AllowFilteringByColumn Then
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgInjuryMechanisms.AllowFilteringByColumn Then
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInjuryMechanisms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkInjuryClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgConcussion_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgConcussion.ItemCommand
        Dim CHKDatalysConcussion As CheckBox = DirectCast(e.Item.FindControl("CHKDatalysConcussion"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsConcussions.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysConcussion.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsConcussions.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKDatalysConcussion.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ConQues = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_CONC_QUES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ConQues = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgConcussion.AllowFilteringByColumn = True
            ClearFilterExpression(rgConcussion)
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgConcussion.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgConcussion.AllowFilteringByColumn = False
            rgConcussion.Rebind()
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgConcussion)
        End If

        If e.CommandName = "InitInsert" Then
            rgConcussion.AllowFilteringByColumn = False
            ClearFilterExpression(rgConcussion)
            rgConcussion.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgConcussion.ClientSettings.Selecting.AllowRowSelect = False
            rgConcussion.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgConcussion.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgConcussion_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgConcussion.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgConcussion.EditIndexes.Count > 0 Or rgConcussion.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddConcussion As LinkButton = DirectCast(cmdItem.FindControl("lnkAddConcussion"), LinkButton)
                lnkAddConcussion.Text = "Edit Concussion Question: " + DataBinder.Eval(e.Item.DataItem, "CONC_CODE").ToString
                lnkAddConcussion.OnClientClick = "return false"
                lnkAddConcussion.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkConClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddConcussion"), LinkButton)
                linkInsbtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkConShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgConcussion.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbconCode As RadTextBox = TryCast(edititem("CONC_CODE").FindControl("rtbconCode"), RadTextBox)
                rtbconCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgConcussion.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbConDesription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbConDesription"), RadTextBox)
                rtbConDesription.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgConcussion_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgConcussion.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgConcussion_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgConcussion.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgConcussion_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgConcussion.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsConcussions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsConcussions.Selecting
        If rgConcussion.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgConcussion, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsConcussions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsConcussions.Inserted, edsConcussions.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            ConQues = DirectCast(e.Entity, DatalysCodesModel.DATALYS_CONC_QUESTIONS).DAT_CONC_QUES_ID
        End If

    End Sub

    Protected Sub rgConcussion_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgConcussion.PreRender
        If ConQues = "" Then
            If rgConcussion.MasterTableView.Items.Count <> 0 And rgConcussion.SelectedIndexes.Count = 0 And rgConcussion.EditIndexes.Count = 0 And Not rgConcussion.MasterTableView.IsItemInserted Then
                rgConcussion.SelectedIndexes.Add(0)
                rgConcussion.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgConcussion.MasterTableView.FindItemByKeyValue("DAT_CONC_QUES_ID", Convert.ToInt32(ConQues)) IsNot Nothing Then
                rgConcussion.MasterTableView.FindItemByKeyValue("DAT_CONC_QUES_ID", Convert.ToInt32(ConQues)).Selected = True
            End If
        End If

        If rgConcussion.EditIndexes.Count > 0 Then
            rgConcussion.EditItems(0).Selected = True
        End If

        If rgConcussion.AllowFilteringByColumn Then
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgConcussion.AllowFilteringByColumn Then
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgConcussion.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgResolutions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgResolutions.ItemCommand
        Dim CHKResDisp As CheckBox = DirectCast(e.Item.FindControl("CHKResDisp"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsResolutions.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKResDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsResolutions.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKResDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ConRes = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_CONC_RES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ConRes = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgResolutions.AllowFilteringByColumn = True
            ClearFilterExpression(rgResolutions)
            rgResolutions.Rebind()
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgResolutions.AllowFilteringByColumn = False
            rgResolutions.Rebind()
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgResolutions)
        End If

        If e.CommandName = "InitInsert" Then
            rgResolutions.AllowFilteringByColumn = False
            ClearFilterExpression(rgResolutions)
            rgResolutions.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgResolutions.ClientSettings.Selecting.AllowRowSelect = False
            rgResolutions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgResolutions.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgResolutions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgResolutions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgResolutions.EditIndexes.Count > 0 Or rgResolutions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkResolutions As LinkButton = DirectCast(cmdItem.FindControl("lnkResolutions"), LinkButton)
                lnkResolutions.Text = "Edit Resolution : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                lnkResolutions.OnClientClick = "return false"
                lnkResolutions.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkResolutionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkResolutionsShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkResolutions"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkResolutionsShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkResolutionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgResolutions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbResDesription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbResDesription"), RadTextBox)
                rtbResDesription.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgResolutions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbResDesription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbResDesription"), RadTextBox)
                rtbResDesription.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgResolutions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgResolutions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgResolutions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgResolutions.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgResolutions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgResolutions.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsResolutions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsResolutions.Inserted, edsResolutions.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            ConRes = DirectCast(e.Entity, DatalysCodesModel.DATALYS_CONC_RESOLUTIONS).DAT_CONC_RES_ID
        End If

    End Sub

    Protected Sub edsOutcomes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOutcomes.Selecting
        If rgOutcomes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgOutcomes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgResolutions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgResolutions.PreRender
        If ConRes = "" Then
            If rgResolutions.MasterTableView.Items.Count <> 0 And rgResolutions.SelectedIndexes.Count = 0 And rgResolutions.EditIndexes.Count = 0 And Not rgResolutions.MasterTableView.IsItemInserted Then
                rgResolutions.SelectedIndexes.Add(0)
                rgResolutions.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgResolutions.MasterTableView.FindItemByKeyValue("DAT_CONC_RES_ID", Convert.ToInt32(ConRes)) IsNot Nothing Then
                rgResolutions.MasterTableView.FindItemByKeyValue("DAT_CONC_RES_ID", Convert.ToInt32(ConRes)).Selected = True
            End If
        End If

        If rgResolutions.EditIndexes.Count > 0 Then
            rgResolutions.EditItems(0).Selected = True
        End If

        If rgResolutions.AllowFilteringByColumn Then
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgResolutions.AllowFilteringByColumn Then
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgResolutions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkResolutionsClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgOutcomes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOutcomes.ItemCommand
        Dim CHKDatalysreturnReq As CheckBox = DirectCast(e.Item.FindControl("CHKDatalysreturnReq"), CheckBox)
        Dim CHKDatalysTermFlag As CheckBox = DirectCast(e.Item.FindControl("CHKDatalysTermFlag"), CheckBox)
        Dim CHKOutComeDisp As CheckBox = DirectCast(e.Item.FindControl("CHKOutComeDisp"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsOutcomes.InsertParameters("RETURN_DATE_REQ_FLAG").DefaultValue = IIf(CHKDatalysreturnReq.Checked = True, "Y", "N")
            edsOutcomes.InsertParameters("TERMINATED_FLAG").DefaultValue = IIf(CHKDatalysTermFlag.Checked = True, "Y", "N")
            edsOutcomes.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKOutComeDisp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsOutcomes.UpdateParameters("RETURN_DATE_REQ_FLAG").DefaultValue = IIf(CHKDatalysreturnReq.Checked = True, "Y", "N")
            edsOutcomes.UpdateParameters("TERMINATED_FLAG").DefaultValue = IIf(CHKDatalysTermFlag.Checked = True, "Y", "N")
            edsOutcomes.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(CHKOutComeDisp.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Outcomes = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DAT_OUTCOME_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Outcomes = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgOutcomes.AllowFilteringByColumn = True
            ClearFilterExpression(rgOutcomes)
            rgOutcomes.Rebind()
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgOutcomes.AllowFilteringByColumn = False
            rgOutcomes.Rebind()
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOutcomes)
        End If

        If e.CommandName = "InitInsert" Then
            rgOutcomes.AllowFilteringByColumn = False
            ClearFilterExpression(rgOutcomes)
            rgOutcomes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgOutcomes.ClientSettings.Selecting.AllowRowSelect = False
            rgOutcomes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgOutcomes.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgOutcomes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOutcomes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgOutcomes.EditIndexes.Count > 0 Or rgOutcomes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddOutcomes As LinkButton = DirectCast(cmdItem.FindControl("lnkAddOutcomes"), LinkButton)
                lnkAddOutcomes.Text = "Edit Outcome: " + DataBinder.Eval(e.Item.DataItem, "OUTCOME_CODE").ToString
                lnkAddOutcomes.OnClientClick = "return false"
                lnkAddOutcomes.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOutcomesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOutcomesClearFilter"), LinkButton).Visible = False

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddOutcomes"), LinkButton)
                linkInsbtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkOutcomesShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOutcomesClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOutcomes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEDispSeq As RadTextBox = TryCast(edititem("OUTCOME_CODE").FindControl("rtbEDispSeq"), RadTextBox)
                rtbEDispSeq.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOutcomes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEDispSeq As RadTextBox = TryCast(edititem("OUTCOME_CODE").FindControl("rtbEDispSeq"), RadTextBox)
                rtbEDispSeq.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgOutcomes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOutcomes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOutcomes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOutcomes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOutcomes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOutcomes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsResolutions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsResolutions.Selecting
        If rgResolutions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgResolutions, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsOutcomes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOutcomes.Inserted, edsOutcomes.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                rampGeneralLists.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                rampGeneralLists.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            Outcomes = DirectCast(e.Entity, DatalysCodesModel.DATALYS_OUTCOMES).DAT_OUTCOME_ID
        End If

    End Sub

    Protected Sub rgOutcomes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOutcomes.PreRender
        If Outcomes = "" Then
            If rgOutcomes.MasterTableView.Items.Count <> 0 And rgOutcomes.SelectedIndexes.Count = 0 And rgOutcomes.EditIndexes.Count = 0 And Not rgOutcomes.MasterTableView.IsItemInserted Then
                rgOutcomes.SelectedIndexes.Add(0)
                rgOutcomes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgOutcomes.MasterTableView.FindItemByKeyValue("DAT_OUTCOME_ID", Convert.ToInt32(Outcomes)) IsNot Nothing Then
                rgOutcomes.MasterTableView.FindItemByKeyValue("DAT_OUTCOME_ID", Convert.ToInt32(Outcomes)).Selected = True
            End If
        End If

        If rgOutcomes.EditIndexes.Count > 0 Then
            rgOutcomes.EditItems(0).Selected = True
        End If


        If rgOutcomes.AllowFilteringByColumn Then
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesClearFilter"), LinkButton).Visible = True
        ElseIf Not rgOutcomes.AllowFilteringByColumn Then
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOutcomes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOutcomesClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each DataImportCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf DataImportCol Is GridTemplateColumn Then
                Dim DataImportClmn As GridTemplateColumn = TryCast(DataImportCol, GridTemplateColumn)
                DataImportClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rtsDataLists_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsDataLists.TabClick
        If rtsDataLists.SelectedIndex = 0 Then
            rgActivities.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 1 Then
            rgLocations.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 2 Then
            rgSegevents.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 3 Then
            rgPositions.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 4 Then
            rgInjuryMechanisms.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 5 Then
            rgConcussion.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 6 Then
            rgResolutions.Rebind()
        ElseIf rtsDataLists.SelectedIndex = 7 Then
            rgOutcomes.Rebind()
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgActivities.MasterTableView.GetColumn("ACTIVITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgActivities.MasterTableView.GetColumn("ACTIVITY_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgActivities.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgLocations.MasterTableView.GetColumn("LOCATION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgLocations.MasterTableView.GetColumn("LOCATION_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgLocations.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgSegevents.MasterTableView.GetColumn("SEGEVENT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgSegevents.MasterTableView.GetColumn("SEGEVENT_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSegevents.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgPositions.MasterTableView.GetColumn("POSITION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPositions.MasterTableView.GetColumn("POSITION_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPositions.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgInjuryMechanisms.MasterTableView.GetColumn("DATALYS_INJ_MEC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuryMechanisms.MasterTableView.GetColumn("DATALYS_INJ_MEC_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjuryMechanisms.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgInjMech.MasterTableView.GetColumn("DATALYS_SIM_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgInjMech.MasterTableView.GetColumn("DATALYS_SIM_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInjMech.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgConcussion.MasterTableView.GetColumn("CONC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgConcussion.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgConcussion.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgResolutions.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgResolutions.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgOutcomes.MasterTableView.GetColumn("OUTCOME_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOutcomes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOutcomes.MasterTableView.GetColumn("RETURN_DATE_REQ_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOutcomes.MasterTableView.GetColumn("TERMINATED_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOutcomes.MasterTableView.GetColumn("FROM_DAYS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgOutcomes.MasterTableView.GetColumn("TO_DAYS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgOutcomes.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
