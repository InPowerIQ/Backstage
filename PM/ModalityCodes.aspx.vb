'===================================================================
'' Purpose : Modality Codes Setup
''==================================================================
''   Who                When                        What
''  --------          ------------              --------------
''  Sruthi G          19-Apr-2018               Initial
''
''  Sruthi G          21-June-2019              Fixed connection String issue
''
''  Poorna K          13-Apr-2020               Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''==================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class PM_ModalityCodes
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim SelModCodeId As String
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsModalityCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCPT(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                        " prc_id " & _
                        " , prc_code " & _
                    " FROM " & _
                        " procedure_codes " & _
                    " WHERE " & _
                        " NOT EXISTS ( SELECT 1 FROM edi_modality_codes WHERE edi_mod_code = prc_code )" & _
                        " AND prc_code LIKE '" + context("matchStr").ToString.ToUpper & "%'" & _
                    " ORDER BY " & _
                        " prc_code "


            Dim con As New OracleConnection
            Dim l_connStr As New ConnString
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCPT As New OracleDataAdapter(cmd)
            Dim dtCPT As New DataTable()

            Try
                con.Open()
                daCPT.Fill(dtCPT)

                For Each dtRow As DataRow In dtCPT.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("prc_code").ToString()
                    itemData.Value = dtRow("prc_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtCPT.Dispose()
                daCPT.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rgModalityCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgModalityCode.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim ModalityCodes, ModCodeId, mode As String

        If e.CommandName = "RebindGrid" Then
            rgModalityCode.Rebind()
        End If
        If e.CommandName = "InitInsert" Then
            rgModalityCode.MasterTableView.GetColumn("EditCommandColumn").Visible = True
            'rgModalityCode.MasterTableView.FindControl("rcbModalityCodes").Focus()
        End If
        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Then
            rgModalityCode.MasterTableView.GetColumn("EditCommandColumn").Visible = False
        End If
        If e.CommandName = "PerformInsert" Then
            mode = "INSERT"
            ModalityCodes = TryCast(edititem.FindControl("rcbModalityCodes"), RadComboBox).Text
            Insert_Update_Delete(ModCodeId, ModalityCodes, mode)
        ElseIf e.CommandName = "Delete" Then
            ModCodeId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("edi_mod_code_id").ToString
            mode = "DELETE"
            ModalityCodes = ""
            Insert_Update_Delete(ModCodeId, ModalityCodes, mode)
            rgModalityCode.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgModalityCode.AllowFilteringByColumn = True
            modalityClearFilter(rgModalityCode)
            rgModalityCode.Rebind()
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgModalityCode.AllowFilteringByColumn = False
            rgModalityCode.Rebind()
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            modalityClearFilter(rgModalityCode)
        End If
    End Sub

    Protected Sub Insert_Update_Delete(ByVal ModalityCodeId As String, ByVal ModalityCodes As String, ByVal Mode As String)
        Dim l_OracleConnStr As New ConnString
        Dim ErrMsg, ModCodeId As New OracleParameter
        Dim query As String = ""

        Try
            con.ConnectionString = (l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " DECLARE " & _
                        " l_err_point NUMBER := 0 ;" & _
                    " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                            " l_err_point := 1 ; " & _
                                " INSERT INTO " & _
                                    " edi_modality_codes ( " & _
                                        " edi_mod_code " & _
                                " ) " & _
                                " VALUES ( " & _
                                    " :P_MODALITY_CODE " & _
                                " )" & _
                                "RETURNING " & _
                                    " edi_mod_code_id " & _
                                " INTO " & _
                                    " :P_EDI_MOD_CODE_ID ; " & _
                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                " l_err_point := 2 ;" & _
                                " DELETE FROM edi_modality_codes WHERE edi_mod_code_id = :P_EDI_MOD_CODE_ID ;" & _
                            " END IF ;" & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN EDI_MODALITY_CODES - ' || SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            ModCodeId = New OracleParameter("P_EDI_MOD_CODE_ID", OracleType.Number, 10)
            ModCodeId.Direction = Data.ParameterDirection.InputOutput
            If Mode = "DELETE" Then
                ModCodeId.Value = ModalityCodeId
            Else
                ModCodeId.Value = DBNull.Value
            End If
            cmd.Parameters.Add(ModCodeId)

            cmd.Parameters.Add("P_MODALITY_CODE", OracleType.VarChar, 10).Value = IIf(ModalityCodes <> "", ModalityCodes, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString())
            Else
                rgModalityCode.Rebind()
                If Mode = "DELETE" Then
                    SelModCodeId = ""
                Else
                    SelModCodeId = ModCodeId.Value
                End If


            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString().Replace("""", "'"))
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    Protected Sub rgModalityCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgModalityCode.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim cmdItem As GridCommandItem = DirectCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            If Not e.Item.IsInEditMode Then
                imgEdit.Visible = False
            End If
            If rgModalityCode.EditIndexes.Count > 0 Or rgModalityCode.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgModalityCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbModalityCodes As RadComboBox = TryCast(edititem.FindControl("rcbModalityCodes"), RadComboBox)
                rcbModalityCodes.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub modalityClearFilter(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgModalityCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgModalityCode.PreRender
        If SelModCodeId <> "" Then
            If rgModalityCode.MasterTableView.FindItemByKeyValue("edi_mod_code_id", Convert.ToDecimal(SelModCodeId)) IsNot Nothing Then
                rgModalityCode.MasterTableView.FindItemByKeyValue("edi_mod_code_id", Convert.ToDecimal(SelModCodeId)).Selected = True
            End If
        ElseIf rgModalityCode.SelectedValue Is Nothing And rgModalityCode.Items.Count > 0 Then
            rgModalityCode.MasterTableView.Items(0).Selected = True
        End If

        If rgModalityCode.AllowFilteringByColumn Then
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgModalityCode.AllowFilteringByColumn Then
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgModalityCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModalityClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class