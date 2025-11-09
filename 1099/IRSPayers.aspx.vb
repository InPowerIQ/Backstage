'=====================================================================================
'' Purpose : To Create a IRS Payers

''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi                01-Feb-2016            Initial
''
'' Santhi                30-Mar-2016            Check Whether current filter value="" in page prerender event.
''
'' Vignesh               12-Sep-2016            Added Stylesheet Link.
''
'' Sangeetha M           08-Apr-2020            Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                              , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'====================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class _1099_IRSPayers
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim USER_CAN_UPDATE As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsIRSPayers.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "IRSSetupModel")
        edsAssgBnkAcc.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "IRSSetupModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

    End Sub

    Protected Sub edsIRSPayers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsIRSPayers.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
        End If

        If hfIRSPayerID.Value <> "" Then
            rdfIRSPayers.IsItemInserted = False
        End If
        e.DataSource.Where += "it.IRS_PAYER_ID= " & IIf(hfIRSPayerID.Value = "", "0", hfIRSPayerID.Value)
    End Sub

    Protected Sub rdfIRSPayers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfIRSPayers.ItemCommand
        Dim cbGenerate As CheckBox = DirectCast(e.DataFormItem.FindControl("cbGenerate"), CheckBox)
        Dim cbTransAgent As CheckBox = DirectCast(e.DataFormItem.FindControl("cbTransAgent"), CheckBox)
        Dim cbForeignCorp As CheckBox = DirectCast(e.DataFormItem.FindControl("cbForeignCorp"), CheckBox)
        Dim cbCombinedFiler As CheckBox = DirectCast(e.DataFormItem.FindControl("cbCombinedFiler"), CheckBox)
        Dim cbUserCanUpdate As CheckBox = DirectCast(e.DataFormItem.FindControl("cbUserCanUpdate"), CheckBox)
        If e.CommandName = "InitInsert" Then
            hfIRSPayerID.Value = ""
        End If

        If e.CommandName = "PerformInsert" Then
            edsIRSPayers.InsertParameters("GENERATE_FLAG").DefaultValue = IIf(cbGenerate.Checked = True, "Y", "N")
            edsIRSPayers.InsertParameters("TRANSFER_AGENT_INDICATOR").DefaultValue = IIf(cbTransAgent.Checked = True, "Y", "N")
            edsIRSPayers.InsertParameters("COMBINED_FILER").DefaultValue = IIf(cbCombinedFiler.Checked = True, "Y", "N")
            edsIRSPayers.InsertParameters("FOREIGN_CORP_FLAG").DefaultValue = IIf(cbForeignCorp.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsIRSPayers.UpdateParameters("GENERATE_FLAG").DefaultValue = IIf(cbGenerate.Checked = True, "Y", "N")
            edsIRSPayers.UpdateParameters("TRANSFER_AGENT_INDICATOR").DefaultValue = IIf(cbTransAgent.Checked = True, "Y", "N")
            edsIRSPayers.UpdateParameters("COMBINED_FILER").DefaultValue = IIf(cbCombinedFiler.Checked = True, "Y", "N")
            edsIRSPayers.UpdateParameters("FOREIGN_CORP_FLAG").DefaultValue = IIf(cbForeignCorp.Checked = True, "Y", "N")
            edsIRSPayers.UpdateParameters("USER_CAN_UPDATE").DefaultValue = IIf(cbUserCanUpdate.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Delete" Then
            If cbUserCanUpdate.Checked = False Then
                USER_CAN_UPDATE = "N"
            End If
        End If
    End Sub

    Protected Sub rdfIRSPayers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfIRSPayers.ItemDataBound
        If TypeOf e.Item Is RadDataFormEditableItem AndAlso e.Item.IsInEditMode Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)

            If TryCast(edititem.FindControl("cbUserCanUpdate"), CheckBox).Checked = False Then
                USER_CAN_UPDATE = "N"
                TryCast(edititem.FindControl("rbUpdate"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbCancel"), RadButton).Visible = False
            End If

        End If
    End Sub

    Protected Sub rdfIRSPayers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfIRSPayers.PreRender
        If hfIRSPayerID.Value = "" Then
            rdfIRSPayers.IsItemInserted = True
            rdfIRSPayers.Rebind()
        End If

        If rdfIRSPayers.Items.Count > 0 Then
            rdfIRSPayers.Items(0).FireCommandEvent("Edit", "")
            rdfIRSPayers.Rebind()
            rgAssgBnkAcc.Rebind()
        Else
            If Not rdfIRSPayers.IsItemInserted Then
                rdfIRSPayers.IsItemInserted = True
                rdfIRSPayers.Rebind()
            End If
        End If

    End Sub

    Protected Sub edsIRSPayers_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayers.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfIRSPayerID.Value = ""
        End If
    End Sub

    Protected Sub edsIRSPayers_Deleting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayers.Deleting
        If e.Exception Is Nothing Then
            If USER_CAN_UPDATE = "N" Then
                RadAjaxManager.GetCurrent(Me).Alert("You can not delete this Payer Record as it used/sent to IRS.")
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub edsIRSPayers_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayers.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfIRSPayerID.Value = TryCast(e.Entity, IRSSetupModel.IRS_PAYERS).IRS_PAYER_ID
        End If
    End Sub

    Protected Sub edsIRSPayers_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayers.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayers(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Payers)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPayers As New OracleDataAdapter
        Dim dsPayers As New DataSet()
        Dim Payers As New System.Collections.Generic.List(Of Payers)
        Dim l_Payers As New Payers
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If sortExpression <> "" Then
            sortExpression = sortExpression
        Else
            sortExpression = "ip.first_payer_name "
        End If
        If filterExpression <> "" Then
            Try
                query = " SELECT " & _
                                 " ip.irs_payer_id              IRSPayerID " & _
                                 " ,ip.pay_tin		            PayTIN " & _
                                 " ,ip.irs_year		            IrsYear " & _
                                 " ,ip.first_payer_name	        FirstPayerName " & _
                                 " ,ip.second_payer_name	    SecondPayerName " & _
                        " FROM " & _
                                " irs_payers    ip " & _
                        " WHERE 1 = 1 " & filterExpression.ToUpper & _
                        " ORDER BY " & _
                                sortExpression

                cmd = New OracleCommand(query, con)
                daPayers.SelectCommand = cmd
                daPayers.Fill(dsPayers)

                For Each drPayers As DataRow In dsPayers.Tables(0).Rows
                    l_Payers = New Payers
                    l_Payers.IRSPayerID = drPayers("IRSPayerID").ToString
                    l_Payers.PayTIN = drPayers("PayTIN").ToString
                    l_Payers.IrsYear = drPayers("IrsYear").ToString
                    l_Payers.FirstPayerName = drPayers("FirstPayerName").ToString
                    l_Payers.SecondPayerName = drPayers("SecondPayerName").ToString

                    l_Payers.ErrMsg = "SUCCESS"
                    Payers.Add(l_Payers)
                Next
            Catch ex As Exception
                l_Payers = New Payers
                l_Payers.ErrMsg = ex.Message.ToString.Replace("""", "'")
                Payers.Add(l_Payers)
            Finally
                dsPayers.Clear()
                daPayers.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return Payers
    End Function

    Protected Sub btnClick_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClick.Click
        Try
            rdfIRSPayers.Rebind()
            rgAssgBnkAcc.Rebind()
        Catch ex As Exception
            ramIRSPayers.Alert(ex.Message)
        End Try
    End Sub

    Protected Sub rgAssgBnkAcc_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAssgBnkAcc.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("BANK_ACCOUNTS.BNK_ACC_CODE")
            newValues.Remove("BANK_ACCOUNTS.DESCRIPTION")
            newValues.Remove("ADDRESS")
        End If

        If e.CommandName = "ShowFilter" Then
            rgAssgBnkAcc.AllowFilteringByColumn = True
            ClearFilter(rgAssgBnkAcc)
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAssgBnkAcc.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAssgBnkAcc.AllowFilteringByColumn = False
            ClearFilter(rgAssgBnkAcc)
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAssgBnkAcc.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgAssgBnkAcc)
        End If
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each FltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FltrCoulmn Is GridBoundColumn Then
                Dim Column As GridBoundColumn = TryCast(FltrCoulmn, GridBoundColumn)
                Column.CurrentFilterValue = String.Empty
            End If
            If TypeOf FltrCoulmn Is GridTemplateColumn Then
                Dim Column As GridTemplateColumn = TryCast(FltrCoulmn, GridTemplateColumn)
                Column.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAssgBnkAcc_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAssgBnkAcc.PreRender
        If rgAssgBnkAcc.AllowFilteringByColumn Then
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAssgBnkAcc.AllowFilteringByColumn Then
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAssgBnkAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAssgBnkAcc_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAssgBnkAcc.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return imgDelete_OnClientClick(this,'{0}')", TryCast(dataItem.FindControl("lblAccCode"), Label).Text)
            End If

            Dim query As String
            Dim ErrMsg, Address As OracleParameter
            Dim cmd As New OracleCommand

            query = " DECLARE " & _
                        " l_str VARCHAR2(100) := NULL; " & _
                    " BEGIN " & _
                        " SELECT " & _
                              " SUBSTR(a.address_1,1,40)||','||a.city||','||a.state||''||a.zip " & _
                        " INTO " & _
                              " l_str " & _
                        " FROM " & _
                              " addresses     a " & _
                              " JOIN address_types  aat  ON (aat.add_type_id=a.add_type_id) " & _
                        " WHERE " & _
                              " aat.add_type_code = 'LOCATION' " & _
                              " AND a.bnk_acc_id = :P_BNK_ACC_ID ;" & _
                        " :P_ADDRESS := l_str ; " & _
                        " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                        " WHEN NO_DATA_FOUND THEN " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                            " :P_ADDRESS := NULL ;" & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := SQLERRM ; " & _
                    " END ; "

            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = TryCast(e.Item, GridDataItem).GetDataKeyValue("BNK_ACC_ID")
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                Address = New OracleParameter("P_ADDRESS", OracleType.Char, 2000)
                Address.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(Address)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                Address.Value = Address.Value.ToString().Trim()
                If ErrMsg.Value = "SUCCESS" Then
                    TryCast(e.Item.FindControl("lblAddress"), Label).Text = Address.Value.ToString()
                Else
                    ramIRSPayers.Alert(ErrMsg.Value)
                End If
            Catch ex As Exception
                ramIRSPayers.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            If USER_CAN_UPDATE = "N" Then
                rgAssgBnkAcc.MasterTableView.GetColumn("Delete").Visible = False
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lblTitle"), Label).Visible = True
            Else
                rgAssgBnkAcc.MasterTableView.GetColumn("Delete").Visible = True
            End If
        End If
    End Sub

    Protected Sub edsAssgBnkAcc_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAssgBnkAcc.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgAssgBnkAcc.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAssgBnkAcc, e.DataSource.Where).ToUpper
        End If


        e.DataSource.Where += "it.IRS_PAYER_ID= " & IIf(hfIRSPayerID.Value = "", "0", hfIRSPayerID.Value)
    End Sub

    Protected Sub edsAssgBnkAcc_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAssgBnkAcc.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        rgAssgBnkAcc.MasterTableView.FilterExpression = ""
        ClearFilter(rgAssgBnkAcc)
    End Sub

    Protected Sub edsAssgBnkAcc_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAssgBnkAcc.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function Check_IRS_Prints(ByVal IRSPayerID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim count As String
        Dim retVal As String = "SUCCESS"

        query = " SELECT count(*) FROM irs_prints WHERE irs_payer_id =:P_IRS_PAYER_ID "
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_IRS_PAYER_ID", OracleType.VarChar).Value = IRSPayerID
            count = cmd.ExecuteScalar

            If count > 0 Then
                retVal = "SUCCESS|" + count
            End If
        Catch ex As Exception
            retVal = "FAILURE|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBankAccounts(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of BankAccount)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daBnkAcc As New OracleDataAdapter
        Dim dsBnkAcc As New DataSet()
        Dim BankAccount As New System.Collections.Generic.List(Of BankAccount)
        Dim l_BnkAcc As New BankAccount
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If sortExpression <> "" Then
            sortExpression = sortExpression
        Else
            sortExpression = " ba.bnk_acc_code"
        End If
        Try
            query = " SELECT " & _
                             " ba.bnk_acc_id          BnkAccID " & _
                             " ,ba.bnk_acc_code       BnkAccCode " & _
                             " ,ba.description        Description " & _
                    " FROM " & _
                            " bank_accounts    ba " & _
                    " WHERE " & _
                            " NOT EXISTS(SELECT 1 from irs_payer_accounts where bnk_acc_id= ba.bnk_acc_id ) " & _
                            filterExpression.ToUpper() & _
                    " ORDER BY " & _
                            sortExpression

            cmd = New OracleCommand(query, con)
            daBnkAcc.SelectCommand = cmd
            daBnkAcc.Fill(dsBnkAcc)

            For Each drBnkAcc As DataRow In dsBnkAcc.Tables(0).Rows
                l_BnkAcc = New BankAccount
                l_BnkAcc.BnkAccID = drBnkAcc("BnkAccID").ToString
                l_BnkAcc.BnkAccCode = drBnkAcc("BnkAccCode").ToString
                l_BnkAcc.Description = drBnkAcc("Description").ToString

                l_BnkAcc.ErrMsg = "SUCCESS"
                BankAccount.Add(l_BnkAcc)
            Next
        Catch ex As Exception
            l_BnkAcc = New BankAccount
            l_BnkAcc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BankAccount.Add(l_BnkAcc)
        Finally
            dsBnkAcc.Clear()
            daBnkAcc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BankAccount
    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgAssgBnkAcc.MasterTableView.GetColumn("BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgAssgBnkAcc.MasterTableView.GetColumn("BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAssgBnkAcc.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAssgBnkAcc.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

Public Class Payers
    Private _IRSPayerID As Int32
    Private _PayTIN As String
    Private _IrsYear As String
    Private _FirstPayerName As String
    Private _SecondPayerName As String
    Private _errMsg As String

    Public Property IRSPayerID As Int32
        Get
            Return _IRSPayerID
        End Get
        Set(ByVal value As Int32)
            If Me._IRSPayerID <> value Then
                Me._IRSPayerID = value
            End If
        End Set
    End Property

    Public Property PayTIN() As String
        Get
            Return Me._PayTIN
        End Get
        Set(ByVal value As String)
            If Me._PayTIN <> value Then
                Me._PayTIN = value
            End If
        End Set
    End Property

    Public Property IrsYear() As String
        Get
            Return Me._IrsYear
        End Get
        Set(ByVal value As String)
            If Me._IrsYear <> value Then
                Me._IrsYear = value
            End If
        End Set
    End Property

    Public Property FirstPayerName() As String
        Get
            Return Me._FirstPayerName
        End Get
        Set(ByVal value As String)
            If Me._FirstPayerName <> value Then
                Me._FirstPayerName = value
            End If
        End Set
    End Property

    Public Property SecondPayerName() As String
        Get
            Return Me._SecondPayerName
        End Get
        Set(ByVal value As String)
            If Me._SecondPayerName <> value Then
                Me._SecondPayerName = value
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

Public Class BankAccount
    Private _BnkAccID As Int32
    Private _BnkAccCode As String
    Private _Description As String
    Private _errMsg As String

    Public Property BnkAccID As Int32
        Get
            Return _BnkAccID
        End Get
        Set(ByVal value As Int32)
            If Me._BnkAccID <> value Then
                Me._BnkAccID = value
            End If
        End Set
    End Property

    Public Property BnkAccCode() As String
        Get
            Return Me._BnkAccCode
        End Get
        Set(ByVal value As String)
            If Me._BnkAccCode <> value Then
                Me._BnkAccCode = value
            End If
        End Set
    End Property

    Public Property Description() As String
        Get
            Return Me._Description
        End Get
        Set(ByVal value As String)
            If Me._Description <> value Then
                Me._Description = value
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
