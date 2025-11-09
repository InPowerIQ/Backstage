'=====================================================================================
'' Purpose : Commission Receivables
''
''   Who                    When                 What  
'' ----------            -----------            -------
''  Prasanna              28-Aug-2015           Initial
''  
'' Jaiyanthi              23-Oct-2015            Added Page_Unload Event  
''
'' Jaiyanthi              02-Nov-2015            Filter Set to Not Case Sensitive,Show Filter-Hide Filter Width changed
''
'' Vigneshwari            29-Dec-2015            When add edit select row,table name change in edsCommReceivables,rcbCommPlan width changes 
''
'' Jaiyanthi              16-Mar-2016            Revisit     
'' , Prasanna
''
'' Jaiyanthi,             13-Apr-2016           Changed rgCommReceivables to Batch Edit.
'' Karthik
''
'' Vignesh Babu.S.S       16-Nov-2016           To Remove "matchStr" IF Condition in "GetCommPlans" Page Method to Bind All Records.
'' 
'' Shabitha S             14-Apr-2017           Changed orderBY in Comm_receivables and Page Size to 100.
''
'' Balkis                 18-Apr-2017           Show dropdown for Policy column in filter. 
''                                              While click add, if filter is shown, hide the filter and add the record.
''                                              Changed order by.
''
'' Karthik                12-May-2017           Allowed multiple delete option in rgCommReceivables grid.
''
'' PRIYANKA.C.S.          26-July-2017          Clientside conversion.
''
'' Karthik                09-Aug-2017           Reverted back the client side conversion changes.
''
'' PRIYANKA.C.S.          30-Aug-2017           Clientside conversion.
''
'' PRIYANKA.C.S.          05-Oct-2017           Fixed the issuse in rcbCommPlan Combo Box.
''
'' PRIYANKA.C.S.          24-Oct-2017           Fixed the enter key issuse in rcbCommPlan Combo Box.
''
'' Saranya R              01-Apr-2020           Change the datatype of oracle parameter from 'varchar' into 'char' – Oracle cloud Migration 
'==========================================================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class CommReceivables
    Inherits System.Web.UI.Page
    Shared query As Object

    Protected Sub page_Load(ByVal Sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbCommGroups As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbCommGroups.OnClientSelectedIndexChanged = "rcbCommGroups_OnClientSelectedIndexChanged"
        rcbCommGroups.OnClientTextChange = "rcbCommGroups_OnClientTextChange"
        rcbCommGroups.OnClientDropDownOpening = "rcbCommGroups_OnClientDropDownOpening"
        rcbCommGroups.AutoPostBack = False
        rcbCommGroups.Width = Unit.Pixel(300)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCommRec(ByVal hfCommGrpID As String, ByVal pageIndex As Int32, ByVal SortExpression As String, ByVal filterExpression As String, ByVal pageSize As Int32) As System.Collections.Generic.IList(Of CommReceivables)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CommReceivables As New System.Collections.Generic.List(Of CommReceivables)
        Dim l_CommReceivables As New CommReceivables
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty
        Dim l_CommGroupID As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CommReceivables.ErrMsg = "Session Expired"
            CommReceivables.Add(l_CommReceivables)
            Return CommReceivables
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)
        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "q.DueEndDate Desc, q.DueFromDate Desc, q.CarrierNum, q.PlanCode", SortExpression)

        If hfCommGrpID = "" Then
            l_CommGroupID = 0

        Else
            l_CommGroupID = hfCommGrpID
        End If

        Try
            query = " SELECT * FROM ( " & _
                                         "  SELECT    q.*  " & _
                                            "  , Count(*) OVER() CommRecClientRowCount  " & _
                                            "  , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                                       " FROM ( " & _
                                            " SELECT " & _
                                                 " cr.comm_rcv_id " & _
                                                 " , trunc(cr.start_date)		    DueFromDate " & _
                                                 " , trunc(cr.end_date)		        DueEndDate " & _
                                                 " , cr.receivable_type		    ReceivableType " & _
                                                 " , cr.gl_date			        GlDate " & _
                                                 " , cr.comm_pln_id             comm_pln_id" & _
                                                 " , cr.auto_generated_flag	    Autoflag " & _
                                                 " , cr.remarks		            Remarks " & _
                                                 " , cr.actual_comm_amount	    ActualCommAmt " & _
                                                 " , cr.actual_premium_amount	ActualPremiumAmt " & _
                                                 " , cr.actual_headcount		ActualHeadcount " & _
                                                 " , cr.comm_rec_hdr_id " & _
                                                 " , cr.actual_comm_percent	    ActualCommPer " & _
                                                 " , cp.policy_number		    Policy " & _
                                                 " , cp.product_type		    ProductType " & _
                                                 " , cp.comm_grp_id " & _
                                                 " , cpt.comm_pln_typ_code	    PlanCode " & _
                                                 " , p.pty_num		            CarrierNum " & _
                                                 " , p.name			            CarrierName " & _
                                                 " , trunc(crh.received_date)		    RecdDate " & _
                                      " FROM " & _
                                                   " comm_receivables  cr " & _
                                      " JOIN " & _
                                                   " comm_plans cp ON (cp.comm_pln_id = cr.comm_pln_id) " & _
                                      " JOIN " & _
                                                   " comm_plan_types cpt ON (cpt.comm_pln_typ_id = cp.comm_pln_typ_id) " & _
                                      " JOIN " & _
                                                    " parties p ON (cp.carrier_pty_id = p.pty_id) " & _
                                      " LEFT JOIN " & _
                                                    " comm_receipt_hdrs crh ON (crh.comm_rec_hdr_id =cr.comm_rec_hdr_id)" & _
                                      " WHERE " & _
                                                    "cp.comm_grp_id = " & l_CommGroupID & _
                                                    " ) q WHERE 1=1  " & filterExpression.ToUpper & _
                                      "  ) " & _
                             " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CommReceivables = New CommReceivables
                l_CommReceivables.comm_rcv_id = dr("comm_rcv_id").ToString
                If dr("DueFromDate").ToString <> "" Then
                    l_CommReceivables.DueFromDate = Format(dr("DueFromDate"), "MM-dd-yyyy")
                End If
                If dr("DueEndDate").ToString <> "" Then
                    l_CommReceivables.DueEndDate = Format(dr("DueEndDate"), "MM-dd-yyyy")
                End If
                If dr("GlDate").ToString <> "" Then
                    l_CommReceivables.GlDate = Format(dr("GlDate"), "MM-dd-yyyy")
                End If
                If dr("RecdDate").ToString <> "" Then
                    l_CommReceivables.RecdDate = Format(dr("RecdDate"), "MM-dd-yyyy")
                Else
                    l_CommReceivables.RecdDate = " "
                End If
                If dr("ActualCommAmt").ToString <> "" Then
                    l_CommReceivables.ActualCommAmt = String.Format("{0:n2}", dr("ActualCommAmt"))
                Else
                    l_CommReceivables.ActualCommAmt = ""
                End If
                If dr("ActualPremiumAmt").ToString <> "" Then
                    l_CommReceivables.ActualPremiumAmt = String.Format("{0:n2}", dr("ActualPremiumAmt"))
                Else
                    l_CommReceivables.ActualPremiumAmt = ""
                End If
                If dr("ActualCommPer").ToString <> "" Then
                    l_CommReceivables.ActualCommPer = String.Format("{0:n2}", dr("ActualCommPer"))
                Else
                    l_CommReceivables.ActualCommPer = ""
                End If
                If dr("ActualHeadcount").ToString <> "" Then
                    l_CommReceivables.ActualHeadcount = dr("ActualHeadcount")
                Else
                    l_CommReceivables.ActualHeadcount = ""
                End If
                l_CommReceivables.comm_rec_hdr_id = dr("comm_rec_hdr_id").ToString
                l_CommReceivables.ReceivableType = dr("ReceivableType").ToString
                l_CommReceivables.Policy = dr("Policy").ToString
                l_CommReceivables.ProductType = dr("ProductType").ToString
                l_CommReceivables.comm_grp_id = dr("comm_grp_id").ToString
                l_CommReceivables.PlanCode = dr("PlanCode").ToString
                l_CommReceivables.CarrierNum = dr("CarrierNum").ToString
                l_CommReceivables.CarrierName = dr("CarrierName").ToString
                l_CommReceivables.comm_pln_id = dr("comm_pln_id").ToString
                If dr("Remarks").ToString <> "" Then
                    l_CommReceivables.Remarks = dr("Remarks")
                Else
                    l_CommReceivables.Remarks = " "
                End If
                l_CommReceivables.Autoflag = dr("Autoflag").ToString
                l_CommReceivables.CommRecClientRowCount = dr("CommRecClientRowCount").ToString
                l_CommReceivables.ErrMsg = "SUCCESS"
                CommReceivables.Add(l_CommReceivables)
            Next

        Catch ex As Exception
            l_CommReceivables = New CommReceivables
            l_CommReceivables.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CommReceivables.Add(l_CommReceivables)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CommReceivables
    End Function

    Public Class CommReceivables
        Private _ErrMsg As String
        Private _comm_rcv_id As String
        Private _DueFromDate As String
        Private _DueEndDate As String
        Private _ReceivableType As String
        Private _GlDate As String
        Private _comm_pln_id As String
        Private _Autoflag As String
        Private _Remarks As String
        Private _ActualCommAmt As String
        Private _ActualPremiumAmt As String
        Private _ActualHeadcount As String
        Private _comm_rec_hdr_id As String
        Private _ActualCommPer As String
        Private _Policy As String
        Private _ProductType As String
        Private _comm_grp_id As String
        Private _PlanCode As String
        Private _CarrierNum As String
        Private _CarrierName As String
        Private _RecdDate As String
        Private _CommRecClientRowCount As String

        Public Property CommRecClientRowCount As String
            Get
                Return Me._CommRecClientRowCount
            End Get
            Set(ByVal value As String)
                If Me._CommRecClientRowCount <> value Then
                    Me._CommRecClientRowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property comm_rcv_id As String
            Get
                Return Me._comm_rcv_id
            End Get
            Set(ByVal value As String)
                If Me._comm_rcv_id <> value Then
                    Me._comm_rcv_id = value
                End If
            End Set
        End Property

        Public Property DueFromDate As String
            Get
                Return Me._DueFromDate
            End Get
            Set(ByVal value As String)
                If Me._DueFromDate <> value Then
                    Me._DueFromDate = value
                End If
            End Set
        End Property

        Public Property DueEndDate As String
            Get
                Return Me._DueEndDate
            End Get
            Set(ByVal value As String)
                If Me._DueEndDate <> value Then
                    Me._DueEndDate = value
                End If
            End Set
        End Property
        Public Property ReceivableType As String
            Get
                Return Me._ReceivableType
            End Get
            Set(ByVal value As String)
                If Me._ReceivableType <> value Then
                    Me._ReceivableType = value
                End If
            End Set
        End Property
        Public Property GlDate As String
            Get
                Return Me._GlDate
            End Get
            Set(ByVal value As String)
                If Me._GlDate <> value Then
                    Me._GlDate = value
                End If
            End Set
        End Property
        Public Property comm_pln_id As String
            Get
                Return Me._comm_pln_id
            End Get
            Set(ByVal value As String)
                If Me._comm_pln_id <> value Then
                    Me._comm_pln_id = value
                End If
            End Set
        End Property
        Public Property Autoflag As String
            Get
                Return Me._Autoflag
            End Get
            Set(ByVal value As String)
                If Me._Autoflag <> value Then
                    Me._Autoflag = value
                End If
            End Set
        End Property
        Public Property Remarks As String
            Get
                Return Me._Remarks
            End Get
            Set(ByVal value As String)
                If Me._Remarks <> value Then
                    Me._Remarks = value
                End If
            End Set
        End Property
        Public Property ActualCommAmt As String
            Get
                Return Me._ActualCommAmt
            End Get
            Set(ByVal value As String)
                If Me._ActualCommAmt <> value Then
                    Me._ActualCommAmt = value
                End If
            End Set
        End Property
        Public Property ActualPremiumAmt As String
            Get
                Return Me._ActualPremiumAmt
            End Get
            Set(ByVal value As String)
                If Me._ActualPremiumAmt <> value Then
                    Me._ActualPremiumAmt = value
                End If
            End Set
        End Property
        Public Property ActualHeadcount As String
            Get
                Return Me._ActualHeadcount
            End Get
            Set(ByVal value As String)
                If Me._ActualHeadcount <> value Then
                    Me._ActualHeadcount = value
                End If
            End Set
        End Property
        Public Property comm_rec_hdr_id As String
            Get
                Return Me._comm_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._comm_rec_hdr_id <> value Then
                    Me._comm_rec_hdr_id = value
                End If
            End Set
        End Property
        Public Property ActualCommPer As String
            Get
                Return Me._ActualCommPer
            End Get
            Set(ByVal value As String)
                If Me._ActualCommPer <> value Then
                    Me._ActualCommPer = value
                End If
            End Set
        End Property
        Public Property Policy As String
            Get
                Return Me._Policy
            End Get
            Set(ByVal value As String)
                If Me._Policy <> value Then
                    Me._Policy = value
                End If
            End Set
        End Property
        Public Property ProductType As String
            Get
                Return Me._ProductType
            End Get
            Set(ByVal value As String)
                If Me._ProductType <> value Then
                    Me._ProductType = value
                End If
            End Set
        End Property
        Public Property comm_grp_id As String
            Get
                Return Me._comm_grp_id
            End Get
            Set(ByVal value As String)
                If Me._comm_grp_id <> value Then
                    Me._comm_grp_id = value
                End If
            End Set
        End Property
        Public Property PlanCode As String
            Get
                Return Me._PlanCode
            End Get
            Set(ByVal value As String)
                If Me._PlanCode <> value Then
                    Me._PlanCode = value
                End If
            End Set
        End Property
        Public Property CarrierNum As String
            Get
                Return Me._CarrierNum
            End Get
            Set(ByVal value As String)
                If Me._CarrierNum <> value Then
                    Me._CarrierNum = value
                End If
            End Set
        End Property
        Public Property CarrierName As String
            Get
                Return Me._CarrierName
            End Get
            Set(ByVal value As String)
                If Me._CarrierName <> value Then
                    Me._CarrierName = value
                End If
            End Set
        End Property
        Public Property RecdDate As String
            Get
                Return Me._RecdDate
            End Get
            Set(ByVal value As String)
                If Me._RecdDate <> value Then
                    Me._RecdDate = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCommPlans(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""
        Dim l_ConnStr As New ConnString
        Dim wherecond As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        'If context("matchStr").ToString <> "" Then
        If context("comm_grp_id").ToString <> "" Then
            match = "cp.comm_grp_id  = " & context("comm_grp_id")
            If context("comm_pln_id") <> "" Then
                match += " AND cp.comm_pln_id = " & context("comm_pln_id")
            End If

            If context("matchStr").ToString <> "" Then
                matchStr = context("matchStr").ToString.ToUpper & "%"
                wherecond = String.Format(" AND (UPPER(p.pty_num) LIKE '{0}' OR UPPER(p.name) LIKE '{0}' OR UPPER(cp.policy_number) LIKE '{0}' OR UPPER(cpt.comm_pln_typ_code) LIKE '{0}'  OR UPPER(cp.product_type) LIKE '{0}' )", matchStr)
            End If

            query = String.Format(" SELECT " & _
                                            " cp.policy_number " & _
                                            " , p.pty_num " & _
                                            " , p.name " & _
                                            " , cpt.comm_pln_typ_code " & _
                                            " , cp.product_type " & _
                                            " , TO_CHAR(cp.effective_date, 'MM-dd-yyyy') EffDate " & _
                                            " , TO_CHAR(cp.renewal_date, 'MM-dd-yyyy') RenewalDate " & _
                                            " , TO_CHAR(cp.termination_date, 'MM-dd-yyyy') TermDate " & _
                                            " , cp.proj_comm_amount " & _
                                            " , cp.proj_comm_percent " & _
                                            " , cp.comm_pln_id " & _
                                    " FROM " & _
                                            " comm_plans		cp " & _
                                            " JOIN parties		p		ON	( p.pty_id = cp.carrier_pty_id ) " & _
                                            " JOIN comm_plan_types	cpt		ON	( cpt.comm_pln_typ_id = cp.comm_pln_typ_id ) " & _
                                    " WHERE " & _
                                            " {0} ", match & _
                                         wherecond)

            Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daCommPlans As New OracleDataAdapter(cmd)
            Dim dtCommPlans As New DataTable()

            Try
                con.Open()
                daCommPlans.Fill(dtCommPlans)

                For Each dtRow As DataRow In dtCommPlans.Rows

                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dtRow("policy_number").ToString()
                    rcbItemData.Value = dtRow("comm_pln_id").ToString()
                    rcbItemData.Attributes.Add("Carrier", dtRow("pty_num").ToString())
                    rcbItemData.Attributes.Add("CarrierName", dtRow("name").ToString())
                    rcbItemData.Attributes.Add("Plan", dtRow("comm_pln_typ_code").ToString())
                    rcbItemData.Attributes.Add("Product", dtRow("product_type").ToString())
                    rcbItemData.Attributes.Add("EffDate", dtRow("EffDate").ToString())
                    rcbItemData.Attributes.Add("RenewalDate", dtRow("RenewalDate").ToString())
                    rcbItemData.Attributes.Add("TermDate", dtRow("TermDate").ToString())
                    rcbItemData.Attributes.Add("ProjComm", dtRow("proj_comm_amount").ToString())
                    rcbItemData.Attributes.Add("ProjCommPercent", dtRow("proj_comm_percent").ToString())
                    rcbItemData.Attributes.Add("CommPlanID", dtRow("comm_pln_id").ToString())
                    result.Add(rcbItemData)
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
                dtCommPlans.Dispose()
                daCommPlans.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        'End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCommReceXML(ByVal CommReceXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(CommReceXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()


            query = " DECLARE " & _
                                " l_act_comm_amt  NUMBER(10) ; " & _
                                                            " BEGIN " & _
                                                                    " FOR comm_rcv IN " & _
                                                                                        " ( " & _
                                                                                            " SELECT " & _
                                                                                                         " TRIM(EXTRACTVALUE(VALUE(X),'comm_rec/comm_rcv_id'))            	  	comm_rcv_id " & _
                                                                                                         ", TRIM(EXTRACTVALUE(VALUE(X),'comm_rec/start_date'))            		start_date " & _
                                                                                                         ", TRIM(EXTRACTVALUE(VALUE(X),'comm_rec/end_date'))           		    end_date " & _
                                                                                                         ", TRIM(EXTRACTVALUE(VALUE(X),'comm_rec/comm_pln_id'))             	comm_pln_id " & _
                                                                                                         ", TRIM(EXTRACTVALUE(VALUE(X),'comm_rec/remarks'))             		remarks " & _
                                                                                                         ", TRIM(EXTRACTVALUE(VALUE(X),'comm_rec/opmode'))             		    opmode " & _
                                                                                                " FROM " & _
                                                                                                         " TABLE(XMLSEQUENCE(XMLTYPE(:P_COMM_RCV_XML).EXTRACT('comm_receivables/comm_rec'))) x " & _
                                                                                            " ) " & _
                                                                                        " LOOP " & _
                                                                                        " BEGIN " & _
                                                                                                    " SELECT " & _
                                                                                                                " actual_comm_amount " & _
                                                                                                    " INTO " & _
                                                                                                                 " l_act_comm_amt " & _
                                                                                                    " FROM " & _
                                                                                                                " comm_receivables " & _
                                                                                                    " WHERE " & _
                                                                                                                " comm_rcv.comm_rcv_id IS NOT NULL " & _
                                                                                                                " AND comm_rcv_id = comm_rcv.comm_rcv_id ; " & _
                                                                                        " EXCEPTION " & _
                                                                                                    " WHEN NO_DATA_FOUND THEN " & _
                                                                                                    " NULL ; " & _
                                                                                        " END ; " & _
                                                                                        " IF  comm_rcv.opmode = 'INSERT' THEN " & _
                                                                                                    " INSERT INTO " & _
                                                                                                            " comm_receivables " & _
                                                                                                                            " ( " & _
                                                                                                                                    " start_date " & _
                                                                                                                                    ", end_date " & _
                                                                                                                                    ", receivable_type " & _
                                                                                                                                    ", proj_headcount " & _
                                                                                                                                    ", proj_comm_percent " & _
                                                                                                                                    ", gl_date " & _
                                                                                                                                    ", comm_pln_id " & _
                                                                                                                                    ", auto_generated_flag " & _
                                                                                                                                    ", remarks	" & _
                                                                                                                            " ) " & _
                                                                                                            " VALUES " & _
                                                                                                                            " ( " & _
                                                                                                                                    " comm_rcv.start_date " & _
                                                                                                                                    ", comm_rcv.end_date " & _
                                                                                                                                    ", 'COMMISSION' " & _
                                                                                                                                    ", 0 " & _
                                                                                                                                    ", 0 " & _
                                                                                                                                    ", trunc(sysdate) " & _
                                                                                                                                    ", comm_rcv.comm_pln_id " & _
                                                                                                                                    ", 'N' " & _
                                                                                                                                    ", comm_rcv.remarks " & _
                                                                                                                            " ) ; " & _
                                                                                            " ELSIF  comm_rcv.opmode = 'UPDATE' THEN " & _
                                                                                                                " IF l_act_comm_amt = 0 THEN " & _
                                                                                                                                 " UPDATE " & _
                                                                                                                                        " comm_receivables " & _
                                                                                                                                " SET " & _
                                                                                                                                        " start_date			= comm_rcv.start_date " & _
                                                                                                                                        ", end_date			    = comm_rcv.end_date " & _
                                                                                                                                        ", comm_pln_id 			= comm_rcv.comm_pln_id " & _
                                                                                                                                        ", remarks 			    = comm_rcv.remarks " & _
                                                                                                                    " WHERE " & _
                                                                                                                                    " comm_rcv_id = comm_rcv.comm_rcv_id ; " & _
                                                                                                                    " ELSE " & _
                                                                                                                            " :P_MESSAGE := 'You can not Update this record.  Please unapply the amount' ; " & _
                                                                                                                                    " RETURN ; " & _
                                                                                        " END IF ; " & _
                                                                                        " ELSIF  comm_rcv.opmode = 'DELETE' THEN " & _
                                                                                                    " IF l_act_comm_amt = 0 THEN " & _
                                                                                                            " DELETE FROM comm_receivables WHERE  comm_rcv_id = comm_rcv.comm_rcv_id ; " & _
                                                                                                    " ELSE " & _
                                                                                                            ":P_MESSAGE := 'You can not delete this record.  Please unapply the amount' ; " & _
                                                                                                            " RETURN ; " & _
                                                                                         " END IF ; " & _
                                                                                         " END IF ;" & _
                                                                                    " END LOOP ; " & _
                                                                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                                                                                " EXCEPTION " & _
                                                                                                            " WHEN OTHERS THEN " & _
                                                                                                                    " :P_MESSAGE := 'ERROR IN MNG_COMM_RECEIVABLES' || SQLERRM ; " & _
                                                                                                                    " ROLLBACK; " & _
                                                                                     " END ;"


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_RCV_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
End Class
