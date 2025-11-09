'================================================================================================================================
' Purpose : To Create Commission Groups.

' Who                When           What
''--------          -------        -------
''Yogesh            09-Oct-15       Intial

''Yogesh            2-Nov-15        Fixed the Filter Upper and lower case issue, Include the page unload, show filter and hide filter alignment.

''Yogesh            22-Dec-15       Fix the ajax issuue while adding and again click the link button and also while adding clear the filters.
''                                  If the page is view visible false the rgplans add button and also click the image button visible false the add button in usercontrol.

'' Yogesh           23-Feb-16       Added the code for redirect to welcome screen & also done if the dropdown is cleared means text box value also should clear.
''
'' Divya Priya      13-Sep-2016     To add style sheet
''
'' Nandhinidevi     21-oct-2016     Change ucAttachment to ucClientAttachments user control.
''
'' Balkis           11-Apr-2017     Assign value for hfPartyType hidden field in corresponding OnClientItemRequesting event.
''
'' Vignesh Babu.S.S 14-Apr-2017     To change Plan Type Combobox to Web Service 
''
'' Rajaganapathy P  14-Nov-2017     Client Side Conversion.
''
'' Rajaganapathy P  21-Dec-2018     Restrict f4,f6 for ViewCommissionGroupsNew.
''
'' K. Jusmitha      20-Jun-2019     Fixed issue while saving plan.
''
'' Pavithra D       21-Jun-2019     Changed position of attachment, Alignment and validation changes.
'' 
'' Surya K          06-Jan-2020     Made changes to fix the issue while tapping the Plan Type comboBox
''
'' Sathish S        10-Feb-2020     To increase rcbCommGroups ComboBox width.
''
'' Sharan M R       24-Feb-2020     To Add where condition in GetCommPlnTypes()
'' , Rubina A                       Made changes to prevent throwing exception from RadComboBox while ItemsRequesting.
'' 
'' Rubina A         28-Feb-2020     Fixed Issue while selecting item from combobox using enter key.
''
'' Saranya R        31-Mar-2020     Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size – Oracle cloud Migration
''================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class Commission_CommissionGroupsNew
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbCommGroups As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbCommGroups.OnClientSelectedIndexChanged = "rcbCommGroups_OnClientSelectedIndexChanged"
        rcbCommGroups.OnClientDropDownClosed = "rcbCommGroup_OnClientDropDownClosed"
        rcbCommGroups.Width = Unit.Pixel(320)

        Dim rcbCarrier As RadComboBox = TryCast(ucParCarrier.FindControl("rcbParties"), RadComboBox)
        rcbCarrier.TabIndex = 12
        rcbCarrier.OnClientSelectedIndexChanged = "rcbCarrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientTextChange = "rcbCarrier_OnClientTextChange"
        rcbCarrier.OnClientItemsRequesting = "rcbCarrier_OnClientItemsRequesting"
        rcbCarrier.Attributes.Add("onKeyDown", String.Format("javascript: return rcbCarrier_onKeyDown(this,event);"))

        Dim rcbAgency As RadComboBox = TryCast(ucParAgency.FindControl("rcbParties"), RadComboBox)
        rcbAgency.TabIndex = 13
        rcbAgency.OnClientSelectedIndexChanged = "rcbAgency_OnClientSelectedIndexChanged"
        rcbAgency.OnClientTextChange = "rcbAgency_OnClientTextChange"
        rcbAgency.OnClientItemsRequesting = "rcbAgency_OnClientItemsRequesting"
        rcbAgency.Attributes.Add("onKeyDown", String.Format("javascript: return rcbAgency_onkeyDown(this,event);"))

        Dim rcbAgent As RadComboBox = TryCast(ucParAgent.FindControl("rcbParties"), RadComboBox)
        rcbAgent.OnClientSelectedIndexChanged = "rcbAgent_OnClientSelectedIndexChanged"
        rcbAgent.OnClientTextChange = "rcbAgent_OnClientTextChange"
        rcbAgent.OnClientItemsRequesting = "rcbAgent_OnClientItemsRequesting"
        rcbAgent.Attributes.Add("onKeyDown", String.Format("javascript: return rcbAgent_onkeyDown(this,event);"))
        rcbAgent.TabIndex = 14

        Dim rcbRegAgent As RadComboBox = TryCast(ucParRegAgent.FindControl("rcbParties"), RadComboBox)
        rcbRegAgent.OnClientSelectedIndexChanged = "rcbRegAgent_OnClientSelectedIndexChanged"
        rcbRegAgent.OnClientTextChange = "rcbRegAgent_OnClientTextChange"
        rcbRegAgent.OnClientItemsRequesting = "rcbRegAgent_OnClientItemsRequesting"
        rcbRegAgent.Attributes.Add("onKeyDown", String.Format("javascript: return rcbRegAgent_onkeyDown(this,event);"))
        rcbRegAgent.TabIndex = 15

        Dim rcbReffBy As RadComboBox = TryCast(ucParRefBy.FindControl("rcbParties"), RadComboBox)
        rcbReffBy.OnClientSelectedIndexChanged = "rcbReffBy_OnClientSelectedIndexChanged"
        rcbReffBy.OnClientTextChange = "rcbReffBy_OnClientTextChange"
        rcbReffBy.OnClientItemsRequesting = "rcbReffBy_OnClientItemsRequesting"
        rcbReffBy.Attributes.Add("onKeyDown", String.Format("javascript: return rcbReffBy_onkeyDown(this,event);"))
        rcbReffBy.TabIndex = 16

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        If Request("Context") = "View" Then
            hfReqContext.Value = Request("Context")
            rgPlans.MasterTableView.GetColumn("EditCommandColumn").Display = False
            rgPlans.MasterTableView.GetColumn("Delete").Display = False
            ibAddNew.Visible = False
            rbSave.Visible = False
            rbCancel.Visible = False
            ibEdit.Visible = False
            rbUpdate.Visible = False
            rbDelete.Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function Selectgroup(ByVal hfCommGrpID As Int32) As System.Collections.Generic.IList(Of Groups)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Groups As New Groups
        Dim query As String = String.Empty
        Dim GroupsList As New System.Collections.Generic.List(Of Groups)

        If HttpContext.Current.Session("username") Is Nothing Then
            Groups = New Groups
            Groups.ErrMsg = "Session Expired"
            GroupsList.Add(Groups)
            Return GroupsList
        End If

        Try
            con.Open()
            query = "SELECT " &
                                        "   cg.comm_grp_id      CommGrpID " &
                                        " , cg.receivable_type  ReceivableType " &
                                        " , cg.name Name" &
                                        " , cg.state State " &
                                        " , cg.grp_id GrpID" &
                                        " , g.grp_id " &
                                        " , g.grp_num " &
                             " FROM " &
                                         " comm_groups    cg  " &
                                         " LEFT JOIN groups         g  ON ( g.grp_id = cg.grp_id ) " &
                             " WHERE " &
                                         " cg.comm_grp_id=" & hfCommGrpID

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Groups = New Groups
                Groups.CommGrpID = dr("CommGrpID").ToString()
                Groups.ReceivableType = dr("ReceivableType").ToString()
                Groups.Name = dr("Name").ToString()
                Groups.State = dr("State").ToString()
                Groups.GrpID = dr("GrpID").ToString()
                Groups.GRP_NUM = dr("grp_num").ToString()
                Groups.grp_id = dr("grp_id").ToString()
                Groups.ErrMsg = "SUCCESS"
                GroupsList.Add(Groups)
            Next

        Catch ex As Exception
            Groups = New Groups
            Groups.ErrMsg = ex.Message.Replace("""", "'")
            GroupsList.Add(Groups)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GroupsList
    End Function

    Public Class Groups
        Private _ErrMsg As String
        Private _CommGrpID As String
        Private _ReceivableType As String
        Private _Name As String
        Private _State As String
        Private _GrpID As String
        Private _GRP_NUM As String
        Private _grp_id As String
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
        Public Property CommGrpID As String
            Get
                Return Me._CommGrpID
            End Get
            Set(ByVal value As String)
                If Me._CommGrpID <> value Then
                    Me._CommGrpID = value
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
        Public Property Name As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property State As String
            Get
                Return Me._State
            End Get
            Set(ByVal value As String)
                If Me._State <> value Then
                    Me._State = value
                End If
            End Set
        End Property
        Public Property GrpID As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property
        Public Property GRP_NUM As String
            Get
                Return Me._GRP_NUM
            End Get
            Set(ByVal value As String)
                If Me._GRP_NUM <> value Then
                    Me._GRP_NUM = value
                End If
            End Set
        End Property
        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function BatchOperation(ByVal mode As String, ByVal CommGrpId As String, ByVal GrpId As String, ByVal CommGrpName As String, ByVal ReceivableType As String, ByVal State As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_comm_grp_id As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                            " INSERT INTO " &
                                    " comm_groups  ( " &
                                    " grp_id " &
                                    " , name " &
                                    " , receivable_type " &
                                    " , state " &
                                " ) " &
                            " VALUES ( " &
                                    " :P_GRP_ID " &
                                    " , :P_NAME " &
                                    " , :P_RECEIVABLE_TYPE " &
                                    " , :P_STATE " &
                                    " )  " &
                        " RETURNING " &
                                    " comm_grp_id " &
                            " INTO  " &
                                    " :P_COMM_GRP_ID ;  " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                           " UPDATE " &
                                    " comm_groups " &
                              " SET " &
                                    " grp_id  = :P_GRP_ID " &
                                    " , name = :P_NAME    " &
                                    " , receivable_type = :P_RECEIVABLE_TYPE " &
                                    " , state = :P_STATE " &
                            " WHERE " &
                                    " comm_grp_id  = :P_COMM_GRP_ID ; " &
                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                    " DELETE FROM comm_groups WHERE comm_grp_id = :P_COMM_GRP_ID ; " &
                        " END IF ;  " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " :P_MESSAGE := 'PROBLEM IN COMMISSION GROUPS -' || SQLERRM ; " &
                                " ROLLBACK ; " &
                        " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_comm_grp_id = New OracleParameter("P_COMM_GRP_ID", OracleType.Number, 10)
            l_comm_grp_id.Direction = Data.ParameterDirection.InputOutput
            l_comm_grp_id.Value = IIf(CommGrpId = "", DBNull.Value, CommGrpId)
            cmd.Parameters.Add(l_comm_grp_id)
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 10).Value = GrpId
            cmd.Parameters.Add("P_NAME", OracleType.VarChar, 60).Value = CommGrpName.ToUpper
            cmd.Parameters.Add("P_RECEIVABLE_TYPE", OracleType.VarChar, 10).Value = ReceivableType
            cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = State
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + l_comm_grp_id.Value.ToString + "|" + mode
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Return "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommPlans(ByVal hfCommGrpID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CommPlans)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CommPlans As New CommPlans
        Dim query As String = String.Empty
        Dim CommPlansList As New System.Collections.Generic.List(Of CommPlans)
        Dim l_CommGroupID As String
        Dim sortexpression As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            CommPlans = New CommPlans
            CommPlans.ErrMsg = "Session Expired"
            CommPlansList.Add(CommPlans)
            Return CommPlansList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        If hfCommGrpID = "" Then
            l_CommGroupID = 0

        Else
            l_CommGroupID = hfCommGrpID
        End If

        sortexpression = " ORDER BY " & If(sortExp = String.Empty, "term_date DESC, eff_date DESC, plan_type DESC,comm_pln_id", sortExp)

        For Each expression As GridFilterExpression In filterExpList

            If expression.FieldName = "term_date" Or expression.FieldName = "renew_date" Or expression.FieldName = "eff_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next


        Try
            con.Open()
            query = " SELECT * " &
                        "  FROM (  " &
                                    "  SELECT    q.*  " &
                                                  "  , Count(*) OVER() CommplanRowCount   " &
                                                  "  , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " &
                                         " FROM ( " &
                                           "SELECT" &
                                                  "  cp.policy_number           policy_number " &
                                                  " , cp.effective_date         eff_date      " &
                                                  " , cp.termination_date       term_date     " &
                                                  " , cp.renewal_date           renew_date    " &
                                                  " , cp.product_type           product_type  " &
                                                  " , cp.group_type             group_type    " &
                                                  " , cp.comm_pln_typ_id " &
                                                  " , cp.comm_pln_id     " &
                                                  " , cp.comm_grp_id     " &
                                                  " , cpt.comm_pln_typ_code	    plan_type    " &
                                                  " , cp.proj_comm_percent     recd_comm_per " &
                                                  " , cp.proj_premium_amount   premium_amount" &
                                                  " , cp.proj_headcount        proj_count    " &
                                                  " , cp.proj_comm_amount      comm_amount   " &
                                           " FROM " &
                                                  " comm_plans  cp " &
                                                  " JOIN comm_plan_types cpt ON ( cp.comm_pln_typ_id = cpt.comm_pln_typ_id ) " &
                                          " WHERE " &
                                                  " cp.comm_grp_id = " & l_CommGroupID &
                                   " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                            "  ) " &
                    " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                CommPlans = New CommPlans
                CommPlans.POLICY_NUMBER = dr("policy_number").ToString()
                CommPlans.recd_comm_per = String.Format("{0:n2}", dr("recd_comm_per"))
                CommPlans.eff_date = IIf(dr("eff_date").ToString <> "", Format(dr("eff_date"), "MM-dd-yyyy").ToUpper, "")
                CommPlans.renew_date = IIf(dr("renew_date").ToString <> "", Format(dr("renew_date"), "MM-dd-yyyy").ToUpper, "")
                If dr("term_date") Is DBNull.Value Then
                    CommPlans.term_date = " "
                Else
                    CommPlans.term_date = Format(dr("term_date"), "MM-dd-yyyy").ToUpper
                End If
                CommPlans.PRODUCT_TYPE = dr("product_type").ToString()
                CommPlans.GROUP_TYPE = dr("group_type").ToString()
                CommPlans.COMM_PLN_TYP_ID = dr("comm_pln_typ_id").ToString()
                CommPlans.COMM_PLN_ID = dr("comm_pln_id").ToString()
                CommPlans.COMM_GRP_ID = dr("comm_grp_id").ToString()
                CommPlans.premium_amount = String.Format("{0:n2}", dr("premium_amount"))
                CommPlans.proj_count = dr("proj_count").ToString()
                CommPlans.comm_amount = String.Format("{0:n2}", dr("comm_amount"))
                CommPlans.plan_type = dr("plan_type").ToString()
                CommPlans.CommplanRowCount = dr("CommplanRowCount").ToString()
                CommPlans.ErrMsg = "SUCCESS"
                CommPlansList.Add(CommPlans)
            Next

        Catch ex As Exception
            CommPlans = New CommPlans
            CommPlans.ErrMsg = ex.Message.Replace("""", "'")
            CommPlansList.Add(CommPlans)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CommPlansList
    End Function
    Public Class CommPlans
        Private _ErrMsg As String
        Private _COMM_PLN_TYP_ID As String
        Private _POLICY_NUMBER As String
        Private _recd_comm_per As String
        Private _eff_date As String
        Private _term_date As String
        Private _renew_date As String
        Private _PRODUCT_TYPE As String
        Private _GROUP_TYPE As String
        Private _premium_amount As String
        Private _proj_count As String
        Private _COMM_PLN_ID As String
        Private _COMM_GRP_ID As String
        Private _comm_amount As String
        Private _plan_type As String
        Private _CommplanRowCount As String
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
        Public Property plan_type As String
            Get
                Return Me._plan_type
            End Get
            Set(ByVal value As String)
                If Me._plan_type <> value Then
                    Me._plan_type = value
                End If
            End Set
        End Property
        Public Property COMM_PLN_TYP_ID As String
            Get
                Return Me._COMM_PLN_TYP_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_TYP_ID <> value Then
                    Me._COMM_PLN_TYP_ID = value
                End If
            End Set
        End Property
        Public Property COMM_PLN_ID As String
            Get
                Return Me._COMM_PLN_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_ID <> value Then
                    Me._COMM_PLN_ID = value
                End If
            End Set
        End Property
        Public Property COMM_GRP_ID As String
            Get
                Return Me._COMM_GRP_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_GRP_ID <> value Then
                    Me._COMM_GRP_ID = value
                End If
            End Set
        End Property
        Public Property comm_amount As String
            Get
                Return Me._comm_amount
            End Get
            Set(ByVal value As String)
                If Me._comm_amount <> value Then
                    Me._comm_amount = value
                End If
            End Set
        End Property

        Public Property POLICY_NUMBER As String
            Get
                Return Me._POLICY_NUMBER
            End Get
            Set(ByVal value As String)
                If Me._POLICY_NUMBER <> value Then
                    Me._POLICY_NUMBER = value
                End If
            End Set
        End Property
        Public Property recd_comm_per As String
            Get
                Return Me._recd_comm_per
            End Get
            Set(ByVal value As String)
                If Me._recd_comm_per <> value Then
                    Me._recd_comm_per = value
                End If
            End Set
        End Property
        Public Property eff_date As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property
        Public Property term_date As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property
        Public Property renew_date As String
            Get
                Return Me._renew_date
            End Get
            Set(ByVal value As String)
                If Me._renew_date <> value Then
                    Me._renew_date = value
                End If
            End Set
        End Property
        Public Property PRODUCT_TYPE As String
            Get
                Return Me._PRODUCT_TYPE
            End Get
            Set(ByVal value As String)
                If Me._PRODUCT_TYPE <> value Then
                    Me._PRODUCT_TYPE = value
                End If
            End Set
        End Property
        Public Property GROUP_TYPE As String
            Get
                Return Me._GROUP_TYPE
            End Get
            Set(ByVal value As String)
                If Me._GROUP_TYPE <> value Then
                    Me._GROUP_TYPE = value
                End If
            End Set
        End Property
        Public Property premium_amount As String
            Get
                Return Me._premium_amount
            End Get
            Set(ByVal value As String)
                If Me._premium_amount <> value Then
                    Me._premium_amount = value
                End If
            End Set
        End Property
        Public Property proj_count As String
            Get
                Return Me._proj_count
            End Get
            Set(ByVal value As String)
                If Me._proj_count <> value Then
                    Me._proj_count = value
                End If
            End Set
        End Property
        Public Property CommplanRowCount As String
            Get
                Return Me._CommplanRowCount
            End Get
            Set(ByVal value As String)
                If Me._CommplanRowCount <> value Then
                    Me._CommplanRowCount = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommPlnTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = " AND comm_pln_typ_code LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        Else
            matchStr = ""
        End If

        query = " SELECT " &
                "   cpt.comm_pln_typ_id   " &
                " , cpt.comm_pln_typ_code " &
                " , cpt.comm_pln_typ_desc " &
                " FROM                  " &
                "   comm_plan_types cpt " &
                " WHERE                 " &
                "   display_flag = 'Y' " & matchStr &
                " ORDER BY " &
                "   display_seq "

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
                itemData.Text = dtRow("comm_pln_typ_code").ToString()
                itemData.Value = dtRow("comm_pln_typ_id").ToString()
                itemData.Attributes("comm_pln_typ_desc") = dtRow("comm_pln_typ_desc").ToString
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

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlans(ByVal Comm_pln_id As String) As Hashtable

        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drCommPlans As OracleDataReader
        Dim query As String = ""
        Dim result As New Hashtable


        If HttpContext.Current.Session("username") Is Nothing Then
            result.Add("OutPut", "Session Expired")
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " &
                                " cp.comm_pln_id " &
                                " , cp.registered_agent_pty_id      regAgentid" &
                                " , cp.referred_by_pty_id           refPtyid " &
                                " , cp.carrier_pty_id               CarPtyid " &
                                " , cp.agent_pty_id                 AgentPtyid  " &
                                " , cp.agency_pty_id                AgencyPtyid " &
                                " , reg_pty.pty_num                 RegAgNum  " &
                                " , reg_pty.name                    RegAgName " &
                                " , ref_pty.pty_num                 RefAgNum  " &
                                " , ref_pty.name                    RefAgName " &
                                " , carr_pty.pty_num                carPtyNum  " &
                                " , carr_pty.name                   carPtyName " &
                                " , agent_pty.pty_num               agentPtyNum   " &
                                " , agent_pty.name                  agentPtyName  " &
                                " , agency_pty.pty_num              agencyPtyNum  " &
                                " , agency_pty.name                 agencyPtyName " &
                    " FROM " &
                                " comm_plans cp " &
                                " JOIN parties reg_pty ON ( reg_pty.pty_id = cp.registered_agent_pty_id ) " &
                                " LEFT JOIN parties ref_pty ON ( ref_pty.pty_ID = cp.referred_by_pty_id ) " &
                                " JOIN parties carr_pty ON ( carr_pty.pty_id = cp.carrier_pty_id ) " &
                                " JOIN parties agent_pty ON ( agent_pty.pty_id = cp.agent_pty_id) " &
                                " JOIN parties agency_pty ON ( agency_pty.pty_id = cp.agency_pty_id ) " &
                    " WHERE " &
                                " cp.comm_pln_id=" & Comm_pln_id

            con.Open()
            cmd = New OracleCommand(query, con)
            drCommPlans = cmd.ExecuteReader


            If drCommPlans.HasRows Then
                drCommPlans.Read()

                result.Add("carPtyNum", drCommPlans("carPtyNum").ToString)
                result.Add("CarPtyid", drCommPlans("CarPtyid").ToString)
                result.Add("carPtyName", drCommPlans("carPtyName").ToString)

                result.Add("agencyPtyNum", drCommPlans("agencyPtyNum").ToString)
                result.Add("AgencyPtyid", drCommPlans("AgencyPtyid").ToString)
                result.Add("agencyPtyName", drCommPlans("agencyPtyName").ToString)

                result.Add("agentPtyNum", drCommPlans("agentPtyNum").ToString)
                result.Add("AgentPtyid", drCommPlans("AgentPtyid").ToString)
                result.Add("agentPtyName", drCommPlans("agentPtyName").ToString)

                result.Add("RegAgNum", drCommPlans("RegAgNum").ToString)
                result.Add("regAgentid", drCommPlans("regAgentid").ToString)
                result.Add("RegAgName", drCommPlans("RegAgName").ToString)
                result.Add("ErrMsg", "SUCCESS")

                result.Add("RefAgNum", drCommPlans("RefAgNum").ToString)
                result.Add("refPtyid", drCommPlans("refPtyid").ToString)
                result.Add("RefAgName", drCommPlans("RefAgName").ToString)
            End If

            drCommPlans.Close()
        Catch ex As Exception
            result.Add("ErrMsg", ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageRecordCommGroups(ByVal mode As String, ByVal COMM_PLN_ID As Integer, ByVal COMM_PLN_TYP_ID As Integer, ByVal COMM_GRP_ID As Integer,
                                            ByVal POLICY_NUMBER As String, ByVal eff_date As String, ByVal renew_date As String, ByVal term_date As String, ByVal PRODUCT_TYPE As String,
                                            ByVal GROUP_TYPE As String, ByVal premium_amount As Double, ByVal proj_count As Integer, ByVal recd_comm_per As Double, ByVal comm_amount As Double,
                                            ByVal carrier_pty_id As Integer, ByVal agency_pty_id As Integer, ByVal agent_pty_id As Integer, ByVal registered_agent_pty_id As Integer, ByVal referred_by_pty_id As Integer) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim complnid As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            query = " BEGIN " &
                            " IF :P_MODE =  'INSERT' THEN  " &
                                            " INSERT INTO " &
                                                          " comm_plans (" &
                                                          "   PRODUCT_TYPE " &
                                                          " , renewal_date " &
                                                          " , group_type " &
                                                          " , policy_number " &
                                                          " , proj_premium_amount " &
                                                          " , proj_headcount " &
                                                          " , proj_comm_percent " &
                                                          " , proj_comm_amount  " &
                                                          " , effective_date    " &
                                                          " , termination_date  " &
                                                          " , registered_agent_pty_id " &
                                                          " , referred_by_pty_id " &
                                                          " , comm_grp_id " &
                                                          " , comm_pln_typ_id " &
                                                          " , carrier_pty_id  " &
                                                          " , agent_pty_id  " &
                                                          " , agency_pty_id " &
                                                     "  ) " &
                                                          " VALUES ( " &
                                                                     "   :P_PRODUCT_TYPE   " &
                                                                     " , :P_RENEWAL_DATE " &
                                                                     " , :P_GROUP_TYPE " &
                                                                     " , :P_POLICY_NUMBER " &
                                                                     " , :P_PROJ_PREMIUM_AMOUNT " &
                                                                     " , :P_PROJ_HEADCOUNT " &
                                                                     " , :P_PROJ_COMM_PERCENT " &
                                                                     " , :P_PROJ_COMM_AMOUNT  " &
                                                                     " , :P_EFFECTIVE_DATE    " &
                                                                     " , :P_TERMINATION_DATE  " &
                                                                     " , :P_REGISTERED_AGENT_PTY_ID " &
                                                                     " , :P_REFERRED_BY_PTY_ID" &
                                                                     " , :P_COMM_GRP_ID " &
                                                                     " , :P_COMM_PLN_TYP_ID " &
                                                                     " , :P_CARRIER_PTY_ID  " &
                                                                     " , :P_AGENT_PTY_ID    " &
                                                                     " , :P_AGENCY_PTY_ID " &
                                                                     " )  " &
                                                                     " RETURNING " &
                                                                     "      comm_pln_id " &
                                                                     " INTO " &
                                                                     "      :P_COMM_PLN_ID  ;" &
                                                               " ELSIF :P_MODE = 'UPDATE' THEN " &
                                                               " UPDATE " &
                                                               " comm_plans " &
                                                                            " SET " &
                                                                                  " PRODUCT_TYPE        = :P_PRODUCT_TYPE " &
                                                                                  " , renewal_date	 	= :P_RENEWAL_DATE " &
                                                                                  " , group_type 		= :P_GROUP_TYPE " &
                                                                                  " , policy_number		= :P_POLICY_NUMBER " &
                                                                                  " , proj_premium_amount	= :P_PROJ_PREMIUM_AMOUNT " &
                                                                                  " , proj_headcount 		= :P_PROJ_HEADCOUNT " &
                                                                                  " , proj_comm_percent		= :P_PROJ_COMM_PERCENT " &
                                                                                  " , proj_comm_amount		= :P_PROJ_COMM_AMOUNT  " &
                                                                                  " , effective_date 		= :P_EFFECTIVE_DATE " &
                                                                                  " , termination_date 		= :P_TERMINATION_DATE " &
                                                                                  " , registered_agent_pty_id 	= :P_REGISTERED_AGENT_PTY_ID " &
                                                                                  " , referred_by_pty_id 		= :P_REFERRED_BY_PTY_ID " &
                                                                                  " , comm_pln_typ_id 		= :P_COMM_PLN_TYP_ID " &
                                                                                  " , carrier_pty_id 		= :P_CARRIER_PTY_ID  " &
                                                                                  " , agent_pty_id 		    = :P_AGENT_PTY_ID  " &
                                                                                  " , agency_pty_id 		= :P_AGENCY_PTY_ID " &
                                                                         "  WHERE " &
                                                                         " comm_pln_id = :P_COMM_PLN_ID ;" &
                                                                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                                                            " DELETE FROM comm_plans WHERE comm_pln_id = :P_COMM_PLN_ID  ; " &
                                                                            " END IF;   " &
                                                                            " :P_MESSAGE := 'SUCCESS' ;  " &
                                                                                            "  Exception " &
                                                                         " WHEN OTHERS THEN " &
                                                                         " :P_MESSAGE := 'ERROR IN MNG_COMM_PLANS - ' || SQLERRM ; " &
                                                                         " ROLLBACK ;" &
                                                                         " END; "

            cmd = New OracleCommand(query, con)

            complnid = New OracleParameter("P_COMM_PLN_ID", OracleType.Number, 10)
            complnid.Direction = ParameterDirection.InputOutput
            If mode = "UPDATE" Or mode = "DELETE" Then
                complnid.Value = IIf(COMM_PLN_ID <> 0, COMM_PLN_ID, DBNull.Value)
            Else
                complnid.Value = DBNull.Value
            End If
            cmd.Parameters.Add(complnid)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_PRODUCT_TYPE", OracleType.VarChar, 20).Value = PRODUCT_TYPE
            cmd.Parameters.Add("P_RENEWAL_DATE", OracleType.VarChar).Value = renew_date
            cmd.Parameters.Add("P_GROUP_TYPE", OracleType.VarChar, 10).Value = GROUP_TYPE
            cmd.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 20).Value = POLICY_NUMBER
            cmd.Parameters.Add("P_PROJ_PREMIUM_AMOUNT", OracleType.Number, 12, 2).Value = premium_amount
            cmd.Parameters.Add("P_PROJ_HEADCOUNT", OracleType.Number, 5).Value = proj_count
            cmd.Parameters.Add("P_PROJ_COMM_PERCENT", OracleType.Number, 6, 3).Value = recd_comm_per
            cmd.Parameters.Add("P_PROJ_COMM_AMOUNT", OracleType.Number, 12, 2).Value = comm_amount
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.VarChar).Value = eff_date
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.VarChar).Value = term_date
            cmd.Parameters.Add("P_REGISTERED_AGENT_PTY_ID", OracleType.Number, 10).Value = registered_agent_pty_id
            cmd.Parameters.Add("P_COMM_PLN_TYP_ID", OracleType.Number, 10).Value = COMM_PLN_TYP_ID
            cmd.Parameters.Add("P_CARRIER_PTY_ID", OracleType.Number, 10).Value = carrier_pty_id
            cmd.Parameters.Add("P_AGENT_PTY_ID", OracleType.Number, 10).Value = agent_pty_id
            cmd.Parameters.Add("P_AGENCY_PTY_ID", OracleType.Number, 10).Value = agency_pty_id
            cmd.Parameters.Add("P_REFERRED_BY_PTY_ID", OracleType.Number, 10).Value = IIf(referred_by_pty_id = 0, DBNull.Value, referred_by_pty_id)
            cmd.Parameters.Add("P_COMM_GRP_ID", OracleType.Number, 10).Value = COMM_GRP_ID
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS|" + complnid.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rgPlans_PreRender(sender As Object, e As EventArgs) Handles rgPlans.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = DirectCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            Dim lnkAddNew As LinkButton = DirectCast(cmdItem.FindControl("lnkAddNew"), LinkButton)
            lnkAddNew.Text = " "
            lnkAddNew.OnClientClick = "return false"
            lnkAddNew.Style.Add("Cursor", "default")
            Dim lblF4 As Label = DirectCast(cmdItem.FindControl("lblF4"), Label)
            lblF4.Text = " "
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False

            Dim rwAttachment As RadWindow = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow)
            Dim rgAttachment As RadGrid = TryCast(rwAttachment.Controls(0).FindControl("rgAttachment"), RadGrid)
            rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").HeaderStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").HeaderStyle.Width = 0
            Dim cmdItems As GridCommandItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            TryCast(cmdItems.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(cmdItems.FindControl("InitInsertButton"), LinkButton).Visible = False

        End If

    End Sub
End Class
