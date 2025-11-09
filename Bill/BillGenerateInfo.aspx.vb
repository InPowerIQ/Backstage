'================================================================================================================================
' Purpose : To Bill Generate Info.

'   Who             When           What
'' --------        -------        -------
''  Bala          18-Aug-15        Initial
''
''  Santhi        02-Nov-15        Changed the Filter functionalities
''
''  Revathy.P     23-Nov-15         Made the Sorting Changes.
''
''  Manimaran     11-Dec-15        To fix Order By and While adding current page in paging
''
''  Surendar.R    14-Sep-2016      Revisit
''
''  Jusmitha.K    04-Apr-2017      Clientside Conversion.
''
''  Sangeetha M   01-Apr-2020      To change oracle parameter datatype from Varchar to Char for Cloud Migration
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class Bill_BillGenerateInfo
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BillGenInfo(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillGenerateInfo)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGenerateBill As New OracleDataAdapter
        Dim dsGenerateBill As New DataSet()
        Dim l_sortExpression As String
        Dim GenerateBillList As New System.Collections.Generic.List(Of BillGenerateInfo)
        Dim query, filterExpressionVal As String
        Dim l_GenerateBill As New BillGenerateInfo
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GenerateBill = New BillGenerateInfo
            l_GenerateBill.ErrMsg = "Session Expired"
            GenerateBillList.Add(l_GenerateBill)
            Return GenerateBillList
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ",bil_gen_info_id"
        Else
            l_sortExpression = " ORDER BY grp_num,LocationDescription,bil_gen_info_id" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBill.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next
        Try
            query = " SELECT * FROM ( " & _
                                        " SELECT " & _
                                            " q.* " & _
                                            " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                       " FROM ( " & _
                                                " SELECT " & _
                                                    " bgi.bil_gen_info_id " & _
                                                    " , g.grp_num		        Grp_num" & _
                                                    " , rp.description		    LocationDescription" & _
                                                    " , bgi.bil_gen_day		    GenDay" & _
                                                    " , bgi.bil_gen_flag		Gen" & _
                                                    " , bgi.bil_batch_flag	    Batch" & _
                                                    " , g.name			        GroupName" & _
                                                    " , rp.rep_loc_code		    Location" & _
                                                    " , bgi.rep_loc_id          rep_loc_id" & _
                                                " FROM " & _
                                                    " bill_gen_info                 bgi " & _
                                                    " JOIN reporting_locations 	    rp ON ( bgi.rep_loc_id = rp.rep_loc_id) " & _
                                                    " JOIN groups 		            g  ON ( rp.grp_id = g.grp_id) " & _
                                                " ORDER BY " & _
                                                        " Grp_num,LocationDescription,bil_gen_info_id " & _
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daGenerateBill.SelectCommand = cmd
            daGenerateBill.Fill(dsGenerateBill)

            For Each drGenerateBill As DataRow In dsGenerateBill.Tables(0).Rows
                l_GenerateBill = New BillGenerateInfo
                l_GenerateBill.bil_gen_info_id = drGenerateBill("bil_gen_info_id").ToString
                l_GenerateBill.Grp_num = drGenerateBill("Grp_num").ToString
                l_GenerateBill.LocationDescription = drGenerateBill("LocationDescription").ToString
                l_GenerateBill.GenDay = drGenerateBill("GenDay").ToString
                l_GenerateBill.Gen = drGenerateBill("Gen").ToString
                l_GenerateBill.Batch = drGenerateBill("Batch").ToString
                l_GenerateBill.GroupName = drGenerateBill("GroupName").ToString
                l_GenerateBill.Location = drGenerateBill("Location").ToString
                l_GenerateBill.rep_loc_id = drGenerateBill("rep_loc_id").ToString
                l_GenerateBill.RowCount = drGenerateBill("rows_count").ToString
                l_GenerateBill.ErrMsg = "SUCCESS"
                GenerateBillList.Add(l_GenerateBill)
            Next
        Catch ex As Exception
            l_GenerateBill = New BillGenerateInfo
            l_GenerateBill.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GenerateBillList.Add(l_GenerateBill)
        Finally
            dsGenerateBill.Clear()
            daGenerateBill.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GenerateBillList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageBillGenInfoXML(ByVal BillGenInfoXML As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection(l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " DECLARE " & _
                                                " count     number ; " & _
                                                " l_clob      CLOB ; " & _
                                         " BEGIN " & _
                                         " l_clob := :P_BILL_GEN_INFO_XML ; " & _
                                            " FOR gen_rec IN " & _
                                                " ( " & _
                                                        " SELECT " & _
                                                                " TRIM(EXTRACTVALUE(VALUE(X),'bil_gen/gen_mode'))		            gen_mode " & _
                                                                " , TRIM(EXTRACTVALUE(VALUE(X),'bil_gen/bil_gen_info_id'))	        bil_gen_info_id " & _
                                                                " , TRIM(EXTRACTVALUE(VALUE(X),'bil_gen/bil_gen_day'))	            bil_gen_day " & _
                                                                " , TRIM(EXTRACTVALUE(VALUE(X),'bil_gen/bil_gen_flag'))		        bil_gen_flag " & _
                                                                " , TRIM(EXTRACTVALUE(VALUE(X),'bil_gen/bil_batch_flag'))	        bil_batch_flag " & _
                                                                " , TRIM(EXTRACTVALUE(VALUE(X),'bil_gen/rep_loc_id'))		        rep_loc_id " & _
                                                        " FROM " & _
                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/bil_gen_info/bil_gen'))) X " & _
                                                    " ) " & _
                                                " LOOP " & _
                                                    " IF gen_rec.gen_mode = 'INSERT' THEN " & _
                                                            " INSERT INTO  " & _
                                                                " bill_gen_info " & _
                                                                    " ( " & _
                                                                        "  bil_gen_day " & _
                                                                        " , bil_gen_flag " & _
                                                                        " , bil_batch_flag " & _
                                                                        " , rep_loc_id " & _
                                                                    " ) " & _
                                                             " VALUES ( " & _
                                                                        " gen_rec.bil_gen_day " & _
                                                                        " , gen_rec.bil_gen_flag " & _
                                                                        " , gen_rec.bil_batch_flag " & _
                                                                        " , gen_rec.rep_loc_id " & _
                                                                    " ) ; " & _
                            " ELSIF gen_rec.gen_mode = 'UPDATE' THEN " & _
                                            " UPDATE " & _
                                                    " bill_gen_info " & _
                                            " SET " & _
                                                    " bil_gen_day = gen_rec.bil_gen_day " & _
                                                    " , bil_gen_flag = gen_rec.bil_gen_flag " & _
                                                     " , bil_batch_flag = gen_rec.bil_batch_flag " & _
                                                      " , rep_loc_id = gen_rec.rep_loc_id " & _
                                            " WHERE " & _
                                                   " bil_gen_info_id = gen_rec.bil_gen_info_id ; " & _
                            " ELSIF gen_rec.gen_mode = 'DELETE' THEN " & _
                                " DELETE FROM bill_gen_info WHERE bil_gen_info_id = gen_rec.bil_gen_info_id ; " & _
                            " END IF ; " & _
                        " END LOOP; " & _
                     " :P_MESSAGE := 'SUCCESS' ; " & _
                " EXCEPTION " & _
                    " WHEN OTHERS THEN " & _
                    " :P_MESSAGE := 'ERROR IN NETWORK RATE - '|| SQLERRM ; " & _
                " ROLLBACK; " & _
                " END ; "
            con.Open()

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BILL_GEN_INFO_XML", OracleType.Clob).Value = BillGenInfoXML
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
            con.Close()
            cmd.Dispose()
        End Try
        Return result

    End Function

    Public Class BillGenerateInfo

        Private _bil_gen_info_id As String
        Private _Grp_num As String
        Private _LocationDescription As String
        Private _GenDay As String
        Private _Gen As String
        Private _Batch As String
        Private _GroupName As String
        Private _Location As String
        Private _rep_loc_id As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property bil_gen_info_id() As String
            Get
                Return Me._bil_gen_info_id
            End Get
            Set(ByVal value As String)
                If Me._bil_gen_info_id <> value Then
                    Me._bil_gen_info_id = value
                End If
            End Set
        End Property

        Public Property Grp_num() As String
            Get
                Return Me._Grp_num
            End Get
            Set(ByVal value As String)
                If Me._Grp_num <> value Then
                    Me._Grp_num = value
                End If
            End Set
        End Property

        Public Property LocationDescription() As String
            Get
                Return Me._LocationDescription
            End Get
            Set(ByVal value As String)
                If Me._LocationDescription <> value Then
                    Me._LocationDescription = value
                End If
            End Set
        End Property

        Public Property GenDay() As String
            Get
                Return Me._GenDay
            End Get
            Set(ByVal value As String)
                If Me._GenDay <> value Then
                    Me._GenDay = value
                End If
            End Set
        End Property

        Public Property Gen() As String
            Get
                Return Me._Gen
            End Get
            Set(ByVal value As String)
                If Me._Gen <> value Then
                    Me._Gen = value
                End If
            End Set
        End Property

        Public Property Batch() As String
            Get
                Return Me._Batch
            End Get
            Set(ByVal value As String)
                If Me._Batch <> value Then
                    Me._Batch = value
                End If
            End Set
        End Property

        Public Property GroupName() As String
            Get
                Return Me._GroupName
            End Get
            Set(ByVal value As String)
                If Me._GroupName <> value Then
                    Me._GroupName = value
                End If
            End Set
        End Property

        Public Property Location() As String
            Get
                Return Me._Location
            End Get
            Set(ByVal value As String)
                If Me._Location <> value Then
                    Me._Location = value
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

