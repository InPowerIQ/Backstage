'' Purpose : To Show Manual overrides
''
''   Who                     When              Purpose
'' ---------               -----------        ---------------
''Vijayalakshmi.R.S        06-Nov-2015          Initial 
''
''Mohanapriya              27-Mar-2020         Changed to Char datatype for the output oracle parameter for cloud migration

''----------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data


Partial Class Tools_ucClaimDTL
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Query As String = ""
    Dim userCanProcess As String = ""
    Dim l_connStr As New ConnString
    Dim IsEdit As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsClaims.asmx"))
        rwDTLClaim.VisibleOnPageLoad = False
        If Session("UserName") <> Nothing Then
            Try
                con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                cmd.Connection = con
                Query = String.Format(" SELECT " & _
                                                             "   acm_pkg.user_can_ovr_process('" & Session("UserName").ToString.ToUpper & "')           userCanProcess " & _
                                      " FROM " & _
                                                          " dual ")
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = CommandType.Text
                userCanProcess = cmd.ExecuteScalar().ToString()
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub setFields(ByVal field As TableCell, ByVal action As String)
        If action = True Then
            field.Enabled = True
            field.BackColor = Drawing.Color.Yellow
        Else
            field.Enabled = False
        End If
    End Sub

    Protected Sub rgDTLClaim_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDTLClaim.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            BindDTLRecords()
        ElseIf e.CommandName = "Update" Then
            Dim overrideReason As String = TryCast(e.Item.FindControl("rtbOverrideReason"), RadTextBox).Text
            Dim ovrConsAmt As String = TryCast(e.Item.FindControl("rntbOvrConsAmt"), RadNumericTextBox).Text
            Dim ovrAccumValue As String = TryCast(e.Item.FindControl("rtbOverrideAccumValue"), RadTextBox).Text
            Dim ovrConsPercent As String = TryCast(e.Item.FindControl("rtbOverConsPercent"), RadTextBox).Text
            Dim ovrInelAmt As String = TryCast(e.Item.FindControl("rntbOverInelAmt"), RadNumericTextBox).Text
            Dim manProcOvrId As String = TryCast(e.Item.FindControl("lblmanProcOvrID"), Label).Text
            ''Update Query
            DTLUpdateQuery(overrideReason, ovrConsAmt, ovrAccumValue, ovrConsPercent, ovrInelAmt, manProcOvrId)
            ''Rebind Manual Process overrides
            BindDTLRecords()
        End If
    End Sub

    Protected Sub btnUpdateDTL_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnUpdateDTL.Click
        DTLUpdateQuery(hfOverrideReason.Value, hfOvrConsAmt.Value, hfOvrAccumValue.Value, hfOverConsPercent.Value, hfOvrInelAmt.Value, hfManProcOvrID.Value)
        BindDTLRecords()
    End Sub

    Protected Sub rgDTLClaim_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDTLClaim.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            If userCanProcess = "TRUE" And hfDTLProcessPressed.Value = "Y" Then
                If DataBinder.Eval(item.DataItem, "consOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_CONSIDERED_AMT"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_CONSIDERED_AMT"), TableCell), False)
                End If

                If DataBinder.Eval(item.DataItem, "coinsPerOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_CONIS_PERCENTAGE"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_CONIS_PERCENTAGE"), TableCell), False)
                End If

                If DataBinder.Eval(item.DataItem, "accumOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_ACCUM_VALUE"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_ACCUM_VALUE"), TableCell), False)
                End If

                If DataBinder.Eval(item.DataItem, "inelOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_INEL_AMT"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_INEL_AMT"), TableCell), False)
                End If
                '' -- If any one of the override was set to Y then enable reason
                If DataBinder.Eval(item.DataItem, "consOverrideFlag").ToString = "Y" Or DataBinder.Eval(item.DataItem, "coinsPerOverrideFlag").ToString = "Y" Or DataBinder.Eval(item.DataItem, "accumOverrideFlag").ToString = "Y" Or DataBinder.Eval(item.DataItem, "inelOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_REASON"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_REASON"), TableCell), False)
                End If
                '' -- The user does not have access
            Else
                setFields(TryCast(item("OVERRIDE_CONSIDERED_AMT"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_CONIS_PERCENTAGE"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_ACCUM_VALUE"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_INEL_AMT"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_REASON"), TableCell), False)
            End If
            '' -- Always set the accum type disabled
            TryCast(item("ProcType"), TableCell).Enabled = False
        End If
        If e.Item.IsInEditMode Then
            If TypeOf e.Item Is GridEditableItem Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbOverrideReason As RadTextBox = TryCast(edititem.FindControl("rtbOverrideReason"), RadTextBox)
                Dim rntbOvrConsAmt As RadNumericTextBox = TryCast(edititem.FindControl("rntbOvrConsAmt"), RadNumericTextBox)
                Dim rtbOverrdeAccumValue As RadTextBox = TryCast(edititem.FindControl("rtbOverrideAccumValue"), RadTextBox)
                Dim rtbOverConsPercent As RadTextBox = TryCast(edititem.FindControl("rtbOverConsPercent"), RadTextBox)
                Dim rntbOverInelAmt As RadNumericTextBox = TryCast(edititem.FindControl("rntbOverInelAmt"), RadNumericTextBox)
                rtbOverrideReason.Attributes.Add("onchange", String.Format("javascript:return rtbOverrideReason_onchange(this, event, {0});", e.Item.ItemIndex))
                rntbOvrConsAmt.Attributes.Add("onchange", String.Format("javascript:return rntbOvrConsAmt_onchange(this, event, {0});", e.Item.ItemIndex))
                rtbOverrdeAccumValue.Attributes.Add("onchange", String.Format("javascript:return rtbOverrdeAccumValue_onchange(this, event, {0});", e.Item.ItemIndex))
                rtbOverConsPercent.Attributes.Add("onchange", String.Format("javascript:return rtbOverConsPercent_onchange(this, event, {0});", e.Item.ItemIndex))
                rntbOverInelAmt.Attributes.Add("onchange", String.Format("javascript:return rntbOverInelAmt_onchange(this, event, {0});", e.Item.ItemIndex))
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDTLClaim.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbOvrReason As RadTextBox = TryCast(edititem("OVERRIDE_REASON").FindControl("rtbOverrideReason"), RadTextBox)
                rtbOvrReason.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Public Sub DTLUpdateQuery(ByVal overrideReason As String, ByVal ovrConsAmt As String, ByVal ovrAccumValue As String, ByVal ovrConsPercent As String, ByVal ovrInelAmt As String, ByVal manProcOvrId As String)
        Dim con As OracleConnection
        Dim cmd As New OracleCommand
        Dim errMsg As OracleParameter

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If
        Try
            Dim updateQuery As String = " BEGIN " & _
                                            " UPDATE " & _
                                                  " manual_process_overrides " & _
                                             " SET " & _
                                                  "  override_reason = :P_OVR_REASON " & _
                                                 " , override_considered_amt = :P_OVR_CONS_AMT " & _
                                                 " , override_coins_percentage = :P_OVR_COINS_PERCENT " & _
                                                 " , override_accum_value = :P_OVR_ACCUM_VALUE " & _
                                                  " , override_inel_amt = :P_OVR_INEL_AMT " & _
                                            " WHERE " & _
                                                " man_proc_ovr_id = :P_MAN_PROC_OVR_ID ;" & _
                                                " :P_MESSAGE := 'SUCCESS'; " & _
                                        " EXCEPTION " & _
                                        "       WHEN OTHERS THEN " & _
                                        "           :P_MESSAGE := 'PROBLEM IN UPDATING DTL RECORD - ' || SQLERRM ; " & _
                                        " END; "
            '' con.Open()
            cmd = New OracleCommand(updateQuery, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_OVR_REASON", OracleType.VarChar, 200).Value = overrideReason
            If ovrConsAmt = "" Then
                cmd.Parameters.Add("P_OVR_CONS_AMT", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_CONS_AMT", OracleType.Number, 10).Value = ovrConsAmt
            End If
            If ovrConsPercent = "" Then
                cmd.Parameters.Add("P_OVR_COINS_PERCENT", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_COINS_PERCENT", OracleType.Number, 10).Value = ovrConsPercent
            End If
            If ovrAccumValue = "" Then
                cmd.Parameters.Add("P_OVR_ACCUM_VALUE", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_ACCUM_VALUE", OracleType.Number, 10).Value = ovrAccumValue
            End If
            If ovrInelAmt = "" Then
                cmd.Parameters.Add("P_OVR_INEL_AMT", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_INEL_AMT", OracleType.Number, 10).Value = ovrInelAmt
            End If
            cmd.Parameters.Add("P_MAN_PROC_OVR_ID", OracleType.Number, 10).Value = manProcOvrId
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
        End Try
    End Sub

    Public Sub BindDTLRecords()
        Dim errMsg As OracleParameter
        Dim cmd As New OracleCommand
        Dim daDTL As New OracleDataAdapter
        Dim dsDTL As New System.Data.DataSet

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try
            Dim query As String = " SELECT " & _
                                                "   mpr. manual_process_accum_type	         ProcType  " & _
                                                "  , mpr.override_reason		                OVERRIDE_REASON  " & _
                                                 " , mpr.considered_amt   		            ConsAmt " & _
                                                 " , mpr.override_considered_amt	            OVERRIDE_CONSIDERED_AMT " & _
                                                "  , mpr.accum_value  		                Accum " & _
                                                "  , mpr.Override_accum_value	                OVERRIDE_ACCUM_VALUE " & _
                                                 " , mpr.coins_percentage		                Coins " & _
                                                 " , mpr.override_coins_percentage            OVERRIDE_CONIS_PERCENTAGE " & _
                                                 " , mpr.inel_amt			                    InelAmt " & _
                                                 " , mpr.override_inel_amt		            OVERRIDE_INEL_AMT " & _
                                                 " , ic.ine_code			                    Code " & _
                                                  " , mpr.acc_code			                Accumulator " & _
                                                  " , mpr.accum_cap			                AccumCap " & _
                                                  " , mpr.value_type			                Value " & _
                                                  " , mpr.manual_override_flag                 manOverrideFlag " & _
                                                  " , mpr.inel_override_flag                  inelOverrideFlag " & _
                                                  " , mpr.cons_override_flag                 consOverrideFlag " & _
                                                  " , mpr.coins_per_override_flag             coinsPerOverrideFlag " & _
                                                  " , mpr.accum_override_flag                 accumOverrideFlag " & _
                                                  " , mpr.int_process_id                      intProcessID " & _
                                                  " , mpr.man_proc_ovr_id                     manProcOvrID " & _
                                     " FROM " & _
                                                  " manual_process_overrides mpr " & _
                                                  " LEFT JOIN ineligible_codes   ic ON ( ic.ine_id = mpr.ine_id ) " & _
                                    "  WHERE " & _
                                            "  clm_det_id =:P_CLM_DET_ID " & _
                                    " ORDER BY " & _
                                                " mpr.processing_order "

            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.VarChar, 10).Value = hfClaimDetID.Value
            daDTL.SelectCommand = cmd
            daDTL.Fill(dsDTL)
            rgDTLClaim.DataSource = dsDTL
            rgDTLClaim.Rebind()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            dsDTL.Dispose()
            daDTL.Dispose()
        End Try
        rwDTLClaim.VisibleOnPageLoad = True
    End Sub

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        BindDTLRecords()
    End Sub

    Protected Sub rgDTLClaim_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDTLClaim.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
End Class
