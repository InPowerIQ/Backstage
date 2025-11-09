'================================================================================================================================

'   Who             When            What
'' --------        -------         -------
''  Balkis         03-Feb-2016      GetIRSPayeesList
''
''  Karthik        09-Feb-2016      Added CheckPrinted1099
'' 
'' ================================================================================================================================
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.Data.OracleClient
Imports System.Data

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class ws1099
    Inherits System.Web.Services.WebService
    Dim l_oracleConnStr As New ConnString

    <WebMethod(EnableSession:=True)> _
    Public Function GetIRSPayeesList(ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of IRSPayeesList)
        Dim ConIRSPayees As New OracleConnection
        ConIRSPayees.ConnectionString = l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim CmdIRSPayees As New OracleCommand
        Dim daIRSPayees As New OracleDataAdapter
        Dim dsIRSPayees As New DataSet()
        Dim IRSPayeesList As New System.Collections.Generic.List(Of IRSPayeesList)
        Dim l_IRSPAyees As New IRSPayeesList
        Dim query As String = String.Empty
        Dim whereCondition As String = ""
        Dim totalRecCount, fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "PayeeTIN,IRSYear DESC,FirstPayeeName,SecondPayeeName", sortExpression)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)
        Try
            ConIRSPayees.Open()
            query = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                            " q.* " & _
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                            " SELECT " & _
                                                                     " irs.irs_payee_id     IRSPayeeID " & _
                                                                     " , irs.payee_tin      PayeeTIN " & _
                                                                     " , irs.irs_year       IRSYear " & _
                                                                     " , irs.first_payee_name   FirstPayeeName " & _
                                                                     " , irs.second_payee_name  SecondPayeeName " & _
                                                                     " , irs.address            Address " & _
                                                                     " , irs.ecs_address        ECSAddress " & _
                                                                     " , irs.city               City " & _
                                                                     " , irs.state              State " & _
                                                                     " , irs.zip                Zip " & _
                                                                     " , irs.phone              Phone " & _
                                                                     " , irs.account_number     AccNum " & _
                                                            " FROM " & _
                                                                     " irs_payees irs" & _
                                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                              " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            CmdIRSPayees = New OracleCommand(query, ConIRSPayees)
            daIRSPayees.SelectCommand = CmdIRSPayees
            daIRSPayees.Fill(dsIRSPayees)

            totalRecCount = dsIRSPayees.Tables(0).Rows.Count
            If totalRecCount < toRecNo Then
                toRecNo = totalRecCount - 1
            End If

            For Each drAcc As DataRow In dsIRSPayees.Tables(0).Rows
                l_IRSPAyees = New IRSPayeesList
                l_IRSPAyees.IRSPayeeID = drAcc("IRSPayeeID").ToString
                l_IRSPAyees.PayeeTIN = drAcc("PayeeTIN").ToString
                l_IRSPAyees.IRSYear = drAcc("IRSYear").ToString
                l_IRSPAyees.FirstPayeeName = drAcc("FirstPayeeName").ToString
                l_IRSPAyees.SecondPayeeName = drAcc("SecondPayeeName").ToString
                l_IRSPAyees.Address = drAcc("Address").ToString
                l_IRSPAyees.ECSAddress = drAcc("ECSAddress").ToString
                l_IRSPAyees.City = drAcc("City").ToString
                l_IRSPAyees.State = drAcc("State").ToString
                l_IRSPAyees.Zip = drAcc("Zip").ToString
                l_IRSPAyees.Phone = drAcc("Phone").ToString
                l_IRSPAyees.AccNum = drAcc("AccNum").ToString
                l_IRSPAyees.RowCount = drAcc("rows_count")
                l_IRSPAyees.ErrMsg = "SUCCESS"
                IRSPayeesList.Add(l_IRSPAyees)
            Next
        Catch ex As Exception
            l_IRSPAyees = New IRSPayeesList
            l_IRSPAyees.ErrMsg = ex.Message.ToString.Replace("""", "'")
            IRSPayeesList.Add(l_IRSPAyees)
        Finally
            dsIRSPayees.Clear()
            daIRSPayees.Dispose()
            CmdIRSPayees.Dispose()
            ConIRSPayees.Close()
        End Try

        Return IRSPayeesList
    End Function

    'Added by Karthik on 09-Feb-16
    <WebMethod(EnableSession:=True)> _
    Public Function CheckPrinted1099(ByVal irs_payee_id As String) As String
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim print_count As String
        Dim retVal As String = "SUCCESS"

        query = " /* --Before Change the Payee Details, check if any 1099s printed for this Payee. If yes, ask the user to confirm for this payee changes and to reprint 1099s */ " & _
                " SELECT " & _
                            " COUNT(*) " & _
                " FROM " & _
                            " irs_prints ip " & _
                " WHERE " & _
                            " ip.irs_payee_id = " & irs_payee_id
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            print_count = cmd.ExecuteScalar

            If print_count > 0 Then
                retVal = "SUCCESS|" + print_count
            End If
        Catch ex As Exception
            retVal = "FAILURE|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    Public Class IRSPayeesList
        Private _IRSPayeeID As String
        Private _PayeeTIN As String
        Private _IRSYear As String
        Private _FirstPayeeName As String
        Private _SecondPayeeName As String
        Private _Address As String
        Private _ECSAddress As String
        Private _City As String
        Private _State As String
        Private _Zip As String
        Private _Phone As String
        Private _AccNum As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property IRSPayeeID() As String
            Get
                Return Me._IRSPayeeID
            End Get
            Set(ByVal value As String)
                If Me._IRSPayeeID <> value Then
                    Me._IRSPayeeID = value
                End If
            End Set
        End Property

        Public Property PayeeTIN() As String
            Get
                Return Me._PayeeTIN
            End Get
            Set(ByVal value As String)
                If Me._PayeeTIN <> value Then
                    Me._PayeeTIN = value
                End If
            End Set
        End Property

        Public Property IRSYear() As String
            Get
                Return Me._IRSYear
            End Get
            Set(ByVal value As String)
                If Me._IRSYear <> value Then
                    Me._IRSYear = value
                End If
            End Set
        End Property

        Public Property FirstPayeeName() As String
            Get
                Return Me._FirstPayeeName
            End Get
            Set(ByVal value As String)
                If Me._FirstPayeeName <> value Then
                    Me._FirstPayeeName = value
                End If
            End Set
        End Property

        Public Property SecondPayeeName() As String
            Get
                Return Me._SecondPayeeName
            End Get
            Set(ByVal value As String)
                If Me._SecondPayeeName <> value Then
                    Me._SecondPayeeName = value
                End If
            End Set
        End Property

        Public Property Address() As String
            Get
                Return Me._Address
            End Get
            Set(ByVal value As String)
                If Me._Address <> value Then
                    Me._Address = value
                End If
            End Set
        End Property

        Public Property ECSAddress() As String
            Get
                Return Me._ECSAddress
            End Get
            Set(ByVal value As String)
                If Me._ECSAddress <> value Then
                    Me._ECSAddress = value
                End If
            End Set
        End Property

        Public Property City() As String
            Get
                Return Me._City
            End Get
            Set(ByVal value As String)
                If Me._City <> value Then
                    Me._City = value
                End If
            End Set
        End Property

        Public Property State() As String
            Get
                Return Me._State
            End Get
            Set(ByVal value As String)
                If Me._State <> value Then
                    Me._State = value
                End If
            End Set
        End Property

        Public Property Zip() As String
            Get
                Return Me._Zip
            End Get
            Set(ByVal value As String)
                If Me._Zip <> value Then
                    Me._Zip = value
                End If
            End Set
        End Property

        Public Property Phone() As String
            Get
                Return Me._Phone
            End Get
            Set(ByVal value As String)
                If Me._Phone <> value Then
                    Me._Phone = value
                End If
            End Set
        End Property

        Public Property AccNum() As String
            Get
                Return Me._AccNum
            End Get
            Set(ByVal value As String)
                If Me._AccNum <> value Then
                    Me._AccNum = value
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
     

End Class