
'============================================================================================
''Purpose : To Print Letters for Refund Request Batch

''      Who                 When           What
''  --------            ----------        ----------------------
''  Shahithya           01-Sep-15           Initial   
''  Uma                 09-Feb-16           Changes made to print report after updating PRINTED Status 
''  Uma                 14-Mar-16           Revisit 
''  Freeda              16-sep-2016         To add StyleSheet
''  Vignesh Babu.S.S    11-14-2016          To Add Ajax Loading Panel. 
''  Nithya.R            08-Aug-2017         Client Side Conversion
'' Vijaya Vaishnavi J M 31-Mar-2020         Change the datatype of oracleparameter from 'varchar' into 'char'
''                                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                          Function Name - UpdateStatus
'' Subashree S          04-Sep-2020         Rdf to Trdx conversion and Changed Report calling path via ReportsWS webservice.
''
'' Subashree S          29-Oct-2020         To fix hidden field value for default to trdx.
'' 
'' Karthick R M         06-Nov-2020         Added callTrdxReport() function in aspx to get P_PAY_EVE_HIST_ID from rgPrtPayEveHistory grid
''
'' Karthick R M         12-Nov-2020         Reverted the code, since it is handled in RptRefReqNew.trdx
''===========================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class MailRoom_PrintrefundRequests
    Inherits System.Web.UI.Page

    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbPrintRefund.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRefundBatches(ByVal RefBatId As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim l_connStr As New ConnString
        Dim RefundBatches As OracleDataReader

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Dim query As String = " SELECT " & _
                                       " Q.* " & _
                                       " , MAX(ROWNUM)  OVER ( PARTITION BY 1 )                      rows_count " & _
                                       " FROM " & _
                                          " ( " & _
                                                    " SELECT " & _
                                                        " rrb.ref_bat_id                                ref_bat_id " & _
                                                        ", rrb.batch_date                               batch_date " & _
                                                        ", rrb.Description                              Description " & _
                                                        ", rrb.batch_status                             batch_status " & _
                                                        ", rrb.created_by                               created_by " & _
                                                    " FROM " & _
                                                        " refund_request_batches                        rrb " & _
                                                    " WHERE " & _
                                                        " rrb.ref_bat_id = " & RefBatId & "" & _
                                    " ) Q WHERE 1 = 1 "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd = con.CreateCommand
            cmd.CommandText = query
            RefundBatches = cmd.ExecuteReader

            If RefundBatches.HasRows Then
                RefundBatches.Read()
                result = String.Format("{0}|{1}|{2}|{3}|{4}|{5}", "SUCCESS", RefundBatches("ref_bat_id"), RefundBatches("batch_date"), RefundBatches("Description"),
                                                                    RefundBatches("batch_status"), RefundBatches("created_by"))
                RefundBatches.Close()
            End If
            RefundBatches.Dispose()

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'").ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPrintPayEventHistory(ByVal RefBatId As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of MailRoomPrintPayEventHistory)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PayEventHistory As New System.Collections.Generic.List(Of MailRoomPrintPayEventHistory)
        Dim l_connStr As New ConnString
        Dim l_sortExpression As String
        Dim l_PayEventHistory As New MailRoomPrintPayEventHistory


        If HttpContext.Current.Session("userName") Is Nothing Then
            l_PayEventHistory = New MailRoomPrintPayEventHistory
            l_PayEventHistory.errMsg = "Session expired"
            PayEventHistory.Add(l_PayEventHistory)
            Return PayEventHistory
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY RecipientName"
        End If

        Try

            Dim query As String = " SELECT " & _
                                       " Q.* " & _
                                       " , ROW_NUMBER() OVER ( " & l_sortExpression & " )            rnum " & _
                                       " , MAX(ROWNUM)  OVER ( PARTITION BY 1 )                      rows_count " & _
                                       " FROM " & _
                                       " ( " & _
                                                " SELECT " & _
                                                        " peh.pay_eve_hist_id " & _
                                                        ", pty_pkg.get_pty_name(p.pty_id)                                                        RecipientName " & _
                                                        ", pet.event_type                                                                        EventType " & _
                                                        ", clm_pkg.get_address(p.add_id)                                                         RecipientAddress " & _
                                                        ", ((select sum(amount) from claim_detail_payments where pym_id= peh.pym_id) * (-1))     refundamt" & _
                                                " FROM " & _
                                                        " payment_event_history    peh " & _
                                                        " JOIN payment_event_types pet ON (pet.pay_eve_typ_id=peh.pay_eve_typ_id) " & _
                                                        " JOIN payments            p   ON (p.pym_id=peh.pym_id) " & _
                                                        " WHERE " & _
                                                                " peh.ref_bat_id = " & RefBatId & "" & _
                                     " ) Q WHERE 1 = 1 "

            con.Open()
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PayEventHistory = New MailRoomPrintPayEventHistory
                l_PayEventHistory.pay_eve_hist_id = dr("pay_eve_hist_id").ToString
                l_PayEventHistory.RecipientName = dr("RecipientName").ToString
                l_PayEventHistory.EventType = dr("EventType").ToString
                l_PayEventHistory.RecipientAddress = dr("RecipientAddress").ToString
                l_PayEventHistory.refundamt = String.Format("{0:n}", dr("refundamt"))
                l_PayEventHistory.rows_count = dr("rows_count").ToString
                l_PayEventHistory.errMsg = "SUCCESS"
                PayEventHistory.Add(l_PayEventHistory)
            Next
        Catch ex As Exception
            l_PayEventHistory = New MailRoomPrintPayEventHistory
            l_PayEventHistory.errMsg = ex.Message.Replace("""", "'").ToString
            PayEventHistory.Add(l_PayEventHistory)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return PayEventHistory
    End Function

    Public Class MailRoomPrintPayEventHistory

        Private _pay_eve_hist_id As String
        Private _RecipientName As String
        Private _EventType As String
        Private _RecipientAddress As String
        Private _refundamt As String
        Private _errMsg As String
        Private _rows_count As String

        Public Property pay_eve_hist_id As String
            Get
                Return Me._pay_eve_hist_id
            End Get
            Set(ByVal value As String)
                If Me._pay_eve_hist_id <> value Then
                    Me._pay_eve_hist_id = value
                End If
            End Set
        End Property

        Public Property RecipientName As String
            Get
                Return Me._RecipientName
            End Get
            Set(ByVal value As String)
                If Me._RecipientName <> value Then
                    Me._RecipientName = value
                End If
            End Set
        End Property

        Public Property EventType As String
            Get
                Return Me._EventType
            End Get
            Set(ByVal value As String)
                If Me._EventType <> value Then
                    Me._EventType = value
                End If
            End Set
        End Property

        Public Property RecipientAddress As String
            Get
                Return Me._RecipientAddress
            End Get
            Set(ByVal value As String)
                If Me._RecipientAddress <> value Then
                    Me._RecipientAddress = value
                End If
            End Set
        End Property

        Public Property refundamt As String
            Get
                Return Me._refundamt
            End Get
            Set(ByVal value As String)
                If Me._refundamt <> value Then
                    Me._refundamt = value
                End If
            End Set
        End Property

        Public Property errMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property rows_count As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdateStatus(ByVal RefBatID As String) As String
        Dim ErrMsg As OracleParameter
        Dim RefundReqQury As String
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"

        Try
            con.Open()

            RefundReqQury = " BEGIN " & _
                                    " UPDATE " & _
                                            " refund_request_batches " & _
                                    " SET   " & _
                                            " batch_date = TRUNC(SYSDATE) " & _
                                            ", batch_status = 'PRINTED' " & _
                                    " WHERE " & _
                                            " ref_bat_id = " & RefBatID & "; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                    "      WHEN OTHERS THEN " & _
                                    "            :P_MESSAGE := 'ERROR - ' || SQLERRM ;  " & _
                                    "            ROLLBACK;  " & _
                            " END;  "

            cmd = New OracleCommand(RefundReqQury, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'").ToString
        Finally
            con.Close()
            con.Dispose()
        End Try

        Return result

    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Subashree S on 04-SEP-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintRefundRequestsReport(ByVal trdxparamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RptRefReqNew", trdxparamlist, "pdf")
        Return OutFileName
    End Function
End Class
