''========================================================================
' Purpose : To Create UPS BATCH 
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' K.K.Prem            16-Oct-2015     Initial 
''
'' K.Ramsekar          14-Jan-2016     Implemented Validation for Checkbox.  
''
'' K.Ramsekar          02-May-2016     Revisit Page and Remove unwanted codes. 
''
'' K.Ramsekar          27-May-2016     Remove Paging.  
''
'' K.Ramsekar          31-May-2016     Show Alert Message's in Rad Grid while click select all option.
''
'' K.Ramsekar          01-Jun-2016     Show Alert Message's in Rad Grid while click select all option.
''
'' Vignesh             12-Sep-2016     Added Stylesheet Link.
''
'' Sangeetha M         02-Jan-2019     Added Member ID column .
''
'' Divya V             31-Mar-2020     Cloud Migration - Changed Varchar as char with size 2000
''
'' Priyadharshini P    15-Jan-2021     Changed char size as 120 for Cloud Migration
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports wsBackStage

Partial Class Cards_UPS_Batch
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim lblLocation As Label
    Dim lblRXLocation As Label
    Dim lblRepLocid As Label
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim msg, Rep_loc_code, rx_rep_loc, crtBatID As New OracleParameter
    Dim rep_loc_id As New OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            rgAlertGrid.DataSource = ""
            rgAlertGrid.Rebind()
        End If

        sdsUPSBatch.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rbCreateUPSBatch.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub getLocation(ByVal pty_id As String, ByVal pln_typ_id As String)

        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.Open()
        Try
            Dim L_query As String = " DECLARE" & _
                            " l_prin_pty_id   parties.pty_id%TYPE; " & _
                            " l_pln_id        plans.pln_id%TYPE; " & _
                            " l_rep_loc_id    reporting_locations.rep_loc_id%TYPE; " & _
                            " l_rep_loc_code  reporting_locations.rep_loc_code%TYPE; " & _
                        " BEGIN " & _
                                " BEGIN " & _
                                        " Select principal_pty_id INTO l_prin_pty_id  FROM party_relationships WHERE  related_pty_id = :P_PTY_ID ; " & _
                                " EXCEPTION " & _
                                        "  WHEN NO_DATA_FOUND THEN " & _
                                            "  l_prin_pty_id := :P_PTY_ID ; " & _
                                        "  WHEN TOO_MANY_ROWS THEN " & _
                                            " :P_MESSAGE := 'More than one relationship exists for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID) ; " & _
                                            " RETURN ; " & _
                                        "  WHEN OTHERS THEN  " & _
                                                " :P_MESSAGE := 'Error while selecting relationship for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID)||sqlerrm ; " & _
                                                "  RETURN ; " & _
                                 "  END;" & _
                                " BEGIN " & _
                                        " SELECT pp.pln_id" & _
                                        " INTO l_pln_id " & _
                                        " FROM   plan_participants pp" & _
                                        " JOIN plans  plns ON (  pp.pln_id = plns.pln_id )" & _
                                        " WHERE  pp.pty_id       = :P_PTY_ID " & _
                                        " AND    plns.pln_typ_id = :P_PLN_TYP_ID " & _
                                        " AND    plns.non_billable_flag = 'N' " & _
                                        " AND    trunc(pp.effective_date) = ( SELECT trunc(max(pp.effective_date)) " & _
                                                                                    " FROM   plan_participants pp " & _
                                                                                    " JOIN   plans  plns ON ( plns.pln_id = pp.pln_id )" & _
                                                                                    "  WHERE  pp.pty_id       = :P_PTY_ID " & _
                                                                                    " AND    plns.pln_typ_id = :P_PLN_TYP_ID " & _
                                                                                    " AND    pp.effective_date <= NVL(pp.termination_date, pp.effective_date) " & _
                                                                                    " AND    plns.non_billable_flag = 'N' " & _
                                                                                " )  " & _
                                         " AND   pp.effective_date <= NVL(pp.termination_date, pp.effective_date); " & _
                                    " EXCEPTION " & _
                                                " WHEN NO_DATA_FOUND THEN " & _
                                                     " RETURN ; " & _
                                                " WHEN TOO_MANY_ROWS THEN " & _
                                                      " :P_MESSAGE := clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||' is associated with same plan twice '; " & _
                                                      " RETURN ; " & _
                                                 " WHEN OTHERS THEN " & _
                                                      " :P_MESSAGE := 'Error while selecting plans for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||sqlerrm ; " & _
                                                      " RETURN ; " & _
                                        " END; " & _
                                " l_rep_loc_id := NULL; " & _
                                " l_rep_loc_id := card_pkg.get_card_rep_loc_id(l_prin_pty_id,l_pln_id); " & _
                                " :P_REP_LOC_ID := l_rep_loc_id ; " & _
                        " BEGIN " & _
                                " Select  rep_loc_code INTO  l_rep_loc_code FROM  reporting_locations  WHERE  rep_loc_id = l_rep_loc_id ; " & _
                                " :P_REP_LOC_CODE := l_rep_loc_code ; " & _
                               " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                                    " WHEN NO_DATA_FOUND THEN " & _
                                            " RETURN  ; " & _
                                    " WHEN TOO_MANY_ROWS THEN  " & _
                                            ":P_MESSAGE := clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||' is associated with multiple reporting locations ';" & _
                                            " RETURN ; " & _
                                    " WHEN OTHERS THEN " & _
                                            ":P_MESSAGE :='Error while selecting reporting locations for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||sqlerrm ;" & _
                                            " RETURN ; " & _
                         " END ; " & _
                  " /*  for getting RX Rep loc code */ " & _
                         " BEGIN" & _
                                " SELECT rep_loc_code " & _
                                " INTO   :P_RX_REP_LOC " & _
                                " FROM   reporting_locations " & _
                                " WHERE  rep_loc_id = card_pkg.get_rx_location_code(l_rep_loc_id) ;" & _
                        " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                " NULL; " & _
                                " RETURN; " & _
                        " END; " & _
                    " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                         " :P_MESSAGE :='Error while assigning values for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID)||' '||SQLERRM;" & _
                         " RETURN ; " & _
                    " END ; "

            cmd = con.CreateCommand
            cmd.CommandText = L_query
            cmd.Parameters.Add(New OracleParameter("P_PTY_ID", OracleType.Number, 10)).Value = pty_id
            cmd.Parameters.Add(New OracleParameter("P_PLN_TYP_ID", OracleType.Number, 10)).Value = pln_typ_id

            Rep_loc_code = New OracleParameter("P_REP_LOC_CODE", OracleType.Char, 120)
            Rep_loc_code.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Rep_loc_code)

            rx_rep_loc = New OracleParameter("P_RX_REP_LOC", OracleType.Char, 120)
            rx_rep_loc.Direction = ParameterDirection.Output
            cmd.Parameters.Add(rx_rep_loc)

            rep_loc_id = New OracleParameter("P_REP_LOC_ID", OracleType.Char, 120)
            rep_loc_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(rep_loc_id)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            Rep_loc_code.Value = Rep_loc_code.Value.ToString().Trim()
            rx_rep_loc.Value = rx_rep_loc.Value.ToString().Trim()
            rep_loc_id.Value = rep_loc_id.Value.ToString().Trim()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                lblLocation.Text = Rep_loc_code.Value
                lblRXLocation.Text = rx_rep_loc.Value
                lblRepLocid.Text = rep_loc_id.Value
            End If

        Catch ex As Exception
            ramUPSBatch.Alert("Error while selecting reporting locations for fid_ssn.")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rgUPSBatch_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUPSBatch.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgUPSBatch.AllowFilteringByColumn = True
            ClearFilterExpression(rgUPSBatch)
            rgUPSBatch.Rebind()
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUPSBatch.AllowFilteringByColumn = False
            rgUPSBatch.Rebind()
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUPSBatch)
        End If
    End Sub

    Protected Sub rgUpsBatch_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUPSBatch.ItemDataBound
        If TypeOf e.Item Is GridHeaderItem Then
            TryCast(e.Item.FindControl("Sel?SelectCheckBox"), CheckBox).Attributes.Add("onclick", String.Format("return SelectAllCheckBox_onclick(this, '{0}');", TryCast(e.Item.FindControl("Sel?SelectCheckBox"), CheckBox).ClientID))
        End If

        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.OwnerTableView.IsItemInserted Then
                lblLocation = TryCast(e.Item.FindControl("lblLocation"), Label)
                lblRXLocation = TryCast(e.Item.FindControl("lblRXLocation"), Label)
                lblRepLocid = TryCast(e.Item.FindControl("lblRepLocid"), Label)

                getLocation(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pty_id"), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pln_typ_id"))
            End If
        End If

    End Sub

    Protected Sub rbCreateUPSBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateUPSBatch.Click

        Dim upstxn As String = ""
        Dim UpsTxnId As String = ""
        Dim l_ups_txn_id As String = ""
        Dim RepLocId As String = ""

        For Each item As GridDataItem In rgUPSBatch.SelectedItems
            RepLocId = TryCast(rgUPSBatch.MasterTableView.Items(item.ItemIndex)("repLocID").FindControl("lblRepLocid"), Label).Text
            upstxn = item.GetDataKeyValue("ups_txn_id")
            If UpsTxnId <> "" Then
                UpsTxnId += ","
            End If
            UpsTxnId += upstxn + "|" + RepLocId
        Next
        l_ups_txn_id = UpsTxnId
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("BACKSTAGE_PKG.CREATE_UPS_BATCH", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_STRING", OracleType.Clob).Value = l_ups_txn_id
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 250).Value = rtbDescription.Text
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 250).Value = rtbFileName.Text
            cmd.Parameters.Add("P_ADD_LOCATION", OracleType.VarChar, 250).Value = rcbAdd.Text
            cmd.Parameters.Add("P_REDO_FILE", OracleType.VarChar, 250).Value = IIf(cbRxedo.Checked, "Y", "N")

            crtBatID = New OracleParameter("P_CRT_BAT_ID", OracleType.Number)
            crtBatID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(crtBatID)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value = "SUCCESS" Then
                If crtBatID.Value.ToString <> "" Then
                    ScriptManager.RegisterStartupScript(Me, [GetType](), "displayalertmessage", "Generate();", True)
                    hffilename.Value = rtbFileName.Text
                    rtbDescription.Text = ""
                    rtbFileName.Text = ""
                    rcbAdd.ClearSelection()
                    cbRxedo.Checked = False
                End If
            Else
                ramUPSBatch.Alert(msg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramUPSBatch.Alert("Problem in Create UPS File")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rgUPSBatch.Rebind()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each UPSCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf UPSCol Is GridTemplateColumn Then
                Dim UPSClmn As GridTemplateColumn = TryCast(UPSCol, GridTemplateColumn)
                UPSClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgUPSBatch_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUPSBatch.PreRender
        If rgUPSBatch.AllowFilteringByColumn Then
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgUPSBatch.AllowFilteringByColumn Then
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUPSBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgUPSBatch.MasterTableView.GetColumn("add_change").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("add_change").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("plnid").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("plnid").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("cardid").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("cardid").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("member_id").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("member_id").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("lastname").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("lastname").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("MNAME").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("MNAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("FNAME").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("FNAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("DOB").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("DOB").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgUPSBatch.MasterTableView.GetColumn("effdt").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("effdt").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgUPSBatch.MasterTableView.GetColumn("trmdt").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("trmdt").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgUPSBatch.MasterTableView.GetColumn("cobra").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("cobra").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("address").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("address").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("city").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("city").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("state").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("state").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("zip").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("zip").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgUPSBatch.MasterTableView.GetColumn("zip4").CurrentFilterValue = "" Then
            rgUPSBatch.MasterTableView.GetColumn("zip4").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub btnClick_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClick.Click
        Dim filename As String
        filename = hffilename.Value
        Dim objwsBackstage As New wsBackStage
        objwsBackstage.ShowBlobDirFile(filename)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CheckboxChecked(ByVal pty_id As String, ByVal pln_typ_id As String, ByVal ups_txn_id As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim Rep_loc_code, rx_rep_loc, msg, rep_loc_id As New OracleParameter

        Try
            con.Open()
            Dim L_query As String = " DECLARE " & _
                                    " 	l_prin_pty_id   parties.pty_id%TYPE;   " & _
                                    " 	l_pln_id        plans.pln_id%TYPE;   " & _
                                    " 	l_rep_loc_id    reporting_locations.rep_loc_id%TYPE;   " & _
                                    " 	l_rep_loc_code  reporting_locations.rep_loc_code%TYPE;   " & _
                                    " 	l_name		parties.name%type := NULL ; " & _
                                    " 	l_principal_pty_id	parties.pty_id%type	:= NULL ; " & _
                                    " 	l_rel_typ_code	varchar2(1)	:= NULL ;  " & _
                                    " 	l_address		varchar2(35)	:= NULL ;	 " & _
                                    " 	l_ups_lname	VARCHAR2 (20) ; " & _
                                    " 	l_ups_fname	VARCHAR2 (20) ; " & _
                                    " 	l_ups_dob		DATE ; " & _
                                    " 	l_ups_sex		VARCHAR2 (1) ; " & _
                                    " 	l_ups_rel		VARCHAR2 (1) ; " & _
                                    " 	l_ups_address	VARCHAR2 (35) ; " & _
                                    " 	l_ups_city	VARCHAR2 (20) ; " & _
                                    " 	l_ups_st		VARCHAR2 (2) ; " & _
                                    " 	l_ups_zip		VARCHAR2 (5) ; " & _
                                    " BEGIN   " & _
                                    "   :P_REP_LOC_CODE := NULL ; " & _
                                    "   :P_RX_REP_LOC := NULL ; " & _
                                    "   :P_REP_LOC_ID := NULL ; " & _
                                    " 	BEGIN   " & _
                                    " 		Select  " & _
                                    " 			principal_pty_id  " & _
                                    " 		INTO  " & _
                                    " 			l_prin_pty_id   " & _
                                    " 		FROM  " & _
                                    " 			party_relationships  " & _
                                    " 		WHERE   " & _
                                    " 			related_pty_id = :P_PTY_ID ;   " & _
                                    " 	EXCEPTION    " & _
                                    " 		WHEN NO_DATA_FOUND THEN    " & _
                                    " 			l_prin_pty_id := :P_PTY_ID ;    " & _
                                    " 		WHEN TOO_MANY_ROWS THEN   " & _
                                    " 			:P_MESSAGE := 'More than one relationship exists for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID) ;   " & _
                                    " 		RETURN ;    " & _
                                    " 		WHEN OTHERS THEN  " & _
                                    " 			:P_MESSAGE := 'Error while selecting relationship for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID)||sqlerrm ;    " & _
                                    " 		RETURN ;    " & _
                                    " 	END;  " & _
                                    " 	BEGIN   " & _
                                    " 		SELECT  " & _
                                    " 			pp.pln_id  " & _
                                    " 		INTO  " & _
                                    " 			l_pln_id   " & _
                                    " 		FROM    " & _
                                    " 			plan_participants pp  " & _
                                    " 		JOIN  " & _
                                    " 			plans  plns ON (  pp.pln_id = plns.pln_id )  " & _
                                    " 		WHERE   " & _
                                    " 			pp.pty_id       = :P_PTY_ID   " & _
                                    " 			AND    plns.pln_typ_id = :P_PLN_TYP_ID   " & _
                                    " 			AND    plns.non_billable_flag = 'N'   " & _
                                    " 			AND    trunc(pp.effective_date) = ( SELECT trunc(max(pp.effective_date))   " & _
                                    " 		FROM    " & _
                                    " 			plan_participants pp  JOIN    " & _
                                    " 			plans  plns ON ( plns.pln_id = pp.pln_id )   " & _
                                    " 		WHERE   " & _
                                    " 			pp.pty_id       = :P_PTY_ID   " & _
                                    " 			AND    plns.pln_typ_id = :P_PLN_TYP_ID   " & _
                                    " 			AND    pp.effective_date <= NVL(pp.termination_date, pp.effective_date)   " & _
                                    " 			AND    plns.non_billable_flag = 'N'  )    " & _
                                    " 			AND   pp.effective_date <= NVL(pp.termination_date, pp.effective_date);   " & _
                                    " 	EXCEPTION   " & _
                                    " 		WHEN NO_DATA_FOUND THEN   " & _
                                    " 			:P_MESSAGE := 'SUCCESS' ; " & _
                                    " 			RETURN ; " & _
                                    " 		WHEN TOO_MANY_ROWS THEN   " & _
                                    " 			:P_MESSAGE := clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||' is associated with same plan twice ';   " & _
                                    " 			RETURN ;   " & _
                                    " 		WHEN OTHERS THEN   " & _
                                    " 			:P_MESSAGE := 'Error while selecting plans for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||sqlerrm ;   " & _
                                    " 			RETURN ;   " & _
                                    " 	END;   " & _
                                    " 	l_rep_loc_id := NULL;   " & _
                                    " 	l_rep_loc_id := card_pkg.get_card_rep_loc_id(l_prin_pty_id,l_pln_id);   " & _
                                    " 	:P_REP_LOC_ID := l_rep_loc_id ;   " & _
                                    " BEGIN   " & _
                                    " 		Select   " & _
                                    " 			rep_loc_code  " & _
                                    " 		INTO   " & _
                                    " 			l_rep_loc_code  " & _
                                    " 		FROM   " & _
                                    " 			reporting_locations   " & _
                                    " 		WHERE   " & _
                                    " 			rep_loc_id = l_rep_loc_id ;   " & _
                                    " 			:P_REP_LOC_CODE := l_rep_loc_code ; " & _
                                    " 	EXCEPTION   " & _
                                    " 		WHEN NO_DATA_FOUND THEN   " & _
                                    " 			:P_MESSAGE := 'SUCCESS' ; " & _
                                    " 			RETURN  ;   " & _
                                    " 		WHEN TOO_MANY_ROWS THEN   " & _
                                    " 			:P_MESSAGE := clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||' is associated with multiple reporting locations ';  " & _
                                    " 			RETURN ;   " & _
                                    " 		WHEN OTHERS THEN  " & _
                                    " 			:P_MESSAGE :='Error while selecting reporting locations for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID )||sqlerrm ;  " & _
                                    " 			RETURN ;   " & _
                                    " 	END ;   " & _
                                    "  BEGIN " & _
                                    " 		SELECT " & _
                                    " 			lname " & _
                                    " 			, fname " & _
                                    " 			, dob " & _
                                    " 			, sex " & _
                                    " 			, rel " & _
                                    " 			, address " & _
                                    " 			, city " & _
                                    " 			, st " & _
                                    " 			, zip " & _
                                    " 		INTO " & _
                                    " 			l_ups_lname " & _
                                    " 			, l_ups_fname " & _
                                    " 			, l_ups_dob " & _
                                    " 			, l_ups_sex " & _
                                    " 			, l_ups_rel " & _
                                    " 			, l_ups_address " & _
                                    " 			, l_ups_city " & _
                                    " 			, l_ups_st " & _
                                    " 			, l_ups_zip " & _
                                    " 		FROM " & _
                                    " 			ups_txns " & _
                                    " 		WHERE " & _
                                    " 			ups_txn_id = :P_UPS_TXN_ID ; " & _
                                    " IF ( l_ups_lname IS NULL OR l_ups_fname IS NULL OR l_ups_dob IS NULL OR l_ups_sex IS NULL ) THEN " & _
                                    " 			BEGIN " & _
                                    " 				SELECT " & _
                                    " 					ltrim(rtrim(name)) " & _
                                    " 				INTO " & _
                                    " 					l_name				 " & _
                                    " 				FROM " & _
                                    " 					parties " & _
                                    " 				WHERE  " & _
                                    " 					pty_id = :P_PTY_ID ; " & _
                                    " 			EXCEPTION     " & _
                                    " 				WHEN NO_DATA_FOUND THEN " & _
                                    " 					NULL ; " & _
                                    " 				WHEN OTHERS THEN " & _
                                    " 					:P_MESSAGE := 'Error while populating party details for fid ssn '||clm_pkg.get_pty_fid_ssn (:P_PTY_ID) ; " & _
                                    " 					RETURN ; " & _
                                    " 			END;   " & _
                                    " 		END IF; " & _
                                    " 		IF pty_pkg.pty_is_employee (:P_PTY_ID) = ecs_pkg.const_true THEN " & _
                                    " 			l_principal_pty_id := :P_PTY_ID ; " & _
                                    " 		ELSE " & _
                                    " 			l_principal_pty_id := pty_pkg.get_principal_pty_id (:P_PTY_ID) ; " & _
                                    " 		END IF; " & _
                                    " 		IF l_ups_rel IS NULL THEN " & _
                                    " 			IF l_principal_pty_id <> :P_PTY_ID THEN    			  " & _
                                    " 				BEGIN " & _
                                    " 					SELECT " & _
                                    " 						rel_code " & _
                                    " 					INTO   " & _
                                    " 						l_rel_typ_code  " & _
                                    " 					FROM " & _
                                    " 						party_relationships pr, " & _
                                    " 						relationship_types rt 	      " & _
                                    " 					WHERE   " & _
                                    " 						pr.principal_pty_id   = l_principal_pty_id " & _
                                    " 						AND pr.related_pty_id = :P_PTY_ID  " & _
                                    " 						AND pr.rel_typ_id     = rt.rel_typ_id ; " & _
                                    " 				EXCEPTION     " & _
                                    " 					WHEN NO_DATA_FOUND THEN           " & _
                                    " 						NULL ; " & _
                                    " 					WHEN OTHERS THEN " & _
                                    " 						:P_MESSAGE := 'Error while selection relationship for fid ssn '||clm_pkg.get_pty_fid_ssn (:P_PTY_ID) ; " & _
                                    " 						RETURN ; " & _
                                    " 				END;  " & _
                                    " 			END IF; " & _
                                    " 		END IF;               " & _
                                    " 		IF (l_ups_address IS NULL OR l_ups_city IS NULL OR l_ups_st IS NULL OR l_ups_zip IS NULL ) THEN " & _
                                    " 			BEGIN " & _
                                    " 				SELECT  " & _
                                    " 					address_1 " & _
                                    " 				INTO  " & _
                                    " 					l_address " & _
                                    " 				FROM " & _
                                    " 					addresses addr, " & _
                                    " 					address_types addr_typ " & _
                                    " 				WHERE " & _
                                    " 					pty_id = l_principal_pty_id " & _
                                    " 					AND  addr.add_type_id       = addr_typ.add_type_id " & _
                                    " 					AND  addr_typ.add_type_code = 'STREET' " & _
                                    " 					AND  addr.active_flag       = 'Y' " & _
                                    " 					AND  addr.termination_date is null; " & _
                                    " 			EXCEPTION " & _
                                    " 				WHEN NO_DATA_FOUND THEN " & _
                                    " 					NULL; " & _
                                    " 				WHEN OTHERS THEN   " & _
                                    " 					:P_MESSAGE := 'Error while selecting Address for fid ssn '||clm_pkg.get_pty_fid_ssn (:P_PTY_ID) ; " & _
                                    " 					RETURN ; " & _
                                    " 			END ; " & _
                                    " 		END IF ;	 " & _
                                    " 	END;  " & _
                                    " 	BEGIN  " & _
                                    " 		SELECT  " & _
                                    " 			rep_loc_code   " & _
                                    " 		INTO    " & _
                                    " 			:P_RX_REP_LOC   " & _
                                    " 		FROM    " & _
                                    " 			reporting_locations   " & _
                                    " 		WHERE   " & _
                                    " 			rep_loc_id = card_pkg.get_rx_location_code(l_rep_loc_id) ;  " & _
                                    " 	EXCEPTION   " & _
                                    " 		WHEN OTHERS THEN   " & _
                                    " 			:P_MESSAGE := 'SUCCESS' ;   " & _
                                    " 		RETURN;   " & _
                                    " 	END;   " & _
                                    " 	:P_MESSAGE := 'SUCCESS';   " & _
                                    " EXCEPTION   " & _
                                    " 	WHEN OTHERS THEN   " & _
                                    " 		:P_MESSAGE :='Error while assigning values for fid_ssn '||clm_pkg.get_pty_fid_ssn(:P_PTY_ID)||' '||SQLERRM;  " & _
                                    " 	RETURN ;   " & _
                                    " END ;  "

            cmd = con.CreateCommand
            cmd.CommandText = L_query
            cmd.Parameters.Add(New OracleParameter("P_PTY_ID", OracleType.Number, 10)).Value = pty_id
            cmd.Parameters.Add(New OracleParameter("P_PLN_TYP_ID", OracleType.Number, 10)).Value = pln_typ_id
            cmd.Parameters.Add(New OracleParameter("P_UPS_TXN_ID", OracleType.Number, 10)).Value = ups_txn_id

            Rep_loc_code = New OracleParameter("P_REP_LOC_CODE", OracleType.Char, 120)
            Rep_loc_code.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Rep_loc_code)

            rx_rep_loc = New OracleParameter("P_RX_REP_LOC", OracleType.Char, 120)
            rx_rep_loc.Direction = ParameterDirection.Output
            cmd.Parameters.Add(rx_rep_loc)

            rep_loc_id = New OracleParameter("P_REP_LOC_ID", OracleType.Number, 10)
            rep_loc_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(rep_loc_id)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            Rep_loc_code.Value = Rep_loc_code.Value.ToString().Trim()
            rx_rep_loc.Value = rx_rep_loc.Value.ToString().Trim()
            msg.Value = msg.Value.ToString().Trim()

            If msg.Value <> "SUCCESS" Then
                Result = msg.Value
            Else
                Result = "SUCCESS"
            End If

        Catch ex As Exception
            Result = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

