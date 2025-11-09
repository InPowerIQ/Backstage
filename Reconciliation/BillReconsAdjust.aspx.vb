'' Purpose : To Set Bill Reconciliation Adjustment.
''--------------------------------------------------------------
''      Who                   When                What  
''   ----------             -----------          -------
''   Manimaran.M            15-Dec-2015         Initial

''   Vijaya Vaishnavi.J.M   22-Sep-2016         Revisit

''   Vijaya Vaishnavi.J.M   26-Oct-2016         Added GetRecord button to filter

''   Vijaya Vaishnavi.J.M   11-Jan-2017         Removed context("matchStr") condition in getPtyNum function and added ItemInserted,ItemUpdated,ItemDeleted

''   Vijaya Vaishnavi.J.M   23-Feb-2017         Changing EntityDataSource into Client Side Function and Implemented BatchEdit
''
''   Madan                  30-Mar-2020         Data type changed from varchar to char - Cloud Migration
''--------------------------------------------------------------

Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.Data

Partial Class Reconciliation_BillReconsAdjust
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Request("Context") = "View" Then
            rgReconsAdjust.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgReconsAdjust.MasterTableView.Columns.FindByUniqueName("DeleteCommand").Visible = False
            hfReqFlag.Value = Request("Context")
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillReconsAdjust(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As String) As System.Collections.Generic.IList(Of BillReconAdjust)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daReconAdj As New OracleDataAdapter
        Dim dsReconAdj As New DataSet
        Dim l_sortExpression As String
        Dim Query As String
        Dim BillRecAdjList As New System.Collections.Generic.List(Of BillReconAdjust)
        Dim l_ReconAdjsut As New BillReconAdjust
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ReconAdjsut = New BillReconAdjust
            l_ReconAdjsut.ErrMsg = "Session Expired"
            BillRecAdjList.Add(l_ReconAdjsut)
            Return BillRecAdjList
        End If

        If filterExpList <> "" Then
            filterExpList = Replace(filterExpList, "memo", "UPPER(memo)")
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " ,bil_rec_adj_id "
        Else
            l_sortExpression = " ORDER BY grp_num,pty_num,received_date,bil_rec_adj_id " & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try

            Query = " SELECT * FROM (  " & _
                                        " SELECT " & _
                                                " q.* " & _
                                                " , Count(*) OVER()	BillReconCount " & _
                                                " , ROW_NUMBER()   OVER ( " & l_sortExpression & " ) rnum " & _
                                                " , MAX(ROWNUM)   OVER( PARTITION BY 1 )   rows_count " & _
                                        " FROM ( " & _
                                                " SELECT " & _
                                                        " g.grp_id			                grp_id " & _
                                                        " ,bradj.carrier_pty_id		        carrier_pty_id " & _
                                                        " ,bradj.bil_rec_adj_id		        bil_rec_adj_id  " & _
                                                        " ,g.grp_num			            grp_num " & _
                                                        " ,p.pty_num			            pty_num " & _
                                                        " ,bradj.received_date		        received_date " & _
                                                        " ,bradj.amount		                amount " & _
                                                        " ,bradj.carrier_bill_date		    carrier_bill_date " & _
                                                        " ,bradj.ecs_bill_date		        ecs_bill_date " & _
                                                        " ,bradj.memo		                memo " & _
                                                        " ,g.name			                grpname " & _
                                                        " ,p.name			                partyname " & _
                                                " FROM " & _
                                                        " BILL_RECON_ADJUSTMENTS 		    bradj " & _
                                                        " JOIN GROUPS 			            g ON (g.grp_id = bradj.grp_id) " & _
                                                        " JOIN PARTIES 			            p ON (p.pty_id = bradj.carrier_pty_id) " & _
                                                " ORDER BY " & _
                                                        "   g.grp_num " & _
                                                        " , p.pty_num " & _
                                                        " , bradj.received_date " & _
                                            " ) q WHERE   1 = 1 " & filterExpList.ToUpper & _
                                        " )  WHERE  rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daReconAdj.SelectCommand = cmd
            daReconAdj.Fill(dsReconAdj)

            For Each drReconAdjust As DataRow In dsReconAdj.Tables(0).Rows
                l_ReconAdjsut = New BillReconAdjust
                l_ReconAdjsut.grp_id = drReconAdjust("grp_id").ToString
                l_ReconAdjsut.carrier_pty_id = drReconAdjust("carrier_pty_id").ToString
                l_ReconAdjsut.bil_rec_adj_id = drReconAdjust("bil_rec_adj_id").ToString
                l_ReconAdjsut.grp_num = drReconAdjust("grp_num").ToString
                l_ReconAdjsut.pty_num = drReconAdjust("pty_num").ToString

                If drReconAdjust("received_date").ToString <> "" Then
                    l_ReconAdjsut.received_date = Format(drReconAdjust("received_date"), "MM-dd-yyyy").ToString
                End If
                l_ReconAdjsut.amount = String.Format("{0:n2}", drReconAdjust("amount"))

                If drReconAdjust("carrier_bill_date").ToString <> "" Then
                    l_ReconAdjsut.carrier_bill_date = Format(drReconAdjust("carrier_bill_date"), "MM-dd-yyyy").ToString
                End If

                If drReconAdjust("ecs_bill_date").ToString <> "" Then
                    l_ReconAdjsut.ecs_bill_date = Format(drReconAdjust("ecs_bill_date"), "MM-dd-yyyy").ToString
                End If
                l_ReconAdjsut.memo = drReconAdjust("memo").ToString
                l_ReconAdjsut.grpname = drReconAdjust("grpname").ToString
                l_ReconAdjsut.partyname = drReconAdjust("partyname").ToString
                l_ReconAdjsut.RowCount = drReconAdjust("BillReconCount").ToString
                l_ReconAdjsut.ErrMsg = "SUCCESS"
                BillRecAdjList.Add(l_ReconAdjsut)
            Next

        Catch ex As Exception
            l_ReconAdjsut = New BillReconAdjust
            l_ReconAdjsut.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillRecAdjList.Add(l_ReconAdjsut)
        Finally
            dsReconAdj.Clear()
            daReconAdj.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return BillRecAdjList
    End Function

    Public Class BillReconAdjust
        Private _grp_id As String
        Private _carrier_pty_id As String
        Private _bil_rec_adj_id As String
        Private _grp_num As String
        Private _pty_num As String
        Private _received_date As String
        Private _amount As String
        Private _carrier_bill_date As String
        Private _ecs_bill_date As String
        Private _memo As String
        Private _grpname As String
        Private _partyname As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property carrier_pty_id() As String
            Get
                Return Me._carrier_pty_id
            End Get
            Set(ByVal value As String)
                If Me._carrier_pty_id <> value Then
                    Me._carrier_pty_id = value
                End If
            End Set
        End Property

        Public Property bil_rec_adj_id() As String
            Get
                Return Me._bil_rec_adj_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_adj_id <> value Then
                    Me._bil_rec_adj_id = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property received_date() As String
            Get
                Return Me._received_date
            End Get
            Set(ByVal value As String)
                If Me._received_date <> value Then
                    Me._received_date = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property carrier_bill_date() As String
            Get
                Return Me._carrier_bill_date
            End Get
            Set(ByVal value As String)
                If Me._carrier_bill_date <> value Then
                    Me._carrier_bill_date = value
                End If
            End Set
        End Property

        Public Property ecs_bill_date() As String
            Get
                Return Me._ecs_bill_date
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_date <> value Then
                    Me._ecs_bill_date = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property grpname() As String
            Get
                Return Me._grpname
            End Get
            Set(ByVal value As String)
                If Me._grpname <> value Then
                    Me._grpname = value
                End If
            End Set
        End Property

        Public Property partyname() As String
            Get
                Return Me._partyname
            End Get
            Set(ByVal value As String)
                If Me._partyname <> value Then
                    Me._partyname = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdBillReconAdjust(ByVal BillReconAdjustXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim InsUpdQuery As String = " DECLARE " & _
                                                "   l_clob		CLOB  ; " & _
                                                "   l_count     number ; " & _
                                            " BEGIN " & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            "   l_clob := :P_BILL_REC_ADJ_XML ; " & _
                                                " FOR bill_recon IN " & _
                                                    " ( " & _
                                                        " SELECT  " & _
                                                            " TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/BIL_REC_ADJ_ID'))     		                bil_rec_adj_id " & _
                                                            " ,backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/AMOUNT')))   amount " & _
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/ECS_BILL_DATE'))    	                    ecs_bill_date " & _
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/CARRIER_BILL_DATE'))		                carrier_bill_date " & _
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/GRP_ID'))		                            grp_id " & _
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/CARRIER_PTY_ID'))    	                    carrier_pty_id " & _
                                                            " ,backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/MEMO')))	    memo " & _
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/RECEIVED_DATE')) 		                    received_date " & _
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/BILL_RECON/MODE'))	        	                    op_mode " & _
                                                        " FROM " & _
                                                            " TABLE(XMLSEQUENCE(XMLTYPE(l_clob).extract('/BILL_RECON_ADJ/BILL_RECON'))) X " & _
                                                    " )  " & _
                                                " LOOP " & _
                                                    " IF bill_recon.bil_rec_adj_id IS NULL THEN " & _
                                                            " INSERT INTO  " & _
                                                                " bill_recon_adjustments " & _
                                                                    " ( " & _
                                                                        " amount " & _
                                                                        " , ecs_bill_date  " & _
                                                                        " , carrier_bill_date	 " & _
                                                                        " , grp_id " & _
                                                                        " , carrier_pty_id " & _
                                                                        " , memo " & _
                                                                        " , received_date " & _
                                                                    "   ) " & _
                                                            "  VALUES ( " & _
                                                                        "  bill_recon.amount " & _
                                                                        " , bill_recon.ecs_bill_date  " & _
                                                                        " , bill_recon.carrier_bill_date  " & _
                                                                        " , bill_recon.grp_id " & _
                                                                        " , bill_recon.carrier_pty_id " & _
                                                                        " , bill_recon.memo " & _
                                                                        " , bill_recon.received_date " & _
                                                                    " ) ; " & _
                                                    " ELSIF bill_recon.op_mode = 'UPDATE' THEN " & _
                                                             " UPDATE " & _
                                                                     " bill_recon_adjustments	 " & _
                                                             " SET " & _
                                                                      " amount              = bill_recon.amount  " & _
                                                                      " , ecs_bill_date     = bill_recon.ecs_bill_date " & _
                                                                      " , carrier_bill_date = bill_recon.carrier_bill_date  " & _
                                                                      " , grp_id            = bill_recon.grp_id " & _
                                                                      " , carrier_pty_id    = bill_recon.carrier_pty_id " & _
                                                                      " , memo              = bill_recon.memo " & _
                                                                      " , received_date     = bill_recon.received_date " & _
                                                             " WHERE " & _
                                                                      "   bil_rec_adj_id = bill_recon.bil_rec_adj_id ; " & _
                                                    " ELSIF bill_recon.op_mode = 'DELETE' THEN " & _
                                                            "   DELETE FROM bill_recon_adjustments WHERE bil_rec_adj_id = bill_recon.bil_rec_adj_id ; " & _
                                                    " END IF ; " & _
                                                " END LOOP ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ;  " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERR IN BILL_RECON_ADJ ' || SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                                        " END ; "

            cmd = New OracleCommand(InsUpdQuery, con)
            cmd.Parameters.Add("P_BILL_REC_ADJ_XML", OracleType.Clob).Value = BillReconAdjustXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            result = ErrMsg.Value.ToString().Trim()
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPtyNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString
        Dim grpId As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("grp_id").ToString <> "" Then
            grpId = context("grp_id").ToString
        Else
            grpId = "NULL"
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"


        query = "SELECT " & _
                      " p.pty_id " & _
                      " , p.pty_num " & _
                      " , p.name " & _
                      " , p.first_name " & _
                " FROM " & _
                        " parties p " & _
                " WHERE " & _
                        " p.pty_id IN (SELECT" & _
                                             " CARRIER_PTY_ID " & _
                                       " FROM " & _
                                            " carrier_premium_payments   " & _
                                       " WHERE " & _
                                            " grp_id = " & grpId & " ) " & _
                        " AND ( p.pty_num LIKE '" & matchStr & "'" & _
                        " OR p.first_name LIKE '" & matchStr & "'" & _
                        " OR p.name LIKE '" & matchStr & "'" & _
                                    ")" & _
                " ORDER BY " & _
                        " p.pty_num"

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanNum As New OracleDataAdapter(cmd)
        Dim dtPlanNum As New DataTable()

        Try
            con.Open()
            daPlanNum.Fill(dtPlanNum)

            For Each dtRow As DataRow In dtPlanNum.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Text = dtRow("pty_num").ToString()
                itemData.Attributes("pty_num") = dtRow("pty_num").ToString()
                itemData.Attributes("first_name") = dtRow("first_name").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPlanNum.Dispose()
            daPlanNum.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetrcbGetGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim l_connstr As New ConnString
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( gn.grp_num like '{0}' OR gn.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = "SELECT  " & _
                                " gn.grp_id " & _
                                " , gn.grp_num " & _
                                " , gn.name " & _
                        " FROM " & _
                                " groups gn " & _
                        "WHERE" & _
                                " gn.grp_id in (Select grp_id from carrier_premium_payments ) and " & _
                                EnterKeyCond &
                        " ORDER BY  " & _
                                " gn.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                con.Open()
                daGrp.Fill(dtGrp)

                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtGrp.Dispose()
                daGrp.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rgReconsAdjust_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReconsAdjust.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgReconsAdjust.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "View Bill Reconciliation Adjustments"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
