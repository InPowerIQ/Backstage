'========================================================================
' Purpose : To Create Reinsurance Agreement.
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Ramsekar.K       22-Oct-15       Initial 
''
'' Ramsekar.K       10-Apr-17       Client Side Conversion.
'' 
'' Ramsekar.K       18-May-17       Move Eff Date and Term Date to in between Treaty Description and Carrier Name in rgReinsAgreement Grid.
''
'' Ramsekar.K       31-Dec-19       Added member id column in rgSpecific and rgRiskPool grid.
'' 
'' Madan            27-Mar-2020     Changed data type from varchar to char - cloud migration
''======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Reinsurance_ReinsuranceAgreement
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_OnClientDropDownClosed"
        rcbGrp.OnClientDropDownOpening = "rcbGrp_DropDownOpening"
        rcbGrp.OnClientKeyPressing = "OnClientKeyPressing"
    End Sub

    '--- Reinsurance Agreement Grid Part - Begin ---
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindTreatyDesc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( t.description LIKE '{0}' OR p.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " 	t.try_id " & _
                             " 	, p.pty_id " & _
                             " 	, t.description " & _
                             " 	, p.name " & _
                             " 	, TRUNC(t.effective_date) 	effective_date " & _
                             " 	, TRUNC(t.termination_date) 	termination_date " & _
                    " FROM " & _
                             " 	treaties		t " & _
                             " 	JOIN parties    p ON ( p.pty_id = t.pty_id ) " & _
                    " WHERE " & _
                             EnterKeyCond

            Dim conTreaty As New OracleConnection
            conTreaty.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdTreaty As New OracleCommand(query, conTreaty)
            Dim daTreaty As New OracleDataAdapter(cmdTreaty)
            Dim dtTreaty As New DataTable()

            Try
                conTreaty.Open()
                daTreaty.Fill(dtTreaty)
                For Each dtRow As DataRow In dtTreaty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString
                    itemData.Value = dtRow("try_id").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    If dtRow("effective_date").ToString <> "" Then
                        itemData.Attributes("effective_date") = Format(dtRow("effective_date"), "MM-dd-yyyy")
                    End If
                    If dtRow("termination_date").ToString <> "" Then
                        itemData.Attributes("termination_date") = Format(dtRow("termination_date"), "MM-dd-yyyy")
                    End If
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
                dtTreaty.Dispose()
                daTreaty.Dispose()
                cmdTreaty.Dispose()
                conTreaty.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReinsAgreements(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal grp_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReinsAgreements)
        Dim conReins As New OracleConnection
        Dim l_connstr As New ConnString
        conReins.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdReins As New OracleCommand
        Dim daReins As New OracleDataAdapter
        Dim dsReins As New DataSet
        Dim ReinsAgg As New ReinsAgreements
        Dim queryReins As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ReinsAggList As New System.Collections.Generic.List(Of ReinsAgreements)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            ReinsAgg = New ReinsAgreements
            ReinsAgg.ErrMsg = "Session Expired"
            ReinsAggList.Add(ReinsAgg)
            Return ReinsAggList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "incurred_effective_date" Or expression.FieldName = "incurred_term_date" Or expression.FieldName = "paid_effective_date" Or expression.FieldName = "paid_term_date" Or expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
            l_filterExpression = l_filterExpression.ToUpper
            If expression.FieldName = "rag_type" Then
                If filterExpressionVal <> "" Then
                    l_filterExpression = Replace(Replace(Replace(l_filterExpression, "SPEC", "Specific"), "AGG", "Aggregate"), "RISK", "Risk Pool")
                End If
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ", rag_id "
        Else
            l_sortExpressions = " ORDER BY rag_type, incurred_term_date DESC NULLS FIRST, incurred_effective_date, rag_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conReins.Open()

            queryReins = " SELECT   " & _
                            " *     " & _
                         " FROM     " & _
                            " (     " & _
                                " SELECT	    " & _
                                    " 	q.*	    " & _
                                    " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                    " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                    " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                " FROM  	    " & _
                                    " 	(	    " & _
                                        " SELECT    " & _
                                            " 	rg.rag_id	                    " & _
                                            " 	, DECODE(rg.rag_type , 'SPEC', 'Specific', 'AGG', 'Aggregate' , 'RISK', 'Risk Pool' ) rag_type  " & _
                                            "   , rag_type      rag_type_value  " & _
                                            " 	, rg.try_id	                    " & _
                                            " 	, rg.pty_id	                    " & _
                                            " 	, rg.incurred_effective_date	" & _
                                            " 	, rg.incurred_term_date	        " & _
                                            " 	, rg.paid_effective_date	    " & _
                                            " 	, rg.paid_term_date	            " & _
                                            " 	, rg.attach_point_calc_method	" & _
                                            " 	, t.description	                " & _
                                            " 	, t.effective_date	            " & _
                                            " 	, t.termination_date	        " & _
                                            " 	, p.name	                    " & _
                                        " FROM	" & _
                                            " 	reins_agreements rg	            " & _
                                            " 	LEFT JOIN (	                    " & _
                                                " 			treaties t 	        " & _
                                                " 			JOIN parties p ON ( p.pty_id = t.pty_id )	" & _
                                            " 	) ON ( t.try_id = rg.try_id )	" & _
                                        " WHERE	" & _
                                            " 	rg.grp_id = " & grp_id &
                                        " ORDER BY	        " & _
                                            " 	rg.rag_type	" & _
                                            " 	, rg.incurred_effective_date	" & _
                                    " 	) q WHERE 1 = 1 " & l_filterExpression &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdReins = New OracleCommand(queryReins, conReins)
            daReins.SelectCommand = cmdReins
            daReins.Fill(dsReins)

            For Each drReins As DataRow In dsReins.Tables(0).Rows
                ReinsAgg = New ReinsAgreements
                ReinsAgg.rag_id = drReins("rag_id").ToString
                ReinsAgg.try_id = drReins("try_id").ToString
                ReinsAgg.pty_id = drReins("pty_id").ToString
                ReinsAgg.rag_type = drReins("rag_type").ToString
                ReinsAgg.rag_type_value = drReins("rag_type_value").ToString

                If drReins("incurred_effective_date").ToString <> "" Then
                    ReinsAgg.incurred_effective_date = Format(drReins("incurred_effective_date"), "MM-dd-yyyy")
                End If

                If drReins("incurred_term_date").ToString <> "" Then
                    ReinsAgg.incurred_term_date = Format(drReins("incurred_term_date"), "MM-dd-yyyy")
                End If

                If drReins("paid_effective_date").ToString <> "" Then
                    ReinsAgg.paid_effective_date = Format(drReins("paid_effective_date"), "MM-dd-yyyy")
                End If

                If drReins("paid_term_date").ToString <> "" Then
                    ReinsAgg.paid_term_date = Format(drReins("paid_term_date"), "MM-dd-yyyy")
                End If

                If drReins("effective_date").ToString <> "" Then
                    ReinsAgg.effective_date = Format(drReins("effective_date"), "MM-dd-yyyy")
                End If

                If drReins("termination_date").ToString <> "" Then
                    ReinsAgg.termination_date = Format(drReins("termination_date"), "MM-dd-yyyy")
                End If

                ReinsAgg.attach_point_calc_method = drReins("attach_point_calc_method").ToString
                ReinsAgg.description = drReins("description").ToString
                ReinsAgg.name = drReins("name").ToString
                ReinsAgg.RowCount = drReins("HeaderCnt").ToString
                ReinsAgg.ErrMsg = "SUCCESS"
                ReinsAggList.Add(ReinsAgg)
            Next

        Catch ex As Exception
            ReinsAgg = New ReinsAgreements
            ReinsAgg.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReinsAggList.Add(ReinsAgg)
        Finally
            dsReins.Clear()
            daReins.Dispose()
            cmdReins.Dispose()
            conReins.Close()
        End Try

        Return ReinsAggList
    End Function

    Public Class ReinsAgreements
        Private _rag_id As String
        Private _rag_type As String
        Private _rag_type_value As String
        Private _try_id As String
        Private _pty_id As String
        Private _incurred_effective_date As String
        Private _incurred_term_date As String
        Private _paid_effective_date As String
        Private _paid_term_date As String
        Private _attach_point_calc_method As String
        Private _description As String
        Private _effective_date As String
        Private _termination_date As String
        Private _name As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rag_id() As String
            Get
                Return Me._rag_id
            End Get
            Set(ByVal value As String)
                If Me._rag_id <> value Then
                    Me._rag_id = value
                End If
            End Set
        End Property

        Public Property rag_type() As String
            Get
                Return Me._rag_type
            End Get
            Set(ByVal value As String)
                If Me._rag_type <> value Then
                    Me._rag_type = value
                End If
            End Set
        End Property

        Public Property rag_type_value() As String
            Get
                Return Me._rag_type_value
            End Get
            Set(ByVal value As String)
                If Me._rag_type_value <> value Then
                    Me._rag_type_value = value
                End If
            End Set
        End Property

        Public Property try_id() As String
            Get
                Return Me._try_id
            End Get
            Set(ByVal value As String)
                If Me._try_id <> value Then
                    Me._try_id = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property incurred_effective_date() As String
            Get
                Return Me._incurred_effective_date
            End Get
            Set(ByVal value As String)
                If Me._incurred_effective_date <> value Then
                    Me._incurred_effective_date = value
                End If
            End Set
        End Property

        Public Property incurred_term_date() As String
            Get
                Return Me._incurred_term_date
            End Get
            Set(ByVal value As String)
                If Me._incurred_term_date <> value Then
                    Me._incurred_term_date = value
                End If
            End Set
        End Property

        Public Property paid_effective_date() As String
            Get
                Return Me._paid_effective_date
            End Get
            Set(ByVal value As String)
                If Me._paid_effective_date <> value Then
                    Me._paid_effective_date = value
                End If
            End Set
        End Property

        Public Property paid_term_date() As String
            Get
                Return Me._paid_term_date
            End Get
            Set(ByVal value As String)
                If Me._paid_term_date <> value Then
                    Me._paid_term_date = value
                End If
            End Set
        End Property

        Public Property attach_point_calc_method() As String
            Get
                Return Me._attach_point_calc_method
            End Get
            Set(ByVal value As String)
                If Me._attach_point_calc_method <> value Then
                    Me._attach_point_calc_method = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelReinsAgg(ByVal ReinsAggXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rag_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim ReinsAggQuery As String = " DECLARE	                " & _
                                            " 	l_clob      CLOB ;	    " & _
                                            "   l_err_point NUMBER := 0 ;   " & _
                                            " BEGIN	" & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " 	l_clob := :P_REINS_AGG_DTLS ;	            " & _
                                            " 	FOR reins_rec IN	" & _
                                            " 	(	" & _
                                            " 		SELECT	        " & _
                                            " 			TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/reins_mode'))	            reins_mode	        " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/rag_id'))		            rag_id	            " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/grp_id'))		            grp_id	            " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/try_id'))		            try_id	            " & _
                                            "			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/rag_type'))	            rag_type	        " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/inc_eff_date'))	        inc_eff_date	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/inc_term_date'))	        inc_term_date	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/paid_eff_date'))	        paid_eff_date	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/paid_term_date'))	        paid_term_date	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/reins_agg_dtl/att_pnt_calc_method'))	att_pnt_calc_method	" & _
                                            " 		FROM	        " & _
                                            " 			TABLE(XMLSequence(XMLTYPE(l_clob).extract('/reins_agg/reins_agg_dtl'))) X	    " & _
                                            " 	)	    " & _
                                            " 	LOOP	" & _
                                            " 		IF reins_rec.reins_mode = 'INSERT' THEN	" & _
                                            "           l_err_point := 1 ;      " & _
                                            " 			INSERT INTO	" & _
                                            " 				reins_agreements (	" & _
                                            " 					grp_id	        " & _
                                            " 					, try_id	    " & _
                                            " 					, rag_type	    " & _
                                            " 					, incurred_effective_date	" & _
                                            " 					, incurred_term_date	    " & _
                                            " 					, paid_effective_date	    " & _
                                            " 					, paid_term_date	        " & _
                                            " 					, attach_point_calc_method	" & _
                                            " 					)	    " & _
                                            " 				VALUES (	" & _
                                            " 					reins_rec.grp_id	        " & _
                                            " 					, reins_rec.try_id	        " & _
                                            " 					, reins_rec.rag_type	    " & _
                                            " 					, reins_rec.inc_eff_date	" & _
                                            " 					, reins_rec.inc_term_date	" & _
                                            " 					, reins_rec.paid_eff_date	" & _
                                            " 					, reins_rec.paid_term_date	" & _
                                            " 					, reins_rec.att_pnt_calc_method	" & _
                                            " 					) 	    " & _
                                            " 				RETURNING	            " & _
                                            " 					rag_id			    " & _
                                            " 				INTO	                " & _
                                            " 					:P_RAG_ID ;	        " & _
                                            " 		ELSIF reins_rec.reins_mode = 'UPDATE' THEN	" & _
                                            "           l_err_point := 2 ;          " & _
                                            " 			UPDATE	                    " & _
                                            " 				reins_agreements	    " & _
                                            " 			SET	" & _
                                            " 				try_id = reins_rec.try_id	        " & _
                                            " 				, incurred_effective_date = reins_rec.inc_eff_date	        " & _
                                            " 				, incurred_term_date = reins_rec.inc_term_date	            " & _
                                            " 				, paid_effective_date = reins_rec.paid_eff_date	            " & _
                                            " 				, paid_term_date = reins_rec.paid_term_date	                " & _
                                            " 				, attach_point_calc_method = reins_rec.att_pnt_calc_method	" & _
                                            " 			WHERE	" & _
                                            " 				rag_id = reins_rec.rag_id ;	            " & _
                                            " 				:P_RAG_ID := reins_rec.rag_id ;         " & _
                                            " 		ELSIF reins_rec.reins_mode = 'DELETE' THEN	    " & _
                                            "           l_err_point := 3 ;                          " & _
                                            " 			DELETE FROM reins_agreements WHERE rag_id = reins_rec.rag_id ;	" & _
                                            " 			:P_RAG_ID := NULL ; " & _
                                            " 		END IF ;	" & _
                                            " 	END LOOP ;	    " & _
                                            " 	:P_MESSAGE := 'SUCCESS' ;	" & _
                                            " EXCEPTION	        " & _
                                            " 	WHEN OTHERS THEN	        " & _
                                            " 		:P_MESSAGE := 'ERROR - ' ||  l_err_point || ' IN MNG_REINS_AGG - ' || SQLERRM ;	" & _
                                            " 		:P_RAG_ID := NULL ; " & _
                                            "       ROLLBACK ; " & _
                                            " END ;	"


            cmd = New OracleCommand(ReinsAggQuery, con)
            cmd.Parameters.Add("P_REINS_AGG_DTLS", OracleType.Clob).Value = ReinsAggXML

            rag_id = New OracleParameter("P_RAG_ID", OracleType.Number, 10)
            rag_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rag_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rag_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '---- Reinsurance Agreement Grid Part - End ---

    '---- Plan Types Tab Part - Begin ---
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindPlanCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( pt.pln_typ_code like '{0}' OR pt.description LIKE '{0}' ) ", matchStr)

        If context("grp_id").ToString <> "" Then
            query = " SELECT " & _
                         " 	pt.pln_typ_id " & _
                         " 	, pt.pln_typ_code " & _
                         " 	, pt.description " & _
                " FROM " & _
                         " 	plan_types pt " & _
                " WHERE " & _
                         " 	EXISTS  " & _
                                    " ( SELECT  " & _
                                                " 1  " & _
                                    "  FROM  " & _
                                                " plans p  " & _
                                    "  WHERE " & _
                                                " p.grp_id = " & context("grp_id").ToString & _
                                                " AND p.pln_typ_id = pt.pln_typ_id ) " & _
                         EnterKeyCond &
                " ORDER BY " & _
                        " pt.pln_typ_code "

            Dim conPlan As New OracleConnection
            conPlan.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdPlan As New OracleCommand(query, conPlan)
            Dim daPlan As New OracleDataAdapter(cmdPlan)
            Dim dtPlan As New DataTable()

            Try
                conPlan.Open()
                daPlan.Fill(dtPlan)
                For Each dtRow As DataRow In dtPlan.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_typ_code").ToString
                    itemData.Value = dtRow("pln_typ_id").ToString
                    itemData.Attributes("pln_typ_code") = dtRow("pln_typ_code").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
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
                dtPlan.Dispose()
                daPlan.Dispose()
                conPlan.Close()
                cmdPlan.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTypes(ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanTypes)
        Dim conPlanTyp As New OracleConnection
        Dim l_connstr As New ConnString
        conPlanTyp.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPlanTyp As New OracleCommand
        Dim daPlanTyp As New OracleDataAdapter
        Dim dsPlanTyp As New DataSet
        Dim PlanTyp As New PlanTypes
        Dim queryPlanTyp As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim PlanTypList As New System.Collections.Generic.List(Of PlanTypes)

        If HttpContext.Current.Session("username") Is Nothing Then
            PlanTyp = New PlanTypes
            PlanTyp.ErrMsg = "Session Expired"
            PlanTypList.Add(PlanTyp)
            Return PlanTypList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY pln_typ_code "
        End If

        Try
            conPlanTyp.Open()

            queryPlanTyp = " SELECT	" & _
                             " 	q.*	    " & _
                             " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                             " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                             " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                        " FROM  	" & _
                             " 	(	    " & _
                                    " SELECT	" & _
                                        " 	rpt.rpt_id	" & _
                                        " 	, rpt.pln_typ_id	" & _
                                        " 	, pt.pln_typ_code	" & _
                                        " 	, pt.description	" & _
                                    " FROM	" & _
                                        " 	reins_plan_types rpt	" & _
                                        " 	JOIN plan_types pt ON ( pt.pln_typ_id = rpt.pln_typ_id )	" & _
                                    " WHERE	" & _
                                        " 	rpt.rag_id = " & rag_id &
                                    " ORDER BY	" & _
                                        " 	pt.pln_typ_code	" & _
                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdPlanTyp = New OracleCommand(queryPlanTyp, conPlanTyp)
            daPlanTyp.SelectCommand = cmdPlanTyp
            daPlanTyp.Fill(dsPlanTyp)

            For Each drPlnTyp As DataRow In dsPlanTyp.Tables(0).Rows
                PlanTyp = New PlanTypes
                PlanTyp.rpt_id = drPlnTyp("rpt_id").ToString
                PlanTyp.pln_typ_id = drPlnTyp("pln_typ_id").ToString
                PlanTyp.description = drPlnTyp("description").ToString
                PlanTyp.pln_typ_code = drPlnTyp("pln_typ_code").ToString
                PlanTyp.RowCount = drPlnTyp("HeaderCnt").ToString
                PlanTyp.ErrMsg = "SUCCESS"
                PlanTypList.Add(PlanTyp)
            Next

        Catch ex As Exception
            PlanTyp = New PlanTypes
            PlanTyp.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlanTypList.Add(PlanTyp)
        Finally
            dsPlanTyp.Clear()
            daPlanTyp.Dispose()
            cmdPlanTyp.Dispose()
            conPlanTyp.Close()
        End Try

        Return PlanTypList
    End Function

    Public Class PlanTypes
        Private _rpt_id As String
        Private _pln_typ_id As String
        Private _pln_typ_code As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rpt_id() As String
            Get
                Return Me._rpt_id
            End Get
            Set(ByVal value As String)
                If Me._rpt_id <> value Then
                    Me._rpt_id = value
                End If
            End Set
        End Property

        Public Property pln_typ_id() As String
            Get
                Return Me._pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
                End If
            End Set
        End Property

        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelPlanTypes(ByVal rag_id As String, ByVal PlanTypXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rpt_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim PlanTypesQuery As String = " DECLARE	                    " & _
                                            " 	l_clob  CLOB ;	            " & _
                                            "   l_err_point NUMBER := 0 ;   " & _
                                            " BEGIN	" & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	    " & _
                                            " 	l_clob := :P_REINS_PLAN_TYPES_XML ;	            " & _
                                            " 	FOR reins_plan_rec IN(  " & _
                                            " 		SELECT  " & _
                                            " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_PLAN_TYPES/RPT_ID'))  		    rpt_id	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_PLAN_TYPES/PLN_TYP_ID'))		pln_typ_id	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_PLAN_TYPES/MODE'))		    pln_typ_mode        " & _
                                            " 	 	FROM    " & _
                                            " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_AGREEMENT/REINS_PLAN_TYPES')))  X " & _
                                            " 		)       " & _
                                            " 	LOOP        " & _
                                            " 		IF reins_plan_rec.pln_typ_mode = 'INSERT' THEN      " & _
                                            "           l_err_point := 1 ;      " & _
                                            " 			INSERT INTO             " & _
                                            " 			   reins_plan_types(    " & _
                                            " 					rag_id          " & _
                                            " 					, pln_typ_id    " & _
                                            " 					)	            " & _
                                            " 				VALUES(             " & _
                                            " 					:P_RAG_ID       " & _
                                            " 					, reins_plan_rec.pln_typ_id     " & _
                                            " 					)               " & _
                                            " 				RETURNING           " & _
                                            " 					rpt_id	        " & _
                                            " 				INTO                " & _
                                            " 					:P_RPT_ID ;     " & _
                                            " 		ELSIF reins_plan_rec.pln_typ_mode = 'UPDATE' THEN   " & _
                                            "           l_err_point := 2 ;      " & _
                                            " 			UPDATE                  " & _
                                            " 				reins_plan_types    " & _
                                            " 			SET                     " & _
                                            " 				 pln_typ_id = reins_plan_rec.pln_typ_id     " & _
                                            " 			WHERE                   " & _
                                            " 				rpt_id = reins_plan_rec.rpt_id ;            " & _
                                            "           :P_RPT_ID := reins_plan_rec.rpt_id ;            " & _
                                            " 		ELSIF reins_plan_rec.pln_typ_mode = 'DELETE' THEN   " & _
                                            "           l_err_point := 3 ;      " & _
                                            " 			DELETE FROM reins_plan_types WHERE rpt_id = reins_plan_rec.rpt_id ;	 " & _
                                            "           :P_RPT_ID := NULL ;     " & _
                                            " 		END IF ;    " & _
                                            " 	END LOOP ;      " & _
                                            "   :P_MESSAGE := 'SUCCESS' ;       " & _
                                            " EXCEPTION         " & _
                                            "   WHEN OTHERS THEN                " & _
                                            "       :P_MESSAGE := 'ERROR - ' ||  l_err_point || ' IN MNG_REINS_PLAN_TYPES - ' || SQLERRM ; " & _
                                            "       :P_RPT_ID := NULL ;         " & _
                                            "       ROLLBACK ;                  " & _
                                            " END ; "


            cmd = New OracleCommand(PlanTypesQuery, con)
            cmd.Parameters.Add("P_REINS_PLAN_TYPES_XML", OracleType.Clob).Value = PlanTypXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rpt_id = New OracleParameter("P_RPT_ID", OracleType.Number, 10)
            rpt_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rpt_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rpt_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '---- Plan Types Tab Part - End ---

    '---- Benefit Excls Tab Part - Begin ---
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindBenefitCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( ben_code like '{0}' OR description LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " 	ben_id " & _
                             " 	, ben_code " & _
                             " 	, description " & _
                    " FROM " & _
                             " 	benefit_codes " & _
                    " WHERE " & _
                             EnterKeyCond &
                    " ORDER BY " & _
                             "  ben_code "

            Dim conBen As New OracleConnection
            conBen.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdBen As New OracleCommand(query, conBen)
            Dim daBen As New OracleDataAdapter(cmdBen)
            Dim dtBen As New DataTable()

            Try
                conBen.Open()
                daBen.Fill(dtBen)
                For Each dtRow As DataRow In dtBen.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ben_code").ToString
                    itemData.Value = dtRow("ben_id").ToString
                    itemData.Attributes("ben_code") = dtRow("ben_code").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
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
                dtBen.Dispose()
                daBen.Dispose()
                conBen.Close()
                cmdBen.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenefitExcls(ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BenefitExcls)
        Dim conBenefit As New OracleConnection
        Dim l_connstr As New ConnString
        conBenefit.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdBenefit As New OracleCommand
        Dim daBenefit As New OracleDataAdapter
        Dim dsBenefit As New DataSet
        Dim Benefit As New BenefitExcls
        Dim queryBenefit As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim BenefitExclsList As New System.Collections.Generic.List(Of BenefitExcls)

        If HttpContext.Current.Session("username") Is Nothing Then
            Benefit = New BenefitExcls
            Benefit.ErrMsg = "Session Expired"
            BenefitExclsList.Add(Benefit)
            Return BenefitExclsList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY ben_code "
        End If

        Try
            conBenefit.Open()

            queryBenefit = " SELECT	" & _
                                " 	q.*	    " & _
                                " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                           " FROM  	" & _
                                " 	(	    " & _
                                    " SELECT	    " & _
                                        " 	rbe.rbe_id	    " & _
                                        " 	, rbe.ben_id	    " & _
                                        " 	, bc.ben_code	    " & _
                                        " 	, bc.description	    " & _
                                    " FROM	    " & _
                                        " 	reins_benefit_exclusions rbe	    " & _
                                        " 	JOIN benefit_codes bc ON ( bc.ben_id = rbe.ben_id )	    " & _
                                    " WHERE	    " & _
                                        " 	rbe.rag_id = " & rag_id &
                                    " ORDER BY	    " & _
                                        " 	bc.ben_code	    " & _
                                " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdBenefit = New OracleCommand(queryBenefit, conBenefit)
            daBenefit.SelectCommand = cmdBenefit
            daBenefit.Fill(dsBenefit)

            For Each drBenefit As DataRow In dsBenefit.Tables(0).Rows
                Benefit = New BenefitExcls
                Benefit.rbe_id = drBenefit("rbe_id").ToString
                Benefit.ben_id = drBenefit("ben_id").ToString
                Benefit.description = drBenefit("description").ToString
                Benefit.ben_code = drBenefit("ben_code").ToString
                Benefit.RowCount = drBenefit("HeaderCnt").ToString
                Benefit.ErrMsg = "SUCCESS"
                BenefitExclsList.Add(Benefit)
            Next

        Catch ex As Exception
            Benefit = New BenefitExcls
            Benefit.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BenefitExclsList.Add(Benefit)
        Finally
            dsBenefit.Clear()
            daBenefit.Dispose()
            cmdBenefit.Dispose()
            conBenefit.Close()
        End Try

        Return BenefitExclsList
    End Function

    Public Class BenefitExcls
        Private _rbe_id As String
        Private _ben_id As String
        Private _ben_code As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rbe_id() As String
            Get
                Return Me._rbe_id
            End Get
            Set(ByVal value As String)
                If Me._rbe_id <> value Then
                    Me._rbe_id = value
                End If
            End Set
        End Property

        Public Property ben_id() As String
            Get
                Return Me._ben_id
            End Get
            Set(ByVal value As String)
                If Me._ben_id <> value Then
                    Me._ben_id = value
                End If
            End Set
        End Property

        Public Property ben_code() As String
            Get
                Return Me._ben_code
            End Get
            Set(ByVal value As String)
                If Me._ben_code <> value Then
                    Me._ben_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelBenefitExcls(ByVal rag_id As String, ByVal BenefitExclsXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rbe_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim BenefitExclsQuery As String = " DECLARE	                        " & _
                                                " 	l_clob      CLOB ;	        " & _
                                                "   l_err_point NUMBER := 0 ;   " & _
                                                " BEGIN	                        " & _
                                                " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                                " 	l_clob := :P_REINS_BEN_EXCL_XML ;	        " & _
                                                " 	FOR reins_ben_excl IN(	" & _
                                                " 		SELECT	            " & _
                                                " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_BEN_EXCL/RBE_ID'))  		rbe_id	    " & _
                                                " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_BEN_EXCL/BEN_ID'))		ben_id	    " & _
                                                " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_BEN_EXCL/MODE'))			ben_mode	" & _
                                                " 	 	FROM	            " & _
                                                " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_BENEFITS/REINS_BEN_EXCL'))) X	" & _
                                                " 		)	                " & _
                                                " 	LOOP	                " & _
                                                " 		IF reins_ben_excl.ben_mode = 'INSERT' THEN	    " & _
                                                "           l_err_point := 1 ;                          " & _
                                                " 			INSERT INTO	    " & _
                                                " 			   	reins_benefit_exclusions (	            " & _
                                                " 					rag_id	" & _
                                                " 					, ben_id	                        " & _
                                                " 					)	    " & _
                                                " 				VALUES (	" & _
                                                " 					:P_RAG_ID	                        " & _
                                                " 					,reins_ben_excl.ben_id	            " & _
                                                " 					)	    " & _
                                                " 				RETURNING	" & _
                                                " 					rbe_id	" & _
                                                " 				INTO	    " & _
                                                " 					:P_RBE_ID ;                 	    " & _
                                                " 		ELSIF reins_ben_excl.ben_mode = 'UPDATE' THEN	" & _
                                                "           l_err_point := 2 ;                          " & _
                                                " 			UPDATE	        " & _
                                                " 				reins_benefit_exclusions	            " & _
                                                " 			SET	            " & _
                                                " 				ben_id  = reins_ben_excl.ben_id	    " & _
                                                " 			WHERE	        " & _
                                                " 				rbe_id = reins_ben_excl.rbe_id ;	    " & _
                                                "               :P_RBE_ID := reins_ben_excl.rbe_id ;    " & _
                                                " 		ELSIF reins_ben_excl.ben_mode = 'DELETE' THEN	" & _
                                                "           l_err_point := 3 ;  " & _
                                                " 			DELETE FROM reins_benefit_exclusions WHERE rbe_id = reins_ben_excl.rbe_id ;	" & _
                                                "           :P_RBE_ID := NULL ; " & _
                                                " 		END IF ;	            " & _
                                                " 	END LOOP ;	                " & _
                                                "   :P_MESSAGE := 'SUCCESS' ;	" & _
                                                " EXCEPTION	                    " & _
                                                "   WHEN OTHERS THEN	        " & _
                                                "       :P_MESSAGE := 'ERROR - ' ||  l_err_point || ' IN MNG_REINS_BEN_EXCL - ' || SQLERRM ; " & _
                                                "       :P_RBE_ID := NULL ;     " & _
                                                "       ROLLBACK ;	            " & _
                                                " END ;	"


            cmd = New OracleCommand(BenefitExclsQuery, con)
            cmd.Parameters.Add("P_REINS_BEN_EXCL_XML", OracleType.Clob).Value = BenefitExclsXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rbe_id = New OracleParameter("P_RBE_ID", OracleType.Number, 10)
            rbe_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rbe_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rbe_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '---- Benefit Excls Tab Part - End ---

    '---- Aggregate Tab Part - Begin ---
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindAggRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( rp.rep_loc_code LIKE '{0}' OR rp.description LIKE '{0}' )", matchStr)

        If context("grp_id").ToString <> "" Then

            query = " SELECT " & _
                             " rp.rep_loc_id " & _
                             " , grp.grp_id " & _
                             " , grp.grp_num " & _
                             " , grp.name " & _
                             " , rp.rep_loc_code " & _
                             " , rp.description  " & _
                    " FROM " & _
                             " reporting_locations rp " & _
                             " JOIN groups grp ON ( grp.grp_id = rp.grp_id ) " & _
                    " WHERE " & _
                             " rp.parent_rep_loc_id IS NULL  " & _
                             " AND rp.grp_id = " & context("grp_id").ToString & _
                             EnterKeyCond &
                    " ORDER BY " & _
                            " rp.rep_loc_code "


            Dim conAgg As New OracleConnection
            conAgg.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdAgg As New OracleCommand(query, conAgg)
            Dim daAgg As New OracleDataAdapter(cmdAgg)
            Dim dtAgg As New DataTable()

            Try
                conAgg.Open()
                daAgg.Fill(dtAgg)
                For Each dtRow As DataRow In dtAgg.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString
                    itemData.Value = dtRow("rep_loc_id").ToString
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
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
                dtAgg.Dispose()
                daAgg.Dispose()
                cmdAgg.Dispose()
                conAgg.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAggregate(ByVal grp_id As String, ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Aggregate)
        Dim conAgg As New OracleConnection
        Dim l_connstr As New ConnString
        conAgg.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdAgg As New OracleCommand
        Dim daAgg As New OracleDataAdapter
        Dim dsAgg As New DataSet
        Dim Aggregate As New Aggregate
        Dim queryAgg As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim AggregateList As New System.Collections.Generic.List(Of Aggregate)

        If HttpContext.Current.Session("username") Is Nothing Then
            Aggregate = New Aggregate
            Aggregate.ErrMsg = "Session Expired"
            AggregateList.Add(Aggregate)
            Return AggregateList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rep_loc_code, fid_ssn "
        End If

        Try
            conAgg.Open()

            queryAgg = " SELECT	            " & _
                            " 	q.*	        " & _
                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                       " FROM  	" & _
                       " 	(	" & _
                                " SELECT    " & _
                                    "	rc.rcv_id	                            " & _
                                    " 	, rc.minimum_attachment_point_pct	    " & _
                                    " 	, rc.maximum_benefit	                " & _
                                    " 	, rc.reporting_threshold_percent	    " & _
                                    " 	, rc.accommodation_flag	                " & _
                                    " 	, rc.terminal_liability_flag	        " & _
                                    " 	, rc.rep_loc_id	                        " & _
                                    " 	, rl.description	                    " & _
                                    " 	, rl.rep_loc_code	                    " & _
                                    "   , (select fid_ssn from parties where pty_id = rc.pty_id ) fid_ssn   " & _
                                " FROM	    " & _
                                    " 	reins_coverages rc	                    " & _
                                    " 	LEFT JOIN reporting_locations rl ON ( rl.rep_loc_id = rc.rep_loc_id AND (1 =1 OR (rl.billable_flag = 'Y' AND rl.grp_id = " & grp_id & ")))    " & _
                                " WHERE	    " & _
                                    " 	rc.rcv_type = 'AGG'         " & _
                                    " 	AND rc.rag_id = " & rag_id &
                                " ORDER BY	 " & _
                                    " 	rl.rep_loc_code	            " & _
                                    "   , fid_ssn                   " & _
                       " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdAgg = New OracleCommand(queryAgg, conAgg)
            daAgg.SelectCommand = cmdAgg
            daAgg.Fill(dsAgg)

            For Each drAggregate As DataRow In dsAgg.Tables(0).Rows
                Aggregate = New Aggregate
                Aggregate.rcv_id = drAggregate("rcv_id").ToString
                Aggregate.rep_loc_id = drAggregate("rep_loc_id").ToString
                Aggregate.rep_loc_code = drAggregate("rep_loc_code").ToString
                Aggregate.description = drAggregate("description").ToString
                Aggregate.terminal_liability_flag = drAggregate("terminal_liability_flag").ToString
                Aggregate.accommodation_flag = drAggregate("accommodation_flag").ToString
                Aggregate.reporting_threshold_percent = String.Format("{0:n3}", drAggregate("reporting_threshold_percent"))
                Aggregate.minimum_attachment_point_pct = String.Format("{0:n3}", drAggregate("minimum_attachment_point_pct"))
                Aggregate.maximum_benefit = String.Format("{0:f2}", drAggregate("maximum_benefit"))
                Aggregate.RowCount = drAggregate("HeaderCnt").ToString
                Aggregate.ErrMsg = "SUCCESS"
                AggregateList.Add(Aggregate)
            Next

        Catch ex As Exception
            Aggregate = New Aggregate
            Aggregate.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AggregateList.Add(Aggregate)
        Finally
            dsAgg.Clear()
            daAgg.Dispose()
            cmdAgg.Dispose()
            conAgg.Close()
        End Try

        Return AggregateList
    End Function

    Public Class Aggregate
        Private _rcv_id As String
        Private _minimum_attachment_point_pct As String
        Private _maximum_benefit As String
        Private _reporting_threshold_percent As String
        Private _accommodation_flag As String
        Private _terminal_liability_flag As String
        Private _rep_loc_id As String
        Private _description As String
        Private _rep_loc_code As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rcv_id() As String
            Get
                Return Me._rcv_id
            End Get
            Set(ByVal value As String)
                If Me._rcv_id <> value Then
                    Me._rcv_id = value
                End If
            End Set
        End Property

        Public Property minimum_attachment_point_pct() As String
            Get
                Return Me._minimum_attachment_point_pct
            End Get
            Set(ByVal value As String)
                If Me._minimum_attachment_point_pct <> value Then
                    Me._minimum_attachment_point_pct = value
                End If
            End Set
        End Property

        Public Property maximum_benefit() As String
            Get
                Return Me._maximum_benefit
            End Get
            Set(ByVal value As String)
                If Me._maximum_benefit <> value Then
                    Me._maximum_benefit = value
                End If
            End Set
        End Property

        Public Property reporting_threshold_percent() As String
            Get
                Return Me._reporting_threshold_percent
            End Get
            Set(ByVal value As String)
                If Me._reporting_threshold_percent <> value Then
                    Me._reporting_threshold_percent = value
                End If
            End Set
        End Property

        Public Property accommodation_flag() As String
            Get
                Return Me._accommodation_flag
            End Get
            Set(ByVal value As String)
                If Me._accommodation_flag <> value Then
                    Me._accommodation_flag = value
                End If
            End Set
        End Property

        Public Property terminal_liability_flag() As String
            Get
                Return Me._terminal_liability_flag
            End Get
            Set(ByVal value As String)
                If Me._terminal_liability_flag <> value Then
                    Me._terminal_liability_flag = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelAggregate(ByVal rag_id As String, ByVal AggregateXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rcv_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim AggregateQuery As String = " DECLARE	" & _
                                            " 	l_rag_type	VARCHAR2(10) ;	" & _
                                            " 	l_count		NUMBER ;	    " & _
                                            " 	l_clob      CLOB ;	        " & _
                                            "   l_err_point NUMBER := 0 ;   " & _
                                            " BEGIN	    " & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " 	l_clob := :P_REINS_CVG_AGG_XML ;	        " & _
                                            " 	FOR reins_cvg_rec IN(	    " & _
                                            " 		SELECT	                " & _
                                            " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/RCV_ID'))  				    rcv_id			    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/MAXIMUM_BENEFIT'))		maximum_benefit	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/REPORT_THRESH_PERC'))		reporting_threshold	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/MINI_ATTACHMT_PCT'))		minimum_attachment	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/ACCOMM_FLAG'))			accom_flag	        " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/TERM_LIABILITY_FLAG'))	term_liability_flag	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/REP_LOC_ID'))			    rep_loc_id	        " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_AGG/MODE'))				    agg_mode	        " & _
                                            " 	 	FROM	                " & _
                                            " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_COVERAGES/REINS_CVG_AGG')))  X	        " & _
                                            " 		)	                    " & _
                                            " 	LOOP	                    " & _
                                            " 		IF reins_cvg_rec.agg_mode = 'INSERT' THEN	" & _
                                            "           l_err_point := 1 ;                      " & _
                                            " 			SELECT rag_type INTO l_rag_type FROM reins_agreements WHERE rag_id = :P_RAG_ID ;	        " & _
                                            "           l_err_point := 2 ;                      " & _
                                            " 			IF l_rag_type <> 'AGG' THEN	            " & _
                                            " 				:P_MESSAGE := 'Error : The Reinsurance agreement type does not match the data being entered.' ;	" & _
                                            " 				RETURN ;	                        " & _
                                            " 			END IF ;	                            " & _
                                            "           l_err_point := 3 ;                      " & _
                                            " 			SELECT 	                                " & _
                                            " 				COUNT(*) 	                        " & _
                                            " 			INTO	                                " & _
                                            " 				l_count	                            " & _
                                            " 			FROM 	                                " & _
                                            " 				reins_coverages 	                " & _
                                            " 			WHERE	                                " & _
                                            " 				rep_loc_id = reins_cvg_rec.rep_loc_id	" & _
                                            " 				AND rag_id = :P_RAG_ID; 	        " & _
                                            "           l_err_point := 4 ;                      " & _
                                            " 			IF l_count > 0 THEN	                    " & _
                                            " 				:P_MESSAGE := 'Row exists already with same Rep_Loc_Id, Rag Id' ;	                    " & _
                                            " 				RETURN ;	                        " & _
                                            " 			END IF;			                        " & _
                                            "           l_err_point := 5 ;                      " & _
                                            " 			INSERT INTO	                            " & _
                                            " 			   reins_coverages(	                    " & _
                                            " 					rcv_type	                    " & _
                                            " 					, maximum_benefit	            " & _
                                            " 					, reporting_threshold_percent	" & _
                                            " 					, accommodation_flag	        " & _
                                            " 					, minimum_attachment_point_pct	" & _
                                            " 					, terminal_liability_flag	    " & _
                                            " 					, rep_loc_id	                " & _
                                            " 					, rag_id	                    " & _
                                            " 					)		                        " & _
                                            " 				VALUES(	                            " & _
                                            " 					'AGG'	                        " & _
                                            " 					, reins_cvg_rec.maximum_benefit	" & _
                                            " 					, reins_cvg_rec.reporting_threshold		" & _
                                            " 					, reins_cvg_rec.accom_flag	    " & _
                                            " 					, reins_cvg_rec.minimum_attachment	    " & _
                                            " 					, reins_cvg_rec.term_liability_flag	    " & _
                                            " 					, reins_cvg_rec.rep_loc_id	            " & _
                                            " 					, :P_RAG_ID	                    " & _
                                            " 					) 	                            " & _
                                            " 				RETURNING	                        " & _
                                            " 					rcv_id		                    " & _
                                            " 				INTO	                            " & _
                                            " 					:P_RCV_ID ;	                    " & _
                                            "           l_err_point := 6 ;                      " & _
                                            " 		ELSIF reins_cvg_rec.agg_mode = 'UPDATE' THEN	    " & _
                                            " 			SELECT 	                                " & _
                                            " 				COUNT(*) 	                        " & _
                                            " 			INTO	                                " & _
                                            " 				l_count	                            " & _
                                            " 			FROM 	                                " & _
                                            " 				reins_coverages 	                " & _
                                            " 			WHERE	                                " & _
                                            " 				rep_loc_id = reins_cvg_rec.rep_loc_id	    " & _
                                            " 				AND rag_id = :P_RAG_ID 	            " & _
                                            " 				AND rcv_id <> reins_cvg_rec.rcv_id  ; 	    " & _
                                            "           l_err_point := 7 ;                      " & _
                                            " 			IF l_count > 0 THEN	    " & _
                                            " 				:P_MESSAGE := 'Row exists already with same Rep_Loc_Id, Rag Id' ; 	" & _
                                            " 				RETURN ;	        " & _
                                            " 			END IF;				    " & _
                                            "           l_err_point := 8 ;                      " & _
                                            " 			UPDATE	                " & _
                                            " 				reins_coverages	    " & _
                                            " 			SET	                    " & _
                                            " 				maximum_benefit			= reins_cvg_rec.maximum_benefit	            " & _
                                            " 				, reporting_threshold_percent	= reins_cvg_rec.reporting_threshold	" & _
                                            " 				, accommodation_flag 		= reins_cvg_rec.accom_flag		        " & _
                                            " 				, minimum_attachment_point_pct	= reins_cvg_rec.minimum_attachment	" & _
                                            " 				, terminal_liability_flag	= reins_cvg_rec.term_liability_flag	    " & _
                                            " 				, rep_loc_id			= reins_cvg_rec.rep_loc_id	                " & _
                                            " 			WHERE	                " & _
                                            " 				rcv_id = reins_cvg_rec.rcv_id ;	        " & _
                                            " 				:P_RCV_ID  :=  reins_cvg_rec.rcv_id ;   " & _
                                            "           l_err_point := 9 ;                      " & _
                                            " 		ELSIF reins_cvg_rec.agg_mode = 'DELETE' THEN	" & _
                                            " 			DELETE FROM reins_coverages WHERE rcv_id = reins_cvg_rec.rcv_id ;	" & _
                                            " 			:P_RCV_ID := NULL ;     " & _
                                            " 		END IF ;	        " & _
                                            " 	END LOOP ;	            " & _
                                            "   l_err_point := 10 ;                      " & _
                                            "   :P_MESSAGE := 'SUCCESS' ;	    " & _
                                            " EXCEPTION	                " & _
                                            "   WHEN OTHERS THEN	    " & _
                                            "   :P_MESSAGE := 'ERROR - '||  l_err_point || ' IN MNG_REINS_CVG_AGG - ' || SQLERRM ;	" & _
                                            " 	:P_RCV_ID := NULL ;     " & _
                                            "   ROLLBACK ;	            " & _
                                            " END ; "

            cmd = New OracleCommand(AggregateQuery, con)
            cmd.Parameters.Add("P_REINS_CVG_AGG_XML", OracleType.Clob).Value = AggregateXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rcv_id = New OracleParameter("P_RCV_ID", OracleType.Number, 10)
            rcv_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rcv_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rcv_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ValInsUniqueKey(ByVal RagID As String, ByVal RepLocID As String, ByVal RcvID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_Connstr As New ConnString
        Dim retVal As String = ""
        Dim whereCond As String = ""

        If RcvID <> "" Then
            whereCond = " AND rcv_id <> " & RcvID
        End If
        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            Dim Query As String = String.Format(" SELECT " & _
                                                " 	COUNT(*) " & _
                                                " FROM " & _
                                                " 	reins_coverages " & _
                                                " WHERE " & _
                                                " 	rep_loc_id = " & RepLocID & _
                                                " 	AND rag_id = " & RagID & _
                                                whereCond)

            cmd = con.CreateCommand
            cmd = New OracleCommand(Query, con)
            retVal = cmd.ExecuteScalar()

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function
    '---- Aggregate Tab Part - End ----

    '---- Attachment Points Tab Part - Begin ----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachmentPoints(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal grp_id As String, ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AttachPoints)
        Dim conAttach As New OracleConnection
        Dim l_connstr As New ConnString
        conAttach.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdAttach As New OracleCommand
        Dim daAttach As New OracleDataAdapter
        Dim dsAttach As New DataSet
        Dim Attach As New AttachPoints
        Dim queryAttach As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim AttachPointList As New System.Collections.Generic.List(Of AttachPoints)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Attach = New AttachPoints
            Attach.ErrMsg = "Session Expired"
            AttachPointList.Add(Attach)
            Return AttachPointList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ", rap_id "
        Else
            l_sortExpressions = " ORDER BY rep_loc_code, pln_typ_code, pln_num, cvg_typ_code, rap_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conAttach.Open()

            queryAttach = " SELECT  " & _
                            " *     " & _
                          " FROM    " & _
                            " (     " & _
                                " SELECT	    " & _
                                    " 	q.*	    " & _
                                    " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                    " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                    " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                " FROM  	    " & _
                                    " 	(	    " & _
                                        " SELECT	                " & _
                                            " 	rap.rap_id          " & _
                                            " 	, rap.rep_loc_id	" & _
                                            " 	, rap.pln_cvg_id	" & _
                                            " 	, rl.rep_loc_code	" & _
                                            " 	, pt.pln_typ_code	" & _
                                            " 	, p.pln_num	        " & _
                                            " 	, ct.cvg_typ_code	" & _
                                            " 	, rap.amount	    " & _
                                            " 	, rl.description	rep_loc_desc	" & _
                                            " 	, p.description		plan_desc	    " & _
                                            " 	, p.effective_date	                " & _
                                            " 	, p.termination_date	            " & _
                                            " 	, ct.description	cvg_typ_desc	" & _
                                        " FROM	" & _
                                            " 	reins_attachment_points 	rap	    " & _
                                            " 	JOIN reporting_locations 	rl  ON ( rl.rep_loc_id = rap.rep_loc_id )	" & _
                                            " 	JOIN plan_coverage_types    pct ON ( pct.pln_cvg_id = rap.pln_cvg_id )	" & _
                                            " 	JOIN coverage_types         ct  ON ( ct.cvg_typ_id = pct.cvg_typ_id )	" & _
                                            " 	JOIN plans                  p   ON ( p.pln_id = pct.pln_id )	        " & _
                                            " 	JOIN plan_types             pt  ON ( pt.pln_typ_id = p.pln_typ_id)	    " & _
                                        " WHERE	" & _
                                            " 	rap.rag_id = " & rag_id &
                                        " ORDER BY	" & _
                                            " 	rl.rep_loc_code	" & _
                                            " 	, pt.pln_typ_code	" & _
                                            " 	, p.pln_num	" & _
                                            " 	, ct.cvg_typ_code	" & _
                                    " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdAttach = New OracleCommand(queryAttach, conAttach)
            daAttach.SelectCommand = cmdAttach
            daAttach.Fill(dsAttach)

            For Each drAttach As DataRow In dsAttach.Tables(0).Rows
                Attach = New AttachPoints
                Attach.rap_id = drAttach("rap_id").ToString
                Attach.rep_loc_id = drAttach("rep_loc_id").ToString
                Attach.pln_cvg_id = drAttach("pln_cvg_id").ToString
                Attach.rep_loc_code = drAttach("rep_loc_code").ToString
                Attach.pln_typ_code = drAttach("pln_typ_code").ToString
                Attach.pln_num = drAttach("pln_num").ToString
                Attach.cvg_typ_code = drAttach("cvg_typ_code").ToString
                Attach.amount = String.Format("{0:f2}", drAttach("amount"))
                Attach.rep_loc_desc = drAttach("rep_loc_desc").ToString
                Attach.plan_desc = drAttach("plan_desc").ToString

                If drAttach("effective_date").ToString <> "" Then
                    Attach.effective_date = Format(drAttach("effective_date"), "MM-dd-yyyy")
                End If

                If drAttach("termination_date").ToString <> "" Then
                    Attach.termination_date = Format(drAttach("termination_date"), "MM-dd-yyyy")
                End If

                Attach.cvg_typ_desc = drAttach("cvg_typ_desc").ToString
                Attach.RowCount = drAttach("HeaderCnt").ToString
                Attach.ErrMsg = "SUCCESS"
                AttachPointList.Add(Attach)
            Next

        Catch ex As Exception
            Attach = New AttachPoints
            Attach.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AttachPointList.Add(Attach)
        Finally
            dsAttach.Clear()
            daAttach.Dispose()
            cmdAttach.Dispose()
            conAttach.Close()
        End Try

        Return AttachPointList
    End Function

    Public Class AttachPoints
        Private _rap_id As String
        Private _rep_loc_id As String
        Private _pln_cvg_id As String
        Private _rep_loc_code As String
        Private _pln_typ_code As String
        Private _pln_num As String
        Private _cvg_typ_code As String
        Private _amount As String
        Private _rep_loc_desc As String
        Private _plan_desc As String
        Private _effective_date As String
        Private _termination_date As String
        Private _cvg_typ_desc As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rap_id() As String
            Get
                Return Me._rap_id
            End Get
            Set(ByVal value As String)
                If Me._rap_id <> value Then
                    Me._rap_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property pln_cvg_id() As String
            Get
                Return Me._pln_cvg_id
            End Get
            Set(ByVal value As String)
                If Me._pln_cvg_id <> value Then
                    Me._pln_cvg_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code() As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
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

        Public Property rep_loc_desc() As String
            Get
                Return Me._rep_loc_desc
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_desc <> value Then
                    Me._rep_loc_desc = value
                End If
            End Set
        End Property

        Public Property plan_desc() As String
            Get
                Return Me._plan_desc
            End Get
            Set(ByVal value As String)
                If Me._plan_desc <> value Then
                    Me._plan_desc = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property cvg_typ_desc() As String
            Get
                Return Me._cvg_typ_desc
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_desc <> value Then
                    Me._cvg_typ_desc = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelAttachPoints(ByVal rag_id As String, ByVal AttachPointsXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rap_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim AttachPointsQuery As String = " DECLARE	" & _
                                                " 	l_rag_type  VARCHAR2(10);	" & _
                                                " 	l_clob      CLOB ;	        " & _
                                                "   l_err_point NUMBER := 0 ;   " & _
                                                " BEGIN	" & _
                                                " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                                " 	l_clob := :P_REINS_ATTACH_PNT_XML ;	        " & _
                                                " 	FOR reins_attach_rec IN(	                " & _
                                                " 		SELECT	                                " & _
                                                " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_ATTACH_PNT/RAP_ID'))  		    rap_id 	    " & _
                                                " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_ATTACH_PNT/AMOUNT'))		    attach_pnt	" & _
                                                " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_ATTACH_PNT/REP_LOC_ID'))		rep_loc_id	" & _
                                                " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_ATTACH_PNT/PLN_CVG_ID'))		pln_cvg_id	" & _
                                                " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_ATTACH_PNT/ATT_MODE'))		att_mode	" & _
                                                " 	 	FROM	" & _
                                                " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_ATTACHMT_POINTS/REINS_ATTACH_PNT')))  X	" & _
                                                " 		)	    " & _
                                                " 	LOOP	    " & _
                                                " 		IF reins_attach_rec.att_mode = 'INSERT' THEN	" & _
                                                "           l_err_point := 1 ;                  " & _
                                                " 			SELECT rag_type INTO l_rag_type FROM reins_agreements WHERE rag_id = :P_RAG_ID ;	        " & _
                                                "			IF l_rag_type <> 'AGG' THEN	        " & _
                                                " 				:P_MESSAGE := 'Error : The Reinsurance agreement type does not match the data being entered.' ;	" & _
                                                " 				RETURN ;	                    " & _
                                                " 			END IF ;	                        " & _
                                                " 			           l_err_point := 2 ;       " & _
                                                " 			INSERT INTO	                        " & _
                                                " 			    reins_attachment_points(	    " & _
                                                " 					rag_id	                    " & _
                                                " 					, amount	                " & _
                                                " 					, rep_loc_id	            " & _
                                                " 					, pln_cvg_id	            " & _
                                                " 					)			                " & _
                                                " 				VALUES(	                        " & _
                                                " 					:P_RAG_ID	                " & _
                                                " 					, reins_attach_rec.attach_pnt		" & _
                                                " 					, reins_attach_rec.rep_loc_id	    " & _
                                                " 					, reins_attach_rec.pln_cvg_id	    " & _
                                                " 					) 	                        " & _
                                                " 				RETURNING	                    " & _
                                                " 					rap_id	                    " & _
                                                " 				INTO	                        " & _
                                                " 					:P_RAP_ID ;	                " & _
                                                " 		ELSIF reins_attach_rec.att_mode = 'UPDATE' THEN	" & _
                                                "           l_err_point := 3 ;                  " & _
                                                " 			UPDATE	    " & _
                                                " 				reins_attachment_points	        " & _
                                                " 			SET	        " & _
                                                " 				 amount	= reins_attach_rec.attach_pnt	" & _
                                                " 			WHERE	    " & _
                                                " 				rap_id = reins_attach_rec.rap_id ;	    " & _
                                                " 				:P_RAP_ID := reins_attach_rec.rap_id ;  " & _
                                                " 		ELSIF reins_attach_rec.att_mode = 'DELETE' THEN	" & _
                                                "           l_err_point := 4 ;  " & _
                                                " 			DELETE FROM reins_attachment_points WHERE rap_id = reins_attach_rec.rap_id ;		" & _
                                                " 			:P_RAP_ID := NULL ; " & _
                                                " 		END IF ;	            " & _
                                                " 	END LOOP ;	                " & _
                                                "   :P_MESSAGE := 'SUCCESS' ;	" & _
                                                " EXCEPTION	                    " & _
                                                "   WHEN OTHERS THEN	        " & _
                                                "   :P_MESSAGE := 'ERROR - '||  l_err_point || ' IN MNG_REINS_ATTACHMENT_POINTS - ' || SQLERRM ;	" & _
                                                " 	:P_RAP_ID := NULL ;         " & _
                                                "   ROLLBACK ;	                " & _
                                                " END ; "

            cmd = New OracleCommand(AttachPointsQuery, con)
            cmd.Parameters.Add("P_REINS_ATTACH_PNT_XML", OracleType.Clob).Value = AttachPointsXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rap_id = New OracleParameter("P_RAP_ID", OracleType.Number, 10)
            rap_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rap_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rap_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRWAttachmentPoints(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RWAttachPoints)
        Dim conRWAttach As New OracleConnection
        Dim l_connstr As New ConnString
        conRWAttach.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRWAttach As New OracleCommand
        Dim daRWAttach As New OracleDataAdapter
        Dim dsRWAttach As New DataSet
        Dim RWAttach As New RWAttachPoints
        Dim queryRWAttach As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim RWAttachPointList As New System.Collections.Generic.List(Of RWAttachPoints)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            RWAttach = New RWAttachPoints
            RWAttach.ErrMsg = "Session Expired"
            RWAttachPointList.Add(RWAttach)
            Return RWAttachPointList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rep_loc_code, pln_typ_code, pln_num, cvg_typ_code "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conRWAttach.Open()

            queryRWAttach = " SELECT  " & _
                            " *     " & _
                          " FROM    " & _
                            " (     " & _
                                " SELECT	    " & _
                                    " 	q.*	    " & _
                                    " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                    " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                    " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                " FROM  	    " & _
                                    " 	(	    " & _
                                        " SELECT	" & _
                                            " 	ct.cvg_typ_code	                        " & _
                                            " 	, ct.description 	    cvg_typ_desc	" & _
                                            " 	, p.pln_num			                    " & _
                                            " 	, p.description		    plan_desc	    " & _
                                            " 	, p.effective_date	                    " & _
                                            " 	, p.termination_date                    " & _
                                            " 	, pt.pln_typ_code  	                    " & _
                                            " 	, rl.rep_loc_code                       " & _
                                            " 	, rl.description	    rep_loc_desc	" & _
                                            " 	, rl.rep_loc_id	                        " & _
                                            " 	, pct.pln_cvg_id	                    " & _
                                        " FROM " & _
                                            " 	vw_reins_attach_points_lov      vrapl	" & _
                                            " 	JOIN  plan_coverage_types       pct    ON (pct.pln_cvg_id = vrapl.pln_cvg_id) 	" & _
                                            " 	JOIN  coverage_types 	        ct     ON (ct.cvg_typ_id = pct.cvg_typ_id) 	    " & _
                                            " 	JOIN  plans		                p      ON (p.pln_id = pct.pln_id)	 	        " & _
                                            " 	JOIN  plan_types	            pt     ON (pt.pln_typ_id = p.pln_typ_id)	    " & _
                                            " 	JOIN  reporting_locations       rl     ON ( rl.rep_loc_id = vrapl.rep_loc_id)	" & _
                                        " WHERE	" & _
                                            " 	vrapl.rag_id = " & rag_id &
                                            " 	AND NOT EXISTS 	" & _
                                            " 	(	" & _
                                                "   SELECT 	    " & _
                                                        "   null	" & _
                                                "   FROM	    " & _
                                                        " 	reins_attachment_points rap	" & _
                                                " 	WHERE	    " & _
                                                        " 	rap.rag_id = vrapl.rag_id	" & _
                                                        " 	AND rap.rep_loc_id = vrapl.rep_loc_id	" & _
                                                        " 	AND rap.pln_cvg_id = vrapl.pln_cvg_id	" & _
                                            " 	)	" & _
                                        " ORDER BY 	" & _
                                            " 	rl.rep_loc_code	    " & _
                                            " 	, pt.pln_typ_code	" & _
                                            " 	, p.pln_num	        " & _
                                            " 	, ct.cvg_typ_code	" & _
                                    " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdRWAttach = New OracleCommand(queryRWAttach, conRWAttach)
            daRWAttach.SelectCommand = cmdRWAttach
            daRWAttach.Fill(dsRWAttach)

            For Each drRWAttach As DataRow In dsRWAttach.Tables(0).Rows
                RWAttach = New RWAttachPoints
                RWAttach.rep_loc_id = drRWAttach("rep_loc_id").ToString
                RWAttach.pln_cvg_id = drRWAttach("pln_cvg_id").ToString
                RWAttach.rep_loc_code = drRWAttach("rep_loc_code").ToString
                RWAttach.pln_typ_code = drRWAttach("pln_typ_code").ToString
                RWAttach.pln_num = drRWAttach("pln_num").ToString
                RWAttach.cvg_typ_code = drRWAttach("cvg_typ_code").ToString
                RWAttach.rep_loc_desc = drRWAttach("rep_loc_desc").ToString
                RWAttach.plan_desc = drRWAttach("plan_desc").ToString

                If drRWAttach("effective_date").ToString <> "" Then
                    RWAttach.effective_date = Format(drRWAttach("effective_date"), "MM-dd-yyyy")
                End If

                If drRWAttach("termination_date").ToString <> "" Then
                    RWAttach.termination_date = Format(drRWAttach("termination_date"), "MM-dd-yyyy")
                End If

                RWAttach.cvg_typ_desc = drRWAttach("cvg_typ_desc").ToString
                RWAttach.RowCount = drRWAttach("HeaderCnt").ToString
                RWAttach.ErrMsg = "SUCCESS"
                RWAttachPointList.Add(RWAttach)
            Next

        Catch ex As Exception
            RWAttach = New RWAttachPoints
            RWAttach.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RWAttachPointList.Add(RWAttach)
        Finally
            dsRWAttach.Clear()
            daRWAttach.Dispose()
            cmdRWAttach.Dispose()
            conRWAttach.Close()
        End Try

        Return RWAttachPointList
    End Function

    Public Class RWAttachPoints
        Private _rag_id As String
        Private _rep_loc_id As String
        Private _pln_cvg_id As String
        Private _rep_loc_code As String
        Private _pln_typ_code As String
        Private _pln_num As String
        Private _cvg_typ_code As String
        Private _rep_loc_desc As String
        Private _plan_desc As String
        Private _effective_date As String
        Private _termination_date As String
        Private _cvg_typ_desc As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rag_id() As String
            Get
                Return Me._rag_id
            End Get
            Set(ByVal value As String)
                If Me._rag_id <> value Then
                    Me._rag_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property pln_cvg_id() As String
            Get
                Return Me._pln_cvg_id
            End Get
            Set(ByVal value As String)
                If Me._pln_cvg_id <> value Then
                    Me._pln_cvg_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code() As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
                End If
            End Set
        End Property

        Public Property rep_loc_desc() As String
            Get
                Return Me._rep_loc_desc
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_desc <> value Then
                    Me._rep_loc_desc = value
                End If
            End Set
        End Property

        Public Property plan_desc() As String
            Get
                Return Me._plan_desc
            End Get
            Set(ByVal value As String)
                If Me._plan_desc <> value Then
                    Me._plan_desc = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property cvg_typ_desc() As String
            Get
                Return Me._cvg_typ_desc
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_desc <> value Then
                    Me._cvg_typ_desc = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
    '---- Attachment Points Tab Part - End ----

    '---- Reporting Periods Tab Part - Begin ----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReportingPeriods(ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RepPeriods)
        Dim conRep As New OracleConnection
        Dim l_connstr As New ConnString
        conRep.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRep As New OracleCommand
        Dim daRep As New OracleDataAdapter
        Dim dsRep As New DataSet
        Dim RepPeriod As New RepPeriods
        Dim queryRepPeriod As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim RepPeriodList As New System.Collections.Generic.List(Of RepPeriods)

        If HttpContext.Current.Session("username") Is Nothing Then
            RepPeriod = New RepPeriods
            RepPeriod.ErrMsg = "Session Expired"
            RepPeriodList.Add(RepPeriod)
            Return RepPeriodList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "start_date" Or expression.FieldName = "end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY display_order "
        End If

        Try
            conRep.Open()

            queryRepPeriod = " SELECT	" & _
                            " 	q.*	    " & _
                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                       " FROM  	        " & _
                       " 	(	        " & _
                                " SELECT	            " & _
                                    " 	rrp_id	        " & _
                                    " 	, display_order	" & _
                                    " 	, start_date	" & _
                                    " 	, end_date	    " & _
                                    " 	, description	" & _
                                " FROM	" & _
                                    " 	reins_agreement_rep_periods	" & _
                                " WHERE	" & _
                                    " 	rag_id = " & rag_id &
                                " ORDER BY	            " & _
                                    " 	display_order	            " & _
                       " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdRep = New OracleCommand(queryRepPeriod, conRep)
            daRep.SelectCommand = cmdRep
            daRep.Fill(dsRep)

            For Each drRep As DataRow In dsRep.Tables(0).Rows
                RepPeriod = New RepPeriods
                RepPeriod.rrp_id = drRep("rrp_id").ToString
                RepPeriod.display_order = drRep("display_order").ToString

                If drRep("start_date").ToString <> "" Then
                    RepPeriod.start_date = Format(drRep("start_date"), "MM-dd-yyyy")
                End If

                If drRep("end_date").ToString <> "" Then
                    RepPeriod.end_date = Format(drRep("end_date"), "MM-dd-yyyy")
                End If

                RepPeriod.description = drRep("description").ToString
                RepPeriod.RowCount = drRep("HeaderCnt").ToString
                RepPeriod.ErrMsg = "SUCCESS"
                RepPeriodList.Add(RepPeriod)
            Next

        Catch ex As Exception
            RepPeriod = New RepPeriods
            RepPeriod.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepPeriodList.Add(RepPeriod)
        Finally
            dsRep.Clear()
            daRep.Dispose()
            cmdRep.Dispose()
            conRep.Close()
        End Try

        Return RepPeriodList
    End Function

    Public Class RepPeriods
        Private _rrp_id As String
        Private _display_order As String
        Private _start_date As String
        Private _end_date As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rrp_id() As String
            Get
                Return Me._rrp_id
            End Get
            Set(ByVal value As String)
                If Me._rrp_id <> value Then
                    Me._rrp_id = value
                End If
            End Set
        End Property

        Public Property display_order() As String
            Get
                Return Me._display_order
            End Get
            Set(ByVal value As String)
                If Me._display_order <> value Then
                    Me._display_order = value
                End If
            End Set
        End Property

        Public Property start_date() As String
            Get
                Return Me._start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property end_date() As String
            Get
                Return Me._end_date
            End Get
            Set(ByVal value As String)
                If Me._end_date <> value Then
                    Me._end_date = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelRepPeriods(ByVal rag_id As String, ByVal RepPeriodsXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rrp_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim RepPeriodsQuery As String = " DECLARE	                    " & _
                                            " 	l_rag_type  VARCHAR2(10);   " & _
                                            " 	l_clob      CLOB ;	        " & _
                                            "   l_err_point NUMBER := 0 ;   " & _
                                            " BEGIN                         " & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " 	l_clob := :P_REINS_REP_PERIODS_XML ;	    " & _
                                            " 	FOR reins_period_rec IN(    " & _
                                            " 		SELECT                  " & _
                                            " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_REP_PERIOD/RRP_ID'))  		    rrp_id          " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_REP_PERIOD/DISPLAY_ORDER'))	display_ordr    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_REP_PERIOD/START_DATE'))		strt_dt         " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_REP_PERIOD/END_DATE'))		end_dt          " & _
                                            " 			, backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/REINS_REP_PERIOD/DESCRIPTION')))		description     " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_REP_PERIOD/OPMODE'))		    opmode          " & _
                                            " 	 	FROM                    " & _
                                            " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_AGREE_REP_PERIOD/REINS_REP_PERIOD')))  X    " & _
                                            " 		)                       " & _
                                            " 	LOOP                        " & _
                                            " 		IF reins_period_rec.opmode = 'INSERT' THEN  " & _
                                            "           l_err_point := 1 ;  " & _
                                            " 			SELECT rag_type INTO l_rag_type FROM reins_agreements WHERE rag_id = :P_RAG_ID ;    " & _
                                            " 			IF l_rag_type <> 'AGG' THEN             " & _
                                            " 				:P_MESSAGE := 'Error : The Reinsurance agreement type does not match the data being entered.' ;    " & _
                                            " 				RETURN ;        " & _
                                            " 			END IF ;            " & _
                                            "           l_err_point := 2 ;  " & _
                                            " 			INSERT INTO         " & _
                                            " 			    reins_agreement_rep_periods(        " & _
                                            " 					rag_id      " & _
                                            " 					, display_order                 " & _
                                            " 					, description                   " & _
                                            " 					, start_date                    " & _
                                            " 					, end_date                      " & _
                                            " 					)	                            " & _
                                            " 				VALUES(                             " & _
                                            " 					:P_RAG_ID                       " & _
                                            " 					, reins_period_rec.display_ordr     " & _
                                            " 					, reins_period_rec.description      " & _
                                            " 					, reins_period_rec.strt_dt          " & _
                                            " 					, reins_period_rec.end_dt           " & _
                                            " 					)           " & _
                                            " 				RETURNING       " & _
                                            " 					rrp_id      " & _
                                            " 				INTO            " & _
                                            " 					:P_RRP_ID ; " & _
                                            " 		ELSIF reins_period_rec.opmode = 'UPDATE' THEN   " & _
                                            "           l_err_point := 3 ;  " & _
                                            " 			UPDATE              " & _
                                            " 				 reins_agreement_rep_periods            " & _
                                            " 			SET                 " & _
                                            " 			    display_order = reins_period_rec.display_ordr       " & _
                                            " 				, description	= reins_period_rec.description      " & _
                                            " 				, start_date	= reins_period_rec.strt_dt          " & _
                                            " 				, end_date 	= reins_period_rec.end_dt               " & _
                                            " 			WHERE               " & _
                                            " 				rrp_id = reins_period_rec.rrp_id ;      " & _
                                            " 				:P_RRP_ID := reins_period_rec.rrp_id ;  " & _
                                            " 		ELSIF reins_period_rec.opmode = 'DELETE' THEN   " & _
                                            "           l_err_point := 4 ;  " & _
                                            " 			DELETE FROM  reins_agreement_rep_periods WHERE rrp_id = reins_period_rec.rrp_id ;               " & _
                                            " 			:P_RRP_ID := NULL ; " & _
                                            " 		END IF ;                " & _
                                            " 	END LOOP ;                  " & _
                                            "   :P_MESSAGE := 'SUCCESS' ;   " & _
                                            " EXCEPTION                     " & _
                                            "       WHEN OTHERS THEN        " & _
                                            "       :P_MESSAGE := 'ERROR - '||  l_err_point || ' IN MNG_REINS_AGREEMENT_REP_PERIODS - ' || SQLERRM ;    " & _
                                            " 		:P_RRP_ID := NULL ;     " & _
                                            "       ROLLBACK ;              " & _
                                            " END ;    "

            cmd = New OracleCommand(RepPeriodsQuery, con)
            cmd.Parameters.Add("P_REINS_REP_PERIODS_XML", OracleType.Clob).Value = RepPeriodsXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rrp_id = New OracleParameter("P_RRP_ID", OracleType.Number, 10)
            rrp_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rrp_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rrp_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '---- Reporting Periods Tab Part - End ----

    '---- Specific Tab Part - Begin ----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindSpecRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( grp.grp_num LIKE '{0}' OR grp.name LIKE '{0}' OR rp.rep_loc_code LIKE '{0}' OR rp.description LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " rp.rep_loc_id " & _
                             " , grp.grp_id " & _
                             " , grp.grp_num " & _
                             " , grp.name " & _
                             " , rp.rep_loc_code " & _
                             " , rp.description  " & _
                    " FROM " & _
                             " reporting_locations rp " & _
                             " JOIN groups grp ON ( grp.grp_id = rp.grp_id ) " & _
                    " WHERE " & _
                             " rp.grp_id = " & context("grp_id").ToString & _
                             " AND rp.billable_flag = 'Y' " & _
                             EnterKeyCond &
                    " ORDER BY " & _
                             " rp.rep_loc_code "

            Dim conSpLoc As New OracleConnection
            conSpLoc.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdSpLoc As New OracleCommand(query, conSpLoc)
            Dim daSpLoc As New OracleDataAdapter(cmdSpLoc)
            Dim dtSpLoc As New DataTable()

            Try
                conSpLoc.Open()
                daSpLoc.Fill(dtSpLoc)
                For Each dtRow As DataRow In dtSpLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString
                    itemData.Value = dtRow("rep_loc_id").ToString
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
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
                dtSpLoc.Dispose()
                daSpLoc.Dispose()
                cmdSpLoc.Dispose()
                conSpLoc.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Changed by Ramsekar K on 31-Dec-2019 - For Member ID.
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSpecific(ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Specific)
        Dim conSpec As New OracleConnection
        Dim l_connstr As New ConnString
        conSpec.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdSpec As New OracleCommand
        Dim daSpec As New OracleDataAdapter
        Dim dsSpec As New DataSet
        Dim Spec As New Specific
        Dim querySpec As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim SpecificList As New System.Collections.Generic.List(Of Specific)

        If HttpContext.Current.Session("username") Is Nothing Then
            Spec = New Specific
            Spec.ErrMsg = "Session Expired"
            SpecificList.Add(Spec)
            Return SpecificList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rep_loc_code, fid_ssn "
        End If

        Try
            conSpec.Open()

            querySpec = " SELECT	" &
                            " 	q.*	    " &
                            " 	, Count(*) OVER()                                   HeaderCnt	    " &
                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " &
                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " &
                       " FROM  	" &
                       " 	(	" &
                                " SELECT	" &
                                    " 	rc.rcv_id	" &
                                    " 	, rc.rep_loc_id	" &
                                    " 	, rc.pty_id	" &
                                    " 	, rc.specific_limit	" &
                                    " 	, rc.reporting_threshold_percent	" &
                                    " 	, rl.rep_loc_code	" &
                                    " 	, rl.description	" &
                                    " 	, p.fid_ssn	" &
                                    "   , p.member_id       " &
                                    " 	, substr(PTY_PKG.GET_PTY_NAME(rc.PTY_ID),1, 255) pty_full_name	" &
                                    " 	, rc.aggregate_specific_limit	" &
                                    " 	, rc.maximum_benefit	" &
                                " FROM	" &
                                    " 	reins_coverages rc	" &
                                    " 	LEFT JOIN reporting_locations rl ON ( rl.rep_loc_id = rc.rep_loc_id )	" &
                                    " 	LEFT JOIN parties p ON ( p.pty_id = rc.pty_id)	" &
                                " WHERE	" &
                                    " 	rc.rcv_type = 'SPEC'	" &
                                    " 	and rc.rag_id = " & rag_id &
                                " ORDER BY	" &
                                    " 	rl.rep_loc_code	" &
                                    " 	, p.fid_ssn	" &
                       " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdSpec = New OracleCommand(querySpec, conSpec)
            daSpec.SelectCommand = cmdSpec
            daSpec.Fill(dsSpec)

            For Each drSpec As DataRow In dsSpec.Tables(0).Rows
                Spec = New Specific
                Spec.rcv_id = drSpec("rcv_id").ToString
                Spec.rep_loc_id = drSpec("rep_loc_id").ToString
                Spec.pty_id = drSpec("pty_id").ToString
                Spec.rep_loc_code = drSpec("rep_loc_code").ToString
                Spec.description = drSpec("description").ToString
                Spec.fid_ssn = drSpec("fid_ssn").ToString
                Spec.member_id = drSpec("member_id").ToString
                Spec.specific_limit = String.Format("{0:n2}", drSpec("specific_limit"))
                Spec.reporting_threshold_percent = String.Format("{0:n3}", drSpec("reporting_threshold_percent"))
                Spec.pty_full_name = drSpec("pty_full_name").ToString
                Spec.aggregate_specific_limit = String.Format("{0:f2}", drSpec("aggregate_specific_limit"))
                Spec.maximum_benefit = String.Format("{0:f2}", drSpec("maximum_benefit"))
                Spec.RowCount = drSpec("HeaderCnt").ToString
                Spec.ErrMsg = "SUCCESS"
                SpecificList.Add(Spec)
            Next

        Catch ex As Exception
            Spec = New Specific
            Spec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            SpecificList.Add(Spec)
        Finally
            dsSpec.Clear()
            daSpec.Dispose()
            cmdSpec.Dispose()
            conSpec.Close()
        End Try

        Return SpecificList
    End Function

    Public Class Specific
        Private _rcv_id As String
        Private _rep_loc_id As String
        Private _pty_id As String
        Private _specific_limit As String
        Private _reporting_threshold_percent As String
        Private _rep_loc_code As String
        Private _description As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _pty_full_name As String
        Private _aggregate_specific_limit As String
        Private _maximum_benefit As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rcv_id() As String
            Get
                Return Me._rcv_id
            End Get
            Set(ByVal value As String)
                If Me._rcv_id <> value Then
                    Me._rcv_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property specific_limit() As String
            Get
                Return Me._specific_limit
            End Get
            Set(ByVal value As String)
                If Me._specific_limit <> value Then
                    Me._specific_limit = value
                End If
            End Set
        End Property

        Public Property reporting_threshold_percent() As String
            Get
                Return Me._reporting_threshold_percent
            End Get
            Set(ByVal value As String)
                If Me._reporting_threshold_percent <> value Then
                    Me._reporting_threshold_percent = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property pty_full_name() As String
            Get
                Return Me._pty_full_name
            End Get
            Set(ByVal value As String)
                If Me._pty_full_name <> value Then
                    Me._pty_full_name = value
                End If
            End Set
        End Property

        Public Property aggregate_specific_limit() As String
            Get
                Return Me._aggregate_specific_limit
            End Get
            Set(ByVal value As String)
                If Me._aggregate_specific_limit <> value Then
                    Me._aggregate_specific_limit = value
                End If
            End Set
        End Property

        Public Property maximum_benefit() As String
            Get
                Return Me._maximum_benefit
            End Get
            Set(ByVal value As String)
                If Me._maximum_benefit <> value Then
                    Me._maximum_benefit = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelSpecific(ByVal rag_id As String, ByVal SpecificXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rcv_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim SpecificQuery As String = " DECLARE	    " & _
                                            " 	l_rag_type  VARCHAR2(10);	" & _
                                            " 	l_clob      CLOB ;	        " & _
                                            "   l_err_point NUMBER := 0 ;   " & _
                                            " BEGIN	    " & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " 	l_clob := :P_REINS_CVG_SPEC_XML ;	        " & _
                                            " 	FOR reins_cvg_spec IN(	    " & _
                                            " 		SELECT	                " & _
                                            " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/RCV_ID'))  			    rcv_id			    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/SPECIFIC_LMT'))			limit	            " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/AGG_SPECIFIC_LMT'))		agg_spec_lmt	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/MAXIMUM_BEN'))			maximum_benefit		" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/REPORT_THRESH'))			reporting_threshold	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/REP_LOC_ID'))			rep_loc_id	        " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/PTY_ID'))			    pty_id			    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_SPEC/CVG_MODE'))			    cvg_mode	        " & _
                                            " 	 	FROM	                " & _
                                            " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_COVERAGES/REINS_CVG_SPEC')))  X	        " & _
                                            " 		)	                    " & _
                                            " 	LOOP	                    " & _
                                            " 		IF reins_cvg_spec.cvg_mode = 'INSERT' THEN	" & _
                                            "           l_err_point := 1 ;  " & _
                                            " 			SELECT rag_type INTO l_rag_type FROM reins_agreements WHERE rag_id = :P_RAG_ID ; 		    " & _
                                            " 			IF l_rag_type <> 'SPEC' THEN	        " & _
                                            " 				:P_MESSAGE := 'Error : The Reinsurance agreement type does not match the data being entered.' ;	" & _
                                            " 				RETURN ;	    " & _
                                            " 			END IF ;		    " & _
                                            "           l_err_point := 2 ;  " & _
                                            " 			INSERT INTO	        " & _
                                            " 			   reins_coverages(	" & _
                                            " 					rcv_type	" & _
                                            " 					, specific_limit	            " & _
                                            " 					, aggregate_specific_limit	    " & _
                                            " 					, maximum_benefit	" & _
                                            " 					, reporting_threshold_percent	" & _
                                            " 					, rep_loc_id	                " & _
                                            " 					, rag_id 	                    " & _
                                            " 					, pty_id	                    " & _
                                            " 					)		    " & _
                                            " 				VALUES(	        " & _
                                            " 					'SPEC'	    " & _
                                            " 					, reins_cvg_spec.limit	                " & _
                                            " 					, reins_cvg_spec.agg_spec_lmt		    " & _
                                            " 					, reins_cvg_spec.maximum_benefit		" & _
                                            " 					, reins_cvg_spec.reporting_threshold	" & _
                                            " 					, reins_cvg_spec.rep_loc_id		        " & _
                                            " 					, :P_RAG_ID	                            " & _
                                            " 					, reins_cvg_spec.pty_id	                " & _
                                            " 					) 	                                    " & _
                                            " 				RETURNING	                                " & _
                                            " 					rcv_id			    " & _
                                            " 				INTO	                " & _
                                            " 					:P_RCV_ID ;	        " & _
                                            " 		ELSIF reins_cvg_spec.cvg_mode = 'UPDATE' THEN		" & _
                                            "           l_err_point := 3 ;          " & _
                                            " 			UPDATE	                    " & _
                                            " 				reins_coverages	        " & _
                                            " 			SET	                        " & _
                                            " 				 specific_limit 		= reins_cvg_spec.limit	            " & _
                                            " 				, aggregate_specific_limit	= reins_cvg_spec.agg_spec_lmt	" & _
                                            " 				, maximum_benefit		= reins_cvg_spec.maximum_benefit	" & _
                                            " 				, reporting_threshold_percent	= reins_cvg_spec.reporting_threshold	" & _
                                            " 				, rep_loc_id			= reins_cvg_spec.rep_loc_id		    " & _
                                            " 				, pty_id			= reins_cvg_spec.pty_id 	            " & _
                                            " 			WHERE	    " & _
                                            " 				rcv_id = reins_cvg_spec.rcv_id ;	    " & _
                                            " 				:P_RCV_ID := reins_cvg_spec.rcv_id ;    " & _
                                            " 		ELSIF reins_cvg_spec.cvg_mode = 'DELETE' THEN	" & _
                                            "           	l_err_point := 4 ;                      " & _
                                            " 			DELETE FROM reins_coverages WHERE rcv_id = reins_cvg_spec.rcv_id ;	        " & _
                                            " 			:P_RCV_ID := NULL ;     " & _
                                            " 		END IF ;	                " & _
                                            " 	END LOOP ;	                    " & _
                                            " 	:P_MESSAGE := 'SUCCESS' ;	    " & _
                                            " EXCEPTION	                        " & _
                                            "       WHEN OTHERS THEN	        " & _
                                            "       :P_MESSAGE := 'ERROR - '||  l_err_point || ' IN MNG_REINS_CVG_SPEC - ' || SQLERRM ;	" & _
                                            " 		:P_RCV_ID := NULL ;     " & _
                                            "       ROLLBACK ;	            " & _
                                            " END ; "

            cmd = New OracleCommand(SpecificQuery, con)
            cmd.Parameters.Add("P_REINS_CVG_SPEC_XML", OracleType.Clob).Value = SpecificXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rcv_id = New OracleParameter("P_RCV_ID", OracleType.Number, 10)
            rcv_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rcv_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rcv_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    ''---- Specific Tab Part - End ----

    '---- Risk Pool Tab Part - Begin ----
    '' Changed by Ramsekar K on 31-Dec-2019 - For Member ID.
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindRiskPoolSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper

        If context("matchStr").ToString <> "" Then

            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" AND ( fid_ssn LIKE '{0}' OR member_id LIKE '{0}' OR pty_num LIKE '{0}%' OR first_name LIKE '{0}%' OR name LIKE '{0}%' )", matchStr)
            Else
                EnterKeyCond = String.Format(" AND ( fid_ssn LIKE '%{0}%' OR member_id LIKE '%{0}%' OR pty_num LIKE '{0}%' OR first_name LIKE '{0}%' OR name LIKE '{0}%' )", matchStr)
            End If

            query = " SELECT " &
                             " pa.pty_id " &
                             " , pa.fid_ssn " &
                             " , pa.member_id " &
                             " , pa.pty_num " &
                             " , pa.first_name " &
                             " , pa.name " &
                             " , trim(pa.name) || DECODE(pa.suffix, NULL, NULL, ' ' || trim(pa.suffix) ) || decode(pa.first_name, null, '', ', ') || trim(pa.first_name ) || DECODE(pa.middle_initial, NULL, NULL, ' ' || trim(pa.middle_initial)) mergeName " &
                    " FROM " &
                             " parties pa " &
                    " WHERE " &
                             " EXISTS  " &
                                       " ( SELECT  " &
                                                   " pty_id  " &
                                       "   FROM  " &
                                                   " plan_participants pp " &
                                       "   WHERE  " &
                                                   " pa.pty_id = pp.pty_id " &
                                                   " AND " &
                                                    " EXISTS " &
                                                        " ( SELECT  " &
                                                                    " pln_id  " &
                                                        "   FROM  " &
                                                                    " plans p " &
                                                        " WHERE  " &
                                                                    " grp_id = " & context("grp_id").ToString &
                                                                    " AND pp.pln_id = p.pln_id) " &
                                        " ) " &
                                        EnterKeyCond &
                    " ORDER BY " &
                                " 	pa.pty_num "

            Dim conRisk As New OracleConnection
            conRisk.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdRisk As New OracleCommand(query, conRisk)
            Dim daRisk As New OracleDataAdapter(cmdRisk)
            Dim dtRisk As New DataTable()

            Try
                conRisk.Open()
                daRisk.Fill(dtRisk)
                For Each dtRow As DataRow In dtRisk.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString
                    itemData.Value = dtRow("pty_id").ToString
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString
                    itemData.Attributes("pty_num") = dtRow("pty_num").ToString
                    itemData.Attributes("first_name") = dtRow("first_name").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
                    itemData.Attributes("mergeName") = dtRow("mergeName").ToString
                    itemData.Attributes("member_id") = dtRow("member_id").ToString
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
                dtRisk.Dispose()
                daRisk.Dispose()
                cmdRisk.Dispose()
                conRisk.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Changed by Ramsekar K on 31-Dec-2019 - For Member ID.
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRiskPool(ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RiskPool)
        Dim conRisk As New OracleConnection
        Dim l_connstr As New ConnString
        conRisk.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRisk As New OracleCommand
        Dim daRisk As New OracleDataAdapter
        Dim dsRisk As New DataSet
        Dim ReinsRiskPool As New RiskPool
        Dim queryRisk As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ReinsRiskList As New System.Collections.Generic.List(Of RiskPool)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReinsRiskPool = New RiskPool
            ReinsRiskPool.ErrMsg = "Session Expired"
            ReinsRiskList.Add(ReinsRiskPool)
            Return ReinsRiskList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Or expression.FieldName = "term_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rep_loc_code, fid_ssn "
        End If

        Try
            conRisk.Open()

            queryRisk = " SELECT	    " &
                             " 	q.*	    " &
                             " 	, Count(*) OVER()                                   HeaderCnt	    " &
                             " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " &
                             " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " &
                        " FROM  	    " &
                             " 	(	    " &
                                    " SELECT	" &
                                        " 	rc.rcv_id	        " &
                                        " 	, rc.pty_id	        " &
                                        " 	, p.fid_ssn	        " &
                                        "   , p.member_id       " &
                                        " 	, rc.effective_date	" &
                                        " 	, rc.term_date	    " &
                                        " 	, rc.premium_amount	" &
                                        " 	, (select rep_loc_code from reporting_locations where rep_loc_id = rc.rep_loc_id) rep_loc_code	" &
                                        " 	, substr(PTY_PKG.GET_PTY_NAME(rc.pty_id),1, 255)	pty_full_name	" &
                                    " FROM	    " &
                                        " 	reins_coverages rc	" &
                                        " 	JOIN parties p ON ( p.pty_id = rc.pty_id )	            " &
                                    " WHERE	    " &
                                        " 	rc.rcv_type = 'RISK'	    " &
                                        " 	and rc.rag_id = " & rag_id &
                                    " ORDER BY	" &
                                        " 	rep_loc_code	    " &
                                        " 	, p.fid_ssn	        " &
                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdRisk = New OracleCommand(queryRisk, conRisk)
            daRisk.SelectCommand = cmdRisk
            daRisk.Fill(dsRisk)

            For Each drRisk As DataRow In dsRisk.Tables(0).Rows
                ReinsRiskPool = New RiskPool
                ReinsRiskPool.rcv_id = drRisk("rcv_id").ToString
                ReinsRiskPool.pty_id = drRisk("pty_id").ToString
                ReinsRiskPool.fid_ssn = drRisk("fid_ssn").ToString
                ReinsRiskPool.member_id = drRisk("member_id").ToString
                ReinsRiskPool.pty_full_name = drRisk("pty_full_name").ToString

                If drRisk("effective_date").ToString <> "" Then
                    ReinsRiskPool.effective_date = Format(drRisk("effective_date"), "MM-dd-yyyy")
                End If

                If drRisk("term_date").ToString <> "" Then
                    ReinsRiskPool.term_date = Format(drRisk("term_date"), "MM-dd-yyyy")
                End If

                ReinsRiskPool.premium_amount = String.Format("{0:n2}", drRisk("premium_amount"))
                ReinsRiskPool.RowCount = drRisk("HeaderCnt").ToString
                ReinsRiskPool.ErrMsg = "SUCCESS"
                ReinsRiskList.Add(ReinsRiskPool)
            Next

        Catch ex As Exception
            ReinsRiskPool = New RiskPool
            ReinsRiskPool.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReinsRiskList.Add(ReinsRiskPool)
        Finally
            dsRisk.Clear()
            daRisk.Dispose()
            cmdRisk.Dispose()
            conRisk.Close()
        End Try

        Return ReinsRiskList
    End Function

    Public Class RiskPool
        Private _rcv_id As String
        Private _pty_id As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _pty_full_name As String
        Private _effective_date As String
        Private _term_date As String
        Private _premium_amount As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rcv_id() As String
            Get
                Return Me._rcv_id
            End Get
            Set(ByVal value As String)
                If Me._rcv_id <> value Then
                    Me._rcv_id = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property pty_full_name() As String
            Get
                Return Me._pty_full_name
            End Get
            Set(ByVal value As String)
                If Me._pty_full_name <> value Then
                    Me._pty_full_name = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property term_date() As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property premium_amount() As String
            Get
                Return Me._premium_amount
            End Get
            Set(ByVal value As String)
                If Me._premium_amount <> value Then
                    Me._premium_amount = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelRiskPool(ByVal rag_id As String, ByVal RiskPoolXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rcv_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim RiskPoolQuery As String = " DECLARE	    " & _
                                            " 	l_rag_type  VARCHAR2(10);	    " & _
                                            " 	l_clob      CLOB ;	            " & _
                                            "   l_err_point NUMBER := 0 ;   	" & _
                                            " BEGIN	    " & _
                                            " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " 	l_clob := :P_REINS_CVG_RISK_XML ;	        " & _
                                            " 	FOR reins_cvg_risk IN(	        " & _
                                            " 		SELECT	                    " & _
                                            " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_RISK/RCV_ID'))  			    rcv_id		" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_RISK/EFFECTIVE_DATE'))		eff_date	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_RISK/PTY_ID'))			    pty_id	    " & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_RISK/TERM_DATE'))			    term_date	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_RISK/PREMIUM_AMOUNT'))		premium_amt	" & _
                                            " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_CVG_RISK/RISK_MODE'))			    risk_mode	" & _
                                            " 	 	FROM	                    " & _
                                            " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_COVG/REINS_CVG_RISK')))  X	    " & _
                                            " 		)	" & _
                                            " 	LOOP	" & _
                                            " 		IF reins_cvg_risk.risk_mode = 'INSERT' THEN	" & _
                                            "           l_err_point := 1 ;                      " & _
                                            " 			SELECT rag_type INTO l_rag_type FROM reins_agreements WHERE rag_id = :P_RAG_ID ;	" & _
                                            " 			IF l_rag_type <> 'RISK' THEN	        " & _
                                            " 				:P_MESSAGE := 'Error : The Reinsurance agreement type does not match the data being entered.' ;	" & _
                                            " 				RETURN ;	                        " & _
                                            " 			END IF ;		                        " & _
                                            "           		l_err_point := 2 ;              " & _
                                            " 			INSERT INTO	                " & _
                                            " 			   reins_coverages(	        " & _
                                            " 					effective_date	    " & _
                                            " 					, rcv_type	        " & _
                                            " 					, pty_id	        " & _
                                            " 					, rag_id	        " & _
                                            " 					, term_date	        " & _
                                            " 					, premium_amount	" & _
                                            " 					)		            " & _
                                            " 				VALUES(	                " & _
                                            " 					reins_cvg_risk.eff_date	    " & _
                                            " 					, 'RISK'	                " & _
                                            " 					, reins_cvg_risk.pty_id		" & _
                                            " 					, :P_RAG_ID    	            " & _
                                            " 					, reins_cvg_risk.term_date	" & _
                                            " 					, reins_cvg_risk.premium_amt " & _
                                            " 					) 	            " & _
                                            " 				RETURNING	        " & _
                                            " 					rcv_id			" & _
                                            " 				INTO	            " & _
                                            " 					:P_RCV_ID ;	    " & _
                                            " 		ELSIF reins_cvg_risk.risk_mode = 'UPDATE' THEN		" & _
                                            "           l_err_point := 3 ;      " & _
                                            " 			UPDATE	                " & _
                                            " 				reins_coverages	    " & _
                                            " 			SET	                    " & _
                                            " 				effective_date	= reins_cvg_risk.eff_date	" & _
                                            " 				, pty_id	= reins_cvg_risk.pty_id	        " & _
                                            " 				, term_date	= reins_cvg_risk.term_date		" & _
                                            " 				, premium_amount   = reins_cvg_risk.premium_amt	" & _
                                            " 			WHERE	                " & _
                                            " 				rcv_id = reins_cvg_risk.rcv_id ;	        " & _
                                            " 				:P_RCV_ID := reins_cvg_risk.rcv_id ;        " & _
                                            " 		ELSIF reins_cvg_risk.risk_mode = 'DELETE' THEN	    " & _
                                            "           l_err_point := 4 ;      " & _
                                            " 			DELETE FROM reins_coverages WHERE rcv_id = reins_cvg_risk.rcv_id ;	" & _
                                            " 			:P_RCV_ID := NULL ;     " & _
                                            " 		END IF ;	            " & _
                                            " 	END LOOP ;	                " & _
                                            "  :P_MESSAGE := 'SUCCESS' ;	" & _
                                            " EXCEPTION	                    " & _
                                            "   WHEN OTHERS THEN	        " & _
                                            "       :P_MESSAGE := 'ERROR - '||  l_err_point || ' IN MNG_REINS_CVG_RISK - ' || SQLERRM ;	" & _
                                            " 	    :P_RCV_ID := NULL ;     " & _
                                            "   ROLLBACK ;	                " & _
                                            " END ; "

            cmd = New OracleCommand(RiskPoolQuery, con)
            cmd.Parameters.Add("P_REINS_CVG_RISK_XML", OracleType.Clob).Value = RiskPoolXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rcv_id = New OracleParameter("P_RCV_ID", OracleType.Number, 10)
            rcv_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rcv_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rcv_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    ''---- Risk Pool Tab Part - End ----

    ''---- Tiers Tab Part - Begin ----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTiers(ByVal rag_id As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Tiers)
        Dim conTiers As New OracleConnection
        Dim l_connstr As New ConnString
        conTiers.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdTiers As New OracleCommand
        Dim daTiers As New OracleDataAdapter
        Dim dsTiers As New DataSet
        Dim ReinsTiers As New Tiers
        Dim queryTiers As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ReinsTiersList As New System.Collections.Generic.List(Of Tiers)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReinsTiers = New Tiers
            ReinsTiers.ErrMsg = "Session Expired"
            ReinsTiersList.Add(ReinsTiers)
            Return ReinsTiersList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                l_filterExpression = Replace(l_filterExpression, "RT_NUM", "UPPER(RT_NUM)")
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rt_num "
        End If

        Try
            conTiers.Open()

            queryTiers = " SELECT	    " & _
                             " 	q.*	    " & _
                             " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                             " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                             " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                        " FROM  	    " & _
                             " 	(	    " & _
                                    " SELECT    " & _
                                        " 	rt_id	            " & _
                                        " 	, rt_num	        " & _
                                        " 	, low_amount	    " & _
                                        " 	, high_amount	    " & _
                                        " 	, coverage_percent	" & _
                                    " FROM	    " & _
                                        " 	reins_tiers	        " & _
                                    " WHERE	    " & _
                                        " 	rag_id = " & rag_id & _
                                    " ORDER BY	" & _
                                        " 	rt_num   " & _
                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdTiers = New OracleCommand(queryTiers, conTiers)
            daTiers.SelectCommand = cmdTiers
            daTiers.Fill(dsTiers)

            For Each drTiers As DataRow In dsTiers.Tables(0).Rows
                ReinsTiers = New Tiers
                ReinsTiers.rt_id = drTiers("rt_id").ToString
                ReinsTiers.rt_num = drTiers("rt_num").ToString
                ReinsTiers.low_amount = String.Format("{0:n2}", drTiers("low_amount"))
                ReinsTiers.high_amount = String.Format("{0:n2}", drTiers("high_amount"))
                ReinsTiers.coverage_percent = String.Format("{0:n3}", drTiers("coverage_percent"))
                ReinsTiers.RowCount = drTiers("HeaderCnt").ToString
                ReinsTiers.ErrMsg = "SUCCESS"
                ReinsTiersList.Add(ReinsTiers)
            Next

        Catch ex As Exception
            ReinsTiers = New Tiers
            ReinsTiers.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReinsTiersList.Add(ReinsTiers)
        Finally
            dsTiers.Clear()
            daTiers.Dispose()
            cmdTiers.Dispose()
            conTiers.Close()
        End Try

        Return ReinsTiersList
    End Function

    Public Class Tiers
        Private _rt_id As String
        Private _rt_num As String
        Private _low_amount As String
        Private _high_amount As String
        Private _coverage_percent As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rt_id() As String
            Get
                Return Me._rt_id
            End Get
            Set(ByVal value As String)
                If Me._rt_id <> value Then
                    Me._rt_id = value
                End If
            End Set
        End Property

        Public Property rt_num() As String
            Get
                Return Me._rt_num
            End Get
            Set(ByVal value As String)
                If Me._rt_num <> value Then
                    Me._rt_num = value
                End If
            End Set
        End Property

        Public Property low_amount() As String
            Get
                Return Me._low_amount
            End Get
            Set(ByVal value As String)
                If Me._low_amount <> value Then
                    Me._low_amount = value
                End If
            End Set
        End Property

        Public Property high_amount() As String
            Get
                Return Me._high_amount
            End Get
            Set(ByVal value As String)
                If Me._high_amount <> value Then
                    Me._high_amount = value
                End If
            End Set
        End Property

        Public Property coverage_percent() As String
            Get
                Return Me._coverage_percent
            End Get
            Set(ByVal value As String)
                If Me._coverage_percent <> value Then
                    Me._coverage_percent = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelTiers(ByVal rag_id As String, ByVal TiersXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim rt_id As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim TiersQuery As String = " DECLARE	                " & _
                                        " 	l_clob      CLOB ;	    " & _
                                        " BEGIN	                    " & _
                                        " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	    " & _
                                        " 	l_clob := :P_REINS_TIERS_XML ;	                " & _
                                        " 	FOR reins_tiers_rec IN(	" & _
                                        " 		SELECT	            " & _
                                        " 			TRIM(EXTRACTVALUE(VALUE(X), '/REINS_TIERS/RT_ID'))  			rt_id		" & _
                                        " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_TIERS/LOW_AMOUNT'))		low_amt	    " & _
                                        " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_TIERS/HIGH_AMOUNT'))		high_amt	" & _
                                        " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_TIERS/COVERAGE_PERCENT'))	cvg_percent	" & _
                                        " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_TIERS/RT_NUM'))			rt_num    	" & _
                                        " 			, TRIM(EXTRACTVALUE(VALUE(X), '/REINS_TIERS/TIER_MODE'))		tier_mode	" & _
                                        " 	 	FROM	            " & _
                                        " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/REINS_AGREE_TIERS/REINS_TIERS')))  X	" & _
                                        " 		)	                " & _
                                        " 	LOOP	                " & _
                                        " 		IF reins_tiers_rec.tier_mode = 'INSERT' THEN	" & _
                                        " 			INSERT INTO	                " & _
                                        " 			   reins_tiers(	            " & _
                                        " 					rag_id	            " & _
                                        " 					, low_amount	    " & _
                                        " 					, high_amount	    " & _
                                        " 					, coverage_percent	" & _
                                        " 					, rt_num		    " & _
                                        " 					)		            " & _
                                        " 				VALUES(	                " & _
                                        " 					:P_RAG_ID	        " & _
                                        " 					, reins_tiers_rec.low_amt	        " & _
                                        " 					, reins_tiers_rec.high_amt	        " & _
                                        " 					, reins_tiers_rec.cvg_percent	    " & _
                                        " 					, reins_tiers_rec.rt_num    		" & _
                                        " 					) 	    " & _
                                        " 				RETURNING	" & _
                                        " 					rt_id	    	    " & _
                                        " 				INTO	    " & _
                                        " 					:P_RT_ID ;	        " & _
                                        " 		ELSIF reins_tiers_rec.tier_mode = 'UPDATE' THEN	" & _
                                        " 			UPDATE	        " & _
                                        " 				reins_tiers	" & _
                                        " 			SET	            " & _
                                        "				low_amount		= reins_tiers_rec.low_amt	        " & _
                                        " 				, high_amount		= reins_tiers_rec.high_amt	    " & _
                                        " 				, coverage_percent	= reins_tiers_rec.cvg_percent	" & _
                                        " 				, rt_num 		= reins_tiers_rec.rt_num    	    " & _
                                        " 			WHERE	        " & _
                                        " 				rt_id = reins_tiers_rec.rt_id ;	                    " & _
                                        "               :P_RT_ID := reins_tiers_rec.rt_id ;                 " & _
                                        " 		ELSIF reins_tiers_rec.tier_mode = 'DELETE' THEN	            " & _
                                        " 			DELETE FROM reins_tiers WHERE rt_id = reins_tiers_rec.rt_id ;		" & _
                                        "           :P_RT_ID := NULL ;                                      " & _
                                        " 		END IF ;	        " & _
                                        " 	END LOOP ;	            " & _
                                        "   :P_MESSAGE := 'SUCCESS' ;	" & _
                                        " EXCEPTION	                " & _
                                        "       WHEN OTHERS THEN	" & _
                                        "       :P_MESSAGE := 'ERROR IN INSERTING/UPDATING/DELETING REINS_TIERS - ' || SQLERRM ;	" & _
                                        "       :P_RT_ID := NULL ;                                      " & _
                                        "       ROLLBACK ;	        " & _
                                        " END ; "


            cmd = New OracleCommand(TiersQuery, con)
            cmd.Parameters.Add("P_REINS_TIERS_XML", OracleType.Clob).Value = TiersXML
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number, 10).Value = IIf(rag_id = "", DBNull.Value, rag_id)

            rt_id = New OracleParameter("P_RT_ID", OracleType.Number, 10)
            rt_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rt_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString + "|" + rt_id.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    ''---- Tiers Grid Part - End ----

    ''---- Copy Button Part - Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopyReinsAgg(ByVal rag_id As String, ByVal months As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try

            Dim CopyQuery As String = " BEGIN " & _
                                      "     reins_pkg.reins_agreement_copy ( :P_RAG_ID, :P_MONTHS ); " & _
                                      "     :P_MESSAGE := 'SUCCESS' ; " & _
                                      " EXCEPTION " & _
                                      "     WHEN OTHERS THEN " & _
                                      "     :P_MESSAGE := 'ERROR IN GETTING REINS AGREEMENT COPY - ' || SQLERRM ; " & _
                                      "     ROLLBACK; " & _
                                      " END ; "

            con.Open()
            cmd = New OracleCommand(CopyQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number).Value = rag_id
            cmd.Parameters.Add("P_MONTHS", OracleType.Number).Value = months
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
    ''---- Copy Button Part - End -----

    ''---- Build Reporting Periods Part - Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BuilRepPeriods(ByVal rag_id As String, ByVal paid_effective_date As String, ByVal paid_term_date As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try

            Dim BuildRepQuery As String = " DECLARE     " & _
                                             " l_cnt number := 0; " & _
                                             " BEGIN    " & _
                                                         " select count(*) into l_cnt       " & _
                                                         " from REINS_AGREEMENT_REP_PERIODS " & _
                                                         " where rag_id = :P_RAG_ID ;       " & _
                                                         " if l_cnt > 0                     " & _
                                                         " then                             " & _
                                                         " :P_MESSAGE := 'Reinsurance Agreement already has Reporting Period(s) defined.';  " & _
                                             " RETURN;              " & _
                                                         " end if;  " & _
                                                         " reins_pkg.reins_mk_rep_periods ( " & _
                                                         " :P_RAG_ID                    " & _
                                                         " , :P_PAID_EFFECTIVE_DATE     " & _
                                                         " , :P_PAID_TERM_DATE          " & _
                                                         " );       " & _
                                                         " commit;  " & _
                                                         " :P_MESSAGE := 'SUCCESS' ;               " & _
                                             " EXCEPTION            " & _
                                                   " WHEN OTHERS THEN   " & _
                                                   " :P_MESSAGE := 'ERROR IN BUILDING REPORTING PERIODS - '||SQLERRM ;                      " & _
                                                   " ROLLBACK;          " & _
                                             " END ; "

            con.Open()
            cmd = New OracleCommand(BuildRepQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_RAG_ID", OracleType.Number).Value = rag_id
            cmd.Parameters.Add("P_PAID_EFFECTIVE_DATE", OracleType.DateTime).Value = paid_effective_date
            cmd.Parameters.Add("P_PAID_TERM_DATE", OracleType.DateTime).Value = paid_term_date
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
    ''---- Build Reporting Periods Part - End -----

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
