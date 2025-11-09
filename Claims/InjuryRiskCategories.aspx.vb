'================================================================================================================================
' Purpose : To add Risk Categories.

''  Who             When               What
''  --------        -----------       -------
''  Divyalakshmi    22-Jan-2019        Initial
''
''  Divyalakshmi    11-Feb-2019        Added a new Insurance image button.
''  
''  Divyalakshmi    07-Mar-2019        To Change Report Calling Method
''
''  Divyalakshmi S  28-Jan-2020        To add the Closed Date Column in rwInjury and changed the ucInsuranceInfoClient for imgStuInsurance.
''
''  Dhivyalakshmi S 31-Jan-2020        To Mandate GroupID restriction while clicking Insurance Button.
''
'' Naveen Kumar S   03-Feb-2020         Added a new column High Risk?.
''
'' Sahimeenal K    30-Mar-2020          To change the datatype of oracleParameter VarChar to Char
''
'' Prema Latha S    28-Dec-2023         Changed RunTelerikReport function for report downloading
''========================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.IO
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Claims_InjuryRiskCategories
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If


        TryCast(ucGroupForGridgrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)
        Dim imgFind As ImageButton = TryCast(ucSearchGroup.FindControl("imgFind"), ImageButton)



        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_DropDownClosed"
        rcbGrp.OnClientDropDownOpening = "rcbGrp_DropDownOpening"
        rcbGrp.TabIndex = "1"
        rcbGrp.Width = 170
        rcbGrp.Focus()


    End Sub

    '' To Get Sports
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSports(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT 	                                                        " & _
                    " gs.grp_sport_id                                               " & _
                    " , gs.sport_id                                                 " & _
                    " , gs.grp_id                                                   " & _
                    " , ss.description                                              " & _
                " FROM 			                                                    " & _
                    " group_sports gs                                               " & _
                    " JOIN student_sports ss ON ( ss.sport_id = gs.sport_id )       " & _
                " WHERE 	                                                        " & _
                    " gs.grp_id = " & context("grp_id") & _
                " ORDER BY " & _
                    " ss.description "



        Dim cmd As New OracleCommand(query, con)
        Dim daSport As New OracleDataAdapter(cmd)
        Dim dtSport As New DataTable()
        Try
            con.Open()
            daSport.Fill(dtSport)
            For Each dtRow As DataRow In dtSport.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString()
                itemData.Value = dtRow("sport_id").ToString()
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
            dtSport.Dispose()
            daSport.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    '' To Get AthleteName
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAthleteName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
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
        EnterKeyCond = String.Format("AND ( vpss.name  LIKE '{0}') ", matchStr)
        If context("matchStr").ToString <> "" Then


            query = " SELECT " & _
                        " vpss.name " & _
                        " , vpss.stu_id " & _
                    " FROM " & _
                        " vw_portal_select_stu   vpss " & _
                    " WHERE " & _
                        " vpss.grp_id = " & context("grp_id") & _
                        " AND  " & _
                            " ( " & _
                                 " (" & context("sport_id") & " = 0  AND vpss.sport_id IS NOT NULL) " & _
                            " OR " & _
                                " ( " & _
                                      context("sport_id") & " > 0 " & _
                                " AND " & _
                                    " EXISTS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                " 1 " & _
                                            " FROM " & _
                                                " vw_student_all_sports vsas " & _
                                                " JOIN group_sports gs ON (gs.sport_id = vsas.sport_id AND gs.grp_id = " & context("grp_id") & ") " & _
                                            " WHERE " & _
                                                " vsas.stu_id = vpss.stu_id " & _
                                                " AND vsas.sport_id = " & context("sport_id") & _
                                        " ) " & _
                                " ) " & _
                            " ) " & _
                        EnterKeyCond &
                    " ORDER BY " & _
                        " vpss.name "

            Dim cmd As New OracleCommand(query, con)
            Dim daAthleteName As New OracleDataAdapter(cmd)
            Dim dtAthleteName As New DataTable()
            Try
                con.Open()
                daAthleteName.Fill(dtAthleteName)
                For Each dtRow As DataRow In dtAthleteName.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("stu_id").ToString()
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
                dtAthleteName.Dispose()
                daAthleteName.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Get Injury Details
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInjuryDetails(ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal hfGroupId As String, ByVal SportId As String, ByVal StuID As String, ByVal InjIncID As String) As System.Collections.Generic.IList(Of Claims_InjuryRiskCategories)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim SportIdQry, StuIDQry, InjIncIDQry, GrpIdQuery As String
        Dim Injury As New Claims_InjuryRiskCategories
        Dim InjuryList As New System.Collections.Generic.List(Of Claims_InjuryRiskCategories)
        Dim daInjuryDetails As New OracleDataAdapter
        Dim dsInjuryDetails As New DataSet
        Dim l_filterExpression As String = ""
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_sortExpression, filterExpressionVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            Injury = New Claims_InjuryRiskCategories
            Injury.ErrMsg = "Session Expired"
            InjuryList.Add(Injury)
            Return InjuryList
        End If


        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", inj_inc_id DESC "
        Else
            l_sortExpression = " ORDER BY injury_date DESC,inj_inc_id DESC" & ""
        End If


        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "injury_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            filterExpressionVal = wsAccount.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        If hfGroupId = "" Then
            GrpIdQuery = ""
        Else
            GrpIdQuery = " vaii.grp_id =  " & hfGroupId & ""
        End If

        If SportId = "0" Or SportId = "" Then
            SportIdQry = ""
        Else
            SportIdQry = " AND vaii.sport_id = " & SportId & ""
        End If

        If StuID = "" Then
            StuIDQry = ""
        Else
            StuIDQry = " AND vaii.stu_id = " & StuID & ""
        End If

        If InjIncID = "" Then
            InjIncIDQry = ""
        Else
            If hfGroupId = "" Then
                InjIncIDQry = " vaii.inj_inc_id = " & InjIncID & ""
            Else
                InjIncIDQry = " AND vaii.inj_inc_id = " & InjIncID & ""
            End If
        End If

        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                         " SELECT       " &
                                                " q.*   " &
                                                " , COUNT(*) OVER() RowCount             " &
                                                " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                      " FROM ( " &
                                            "SELECT    		                               " &
                                                   " vaii.inj_inc_id                                " &
                                                   " , vaii.injury_date " &
                                                   " , vaii.body_area_id                             " &
                                                   " , vaii.body_area                                " &
                                                   " , vaii.body_part_id                             " &
                                                   " , vaii.body_part                                " &
                                                   " , vaii.status                                    " &
                                                   " , vaii.injury_side                            " &
                                                   " , vaii.inj_ris_cat_id " &
                                                   " , vaii.risk_code " &
                                                   " , vaii.risk_description " &
                                                   " , vaii.high_risk_flag" &
                                           "  FROM                                             " &
                                                    " vw_athletic_injury_incidents   vaii               " &
                                           " WHERE                                                           " &
                                                  GrpIdQuery &
                                                    SportIdQry &
                                                    StuIDQry &
                                                    InjIncIDQry &
                                          " ORDER BY                                                       " &
                                                " vaii.injury_date DESC,vaii.inj_inc_id DESC" &
                                 " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                     " ) "




            cmd = New OracleCommand(query, con)
            daInjuryDetails.SelectCommand = cmd
            daInjuryDetails.Fill(dsInjuryDetails)

            For Each drInjuryDetails As DataRow In dsInjuryDetails.Tables(0).Rows
                Injury = New Claims_InjuryRiskCategories
                Injury.inj_inc_id = drInjuryDetails("inj_inc_id").ToString
                Injury.injury_date = Format(drInjuryDetails("injury_date"), "MM-dd-yyyy")
                Injury.body_area_id = drInjuryDetails("body_area_id").ToString
                Injury.body_area = drInjuryDetails("body_area").ToString
                Injury.body_part_id = drInjuryDetails("body_part_id").ToString
                Injury.body_part = drInjuryDetails("body_part").ToString
                Injury.Injury_side = drInjuryDetails("injury_side").ToString
                Injury.high_risk_flag = drInjuryDetails("high_risk_flag").ToString
                If drInjuryDetails("inj_ris_cat_id").ToString = "" Then
                    Injury.inj_ris_cat_id = " "
                Else
                    Injury.inj_ris_cat_id = drInjuryDetails("inj_ris_cat_id").ToString
                End If
                If drInjuryDetails("risk_code").ToString = "" Then
                    Injury.risk_code = " "
                Else
                    Injury.risk_code = drInjuryDetails("risk_code").ToString
                End If
                If drInjuryDetails("risk_description").ToString = "" Then
                    Injury.risk_description = " "
                Else
                    Injury.risk_description = drInjuryDetails("risk_description").ToString
                End If
                Injury.status = drInjuryDetails("status").ToString
                Injury.RowCount = drInjuryDetails("RowCount").ToString
                Injury.ErrMsg = "SUCCESS"
                InjuryList.Add(Injury)
            Next


        Catch ex As Exception
            Injury = New Claims_InjuryRiskCategories
            Injury.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InjuryList.Add(Injury)
        Finally
            dsInjuryDetails.Clear()
            daInjuryDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return InjuryList
    End Function

    Public Class Claims_InjuryRiskCategories
        Private _inj_inc_id As String
        Private _injury_date As String
        Private _body_area_id As String
        Private _body_part_id As String
        Private _body_area As String
        Private _body_part As String
        Private _status As String
        Private _errMsg As String
        Private _RowCount As Integer
        Private _Injury_side As String
        Private _inj_ris_cat_id As String
        Private _risk_description As String
        Private _risk_code As String
        Private _high_risk_flag As String



        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property inj_inc_id() As String
            Get
                Return _inj_inc_id
            End Get
            Set(ByVal value As String)
                If Me._inj_inc_id <> value Then
                    Me._inj_inc_id = value
                End If
            End Set
        End Property
        Public Property injury_date() As String
            Get
                Return _injury_date
            End Get
            Set(ByVal value As String)
                If Me._injury_date <> value Then
                    Me._injury_date = value
                End If
            End Set
        End Property
        Public Property body_area_id() As String
            Get
                Return _body_area_id
            End Get
            Set(ByVal value As String)
                If Me._body_area_id <> value Then
                    Me._body_area_id = value
                End If
            End Set
        End Property
        Public Property body_part_id() As String
            Get
                Return _body_part_id
            End Get
            Set(ByVal value As String)
                If Me._body_part_id <> value Then
                    Me._body_part_id = value
                End If
            End Set
        End Property
        Public Property body_area() As String
            Get
                Return _body_area
            End Get
            Set(ByVal value As String)
                If Me._body_area <> value Then
                    Me._body_area = value
                End If
            End Set
        End Property
        Public Property Injury_side() As String
            Get
                Return _Injury_side
            End Get
            Set(ByVal value As String)
                If Me._Injury_side <> value Then
                    Me._Injury_side = value
                End If
            End Set
        End Property
        Public Property inj_ris_cat_id() As String
            Get
                Return _inj_ris_cat_id
            End Get
            Set(ByVal value As String)
                If Me._inj_ris_cat_id <> value Then
                    Me._inj_ris_cat_id = value
                End If
            End Set
        End Property
        Public Property risk_description() As String
            Get
                Return _risk_description
            End Get
            Set(ByVal value As String)
                If Me._risk_description <> value Then
                    Me._risk_description = value
                End If
            End Set
        End Property
        Public Property risk_code() As String
            Get
                Return _risk_code
            End Get
            Set(ByVal value As String)
                If Me._risk_code <> value Then
                    Me._risk_code = value
                End If
            End Set
        End Property
        Public Property body_part() As String
            Get
                Return _body_part
            End Get
            Set(ByVal value As String)
                If Me._body_part <> value Then
                    Me._body_part = value
                End If
            End Set
        End Property
        Public Property status() As String
            Get
                Return _status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property high_risk_flag() As String
            Get
                Return _high_risk_flag
            End Get
            Set(ByVal value As String)
                If Me._high_risk_flag <> value Then
                    Me._high_risk_flag = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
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
    '' To Get Risk Categories
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRiskDescription(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                     "  irc.inj_ris_cat_id " &
                     "  , irc.risk_code    " &
                     "  , irc.description   " &
                 " FROM " &
                     "  injury_risk_categories irc " &
                 "WHERE " &
                   "  irc.display_flag = 'Y'  " &
                 "ORDER BY " &
                   "    irc.display_seq "

        Dim cmd As New OracleCommand(query, con)
        Dim daRiskDescription As New OracleDataAdapter(cmd)
        Dim dtRiskDescription As New DataTable()
        Try
            con.Open()
            daRiskDescription.Fill(dtRiskDescription)
            For Each dtRow As DataRow In dtRiskDescription.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("risk_code").ToString()
                itemData.Value = dtRow("inj_ris_cat_id").ToString()
                itemData.Attributes.Add("description", dtRow("description").ToString())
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
            dtRiskDescription.Dispose()
            daRiskDescription.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    '' Update - Risk Categories
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function RiskCategoriesUpdate(ByVal RiskCategoriesXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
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
            Dim tempbuf As Byte() = encoding.GetBytes(RiskCategoriesXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()


            Dim UpdateQuery As String = " DECLARE" &
                                            " l_clob                CLOB ; " &
                                        " BEGIN " &
                                            " DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " &
                                            " l_clob := :P_INJ_INC_XML ; " &
                                            " FOR rec in " &
                                            " ( " &
                                                " SELECT " &
                                                    " TRIM(EXTRACTVALUE(VALUE(X),'/risk/inj_inc_id'))                     	inj_inc_id " &
                                                    " , TRIM(EXTRACTVALUE(VALUE(X),'/risk/inj_ris_cat_id'))               	inj_ris_cat_id " &
                                                    "   , TRIM(EXTRACTVALUE(VALUE(X),'/risk/high_risk_flag'))               high_risk_flag   " &
                                                " FROM " &
                                                    " TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/injury/risk')))                  X " &
                                            " ) " &
                                            " LOOP " &
                                                " UPDATE " &
                                                    " injury_incidents " &
                                                " SET " &
                                                    " inj_ris_cat_id = rec.inj_ris_cat_id " &
                                                    " ,high_risk_flag = rec.high_risk_flag " &
                                                " WHERE " &
                                                    " inj_inc_id = rec.inj_inc_id ; " &
                                            " END LOOP ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'ERROR IN UPD_INJ_INC_DTLS -  ' || SQLERRM; " &
                                                " ROLLBACK ; " &
                                        " END; "


            cmd = New OracleCommand(UpdateQuery, con)
            cmd.Parameters.Add("P_INJ_INC_XML", OracleType.Clob).Value = templob

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim reportName As String = hfReportName.Value
        hfReportName.Value = ""
        TelerikReport.ShowBlobDirFile(reportName)
    End Sub
    '' Added by Dhivyalakshmi S On 29-Jan-2019
    <WebMethod(EnableSession:=True)>
    Public Shared Function StudentInsurance(ByVal injuryid As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ErrMSg As String
        Dim Injury As String
        Dim GroupId As String
        Dim retrnmsg As String = ""
        Dim dr As OracleDataReader
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            query = " SELECT " &
                                " ii.stu_id " &
                                ", s.grp_id" &
                            " FROM " &
                            "  injury_incidents ii" &
                            " JOIN students s ON (s.stu_id = ii.stu_id)" &
                            " WHERE " &
                                " inj_inc_id = :P_INJURY_ID "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_INJURY_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(injuryid), DBNull.Value, injuryid)
            dr = cmd.ExecuteReader
            If dr.HasRows Then
                dr.Read()

                Injury = dr("stu_id").ToString
                GroupId = dr("grp_id").ToString
                retrnmsg = "SUCCESS" + "|" + Injury + "|" + GroupId
                dr.Close()
            End If

        Catch ex As Exception
            ErrMSg = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retrnmsg
    End Function


    '' Added by Dhivya on 17-Dec-2018
    Protected Sub rdfUpdatePayer_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs)

        If TypeOf e.Item Is RadDataFormEditableItem Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)

            TryCast(edititem.FindControl("rtbUpdate"), ImageButton).Visible = False
            TryCast(edititem.FindControl("rtbDelete"), ImageButton).Visible = False

        End If
    End Sub
    'Added - Calling TelerikReport (ViewCustForm) From ReportsWS 07-Mar-2019 Divyalakshmi S 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTelerikReport(ByVal ParamList As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim ReportFileName, ErrMsg As OracleParameter
        Dim l_str As String()
        l_str = ParamList.Split("+")
        Dim IriId = l_str(1).Split("=")(1)
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        cmd = New OracleCommand("ads_pkg.export_inj_ref_rpt", con)
        cmd.CommandType = Data.CommandType.StoredProcedure
        cmd.Parameters.Add("P_IRI_ID", OracleType.VarChar, 10).Value = IriId
        ReportFileName = New OracleParameter("P_OUT_FILE_NAME", OracleType.Char, 400)
        ReportFileName.Direction = Data.ParameterDirection.Output
        cmd.Parameters.Add(ReportFileName)
        ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
        ErrMsg.Direction = Data.ParameterDirection.Output
        cmd.Parameters.Add(ErrMsg)
        cmd.ExecuteNonQuery()
        Dim OutFileName As String = ""
        If ReportFileName.Value.ToString = "" Then
            Dim ReportsWSObj As New ReportsWS.wsTelerikReport
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ADSInjuryReferral", ParamList, "pdf")
        ElseIf ErrMsg.Value.ToString.Trim = "SUCCESS" Then
            OutFileName = ErrMsg.Value.ToString.Trim + "|" + ReportFileName.Value.ToString
        End If
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class