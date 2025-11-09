'============================================================================
'' Purpose: To View Adhoc Invoice Companies
''===========================================================================
''Created By :
''
''      Who                            When                          What
''-----------------                 -----------                     ---------------------------------------
''Muralidharan.N,                   02-APR-2019                     Initial
''Yohapriyadharshni.S   
''Sangeetha M                       07-Apr-2020                    Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                                                  , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Drawing
Imports System.Windows.Forms.VisualStyles.VisualStyleElement.Header

Partial Class Account_Company
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdhocInvoiceCompaniesRecord(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AdhocInvCompanies)
        Dim l_OracleConnStr As New ConnString
        Dim Con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim filterExpressionVal As String
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Adhoc_Inv_Comp As New System.Collections.Generic.List(Of AdhocInvCompanies)
        Dim l_adh_inv_comp As New AdhocInvCompanies
        Dim ErrMsg As New OracleParameter
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_adh_inv_comp = New AdhocInvCompanies
            l_adh_inv_comp.ErrMsg = "Session Expired"
            Adhoc_Inv_Comp.Add(l_adh_inv_comp)
            Return Adhoc_Inv_Comp
        End If

        Con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "contact_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(contact_name)"
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = "AND" + filterExpressionVal
                End If
            End If
        Next
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "company_name", sortExpressions)

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                    " q. * " &
                                    " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " &
                                    " FROM (" &
                                          " SELECT " &
                                          " aic.adh_inv_comp_id" &
                                          ", aic.company_name" &
                                          ", REPLACE(aic.mailing_address,CHR(10),'</br>') mailing_address " &
                                          ", aic.logo" &
                                          ", REPLACE(aic.payable_to,CHR(10),'</br>') payable_to " &
                                          ", aic.contact_name" &
                                          ", aic.contact_number" &
                                          ", aic.mailing_address      mailing_address_textbox " &
                                          ", aic.payable_to           payable_to_textbox " &
                                         " FROM " &
                                            " adhoc_invoice_companies aic " &
                                            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, Con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_adh_inv_comp = New AdhocInvCompanies
                l_adh_inv_comp.adh_inv_comp_id = dr("ADH_INV_COMP_ID").ToString
                l_adh_inv_comp.company_name = dr("COMPANY_NAME").ToString
                l_adh_inv_comp.mailing_address = dr("mailing_address").ToString
                l_adh_inv_comp.mailing_address_textbox = dr("mailing_address_textbox").ToString
                If dr("LOGO").ToString <> "" Then
                    l_adh_inv_comp.logo = dr("LOGO")
                Else
                    l_adh_inv_comp.logo = {""}
                End If
                l_adh_inv_comp.payable_to = dr("PAYABLE_TO").ToString
                l_adh_inv_comp.payable_to_textbox = dr("payable_to_textbox").ToString
                l_adh_inv_comp.contact_name = dr("CONTACT_NAME").ToString
                l_adh_inv_comp.contact_number = dr("CONTACT_NUMBER").ToString
                l_adh_inv_comp.RowCount = dr("rows_count")
                l_adh_inv_comp.ErrMsg = "SUCCESS"
                Adhoc_Inv_Comp.Add(l_adh_inv_comp)
            Next

        Catch ex As Exception

            l_adh_inv_comp = New AdhocInvCompanies
            l_adh_inv_comp.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Adhoc_Inv_Comp.Add(l_adh_inv_comp)
        End Try

        Return Adhoc_Inv_Comp
    End Function

    Public Class AdhocInvCompanies
        Private _adh_inv_comp_id As String
        Private _company_name As String
        Private _mailing_address As String
        Private _mailing_address_textbox As String
        Private _logo As Array
        Private _payable_to As String
        Private _payable_to_textbox As String
        Private _contact_name As String
        Private _contact_number As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property adh_inv_comp_id() As String
            Get
                Return Me._adh_inv_comp_id
            End Get
            Set(ByVal value As String)
                If Me.adh_inv_comp_id <> value Then
                    Me._adh_inv_comp_id = value
                End If
            End Set
        End Property
        Public Property company_name() As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me.company_name <> value Then
                    Me._company_name = value
                End If
            End Set
        End Property
        Public Property mailing_address() As String
            Get
                Return Me._mailing_address
            End Get
            Set(ByVal value As String)
                If Me.mailing_address <> value Then
                    Me._mailing_address = value
                End If
            End Set
        End Property

        Public Property mailing_address_textbox() As String
            Get
                Return Me._mailing_address_textbox
            End Get
            Set(ByVal value As String)
                If Me.mailing_address_textbox <> value Then
                    Me._mailing_address_textbox = value
                End If
            End Set
        End Property

        Public Property logo() As Array
            Get
                Return Me._logo
            End Get
            Set(ByVal value As Array)
                If Me.logo IsNot value Then
                    Me._logo = value
                End If
            End Set
        End Property
        Public Property payable_to() As String
            Get
                Return Me._payable_to
            End Get
            Set(ByVal value As String)
                If Me.payable_to <> value Then
                    Me._payable_to = value
                End If
            End Set
        End Property
        Public Property payable_to_textbox() As String
            Get
                Return Me._payable_to_textbox
            End Get
            Set(ByVal value As String)
                If Me.payable_to_textbox <> value Then
                    Me._payable_to_textbox = value
                End If
            End Set
        End Property

        Public Property contact_name() As String
            Get
                Return Me._contact_name
            End Get
            Set(ByVal value As String)
                If Me.contact_name <> value Then
                    Me._contact_name = value
                End If
            End Set
        End Property
        Public Property contact_number() As String
            Get
                Return Me._contact_number
            End Get
            Set(ByVal value As String)
                If Me.contact_number <> value Then
                    Me._contact_number = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageAdhocInvoiceCompaniesDetails(ByVal mode As String, ByVal company_name As String, ByVal mailing_address As String, ByVal payable_to As String, ByVal logo As String, ByVal contact_name As String, ByVal contact_number As String, ByVal adhinvcompid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim adh_inv_comp_id, ErrMsg As New OracleParameter
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("ADHOC_INV_PKG.MNG_ADHOC_INV_COMP", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_COMPANY_NAME", OracleType.VarChar, 60).Value = company_name.ToUpper
            cmd.Parameters.Add("P_MAILING_ADDRESS", OracleType.VarChar, 255).Value = mailing_address.ToUpper
            cmd.Parameters.Add("P_PAYABLE_TO", OracleType.VarChar, 255).Value = payable_to.ToUpper
            cmd.Parameters.Add("P_COMPANY_LOGO_NAME", OracleType.VarChar).Value = logo
            cmd.Parameters.Add("P_CONTACT_NAME", OracleType.VarChar, 60).Value = contact_name
            cmd.Parameters.Add("P_CONTACT_NUMBER", OracleType.VarChar, 60).Value = contact_number

            adh_inv_comp_id = New OracleParameter("P_ADH_INV_COMP_ID", OracleType.Number, 10)
            adh_inv_comp_id.Direction = ParameterDirection.InputOutput
            adh_inv_comp_id.Value = IIf(adhinvcompid <> "", adhinvcompid, DBNull.Value)
            cmd.Parameters.Add(adh_inv_comp_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + adh_inv_comp_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    Protected Sub rbLogo_Click(sender As Object, e As EventArgs)
        Dim fName As String = ""
        Dim l_FileName As String = ""
        Try
            Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
            If rauLogo.UploadedFiles.Count > 0 Then
                fName = rauLogo.UploadedFiles.Item(0).FileName
                Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                For splchrindex = 0 To SplChr.Length - 1
                    fName = fName.Replace(SplChr(splchrindex), "_")
                Next
                Dim uploadAttachFile As UploadedFile = rauLogo.UploadedFiles.Item(0)
                l_FileName = Session("blob_dir") & fName
                uploadAttachFile.SaveAs(l_FileName, True)
                hfFileName.Value = fName
                hfBlobFile.Value = "Y"
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Private Sub btnHidden_Click(sender As Object, e As EventArgs) Handles btnHidden.Click

        Dim Con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString

        Con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Con.Open()
            Dim query As String = "SELECT logo from adhoc_invoice_companies where adh_inv_comp_id = " & hfSelectedCompID.Value
            cmd = New OracleCommand(query, Con)
            rbiImgLogo.DataValue = cmd.ExecuteScalar
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            Con.Close()
            cmd.Dispose()
        End Try
    End Sub

End Class
