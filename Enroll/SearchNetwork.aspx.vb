'========================================================================================
'' Purpose : Search Network
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi                06-Jul-2016           Initial
'' 
'' Nandhinidevi          11-Nov-2016           Date Format dd-MMM-yyyy Change in to MM-dd-yyyy in rgNotes grid Effective date and Termination date.
''=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic

Partial Class Enroll_SearchNetwork
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucPartySearch.FindControl("hfShowAllParty"), HiddenField).Value = "N"
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPartyDetails(ByVal PtyID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " SELECT " & _
                                 " p.pty_id " & _
                                 " , p.fid_ssn " & _
                                 " , p.first_name " & _
                                 " , p.name " & _
                                 " , p.birth_date " & _
                    " FROM " & _
                                " parties p " & _
                    " WHERE " & _
                                " p.pty_id = " & PtyID

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("pty_id").ToString + "|" + dr("fid_ssn").ToString + "|" + dr("first_name").ToString + "|" + dr("name").ToString + "|" + Format(dr("birth_date"), "MM-dd-yyyy")
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddressesList(ByVal Pty_ID As String, ByVal sortExp As String, ByVal filterExp As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Addresses)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim Addresses As New Addresses
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim AddressesList As New System.Collections.Generic.List(Of Addresses)

        If HttpContext.Current.Session("username") Is Nothing Then
            Addresses = New Addresses
            Addresses.ErrMsg = "Session Expired"
            AddressesList.Add(Addresses)
            Return AddressesList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " Active_Flag desc, Effective_Date desc, Termination_Date desc ", sortExp)

        For Each expression As GridFilterExpression In filterExp
            If expression.FieldName = "Effective_Date" Or expression.FieldName = "Termination_Date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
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

        Try
            con.Open()

            query = " SELECT " & _
                            " a.add_id                      AddID " & _
                            " , a.add_type_id               AddTypID " & _
                            " , a.pty_id                    PtyID " & _
                            " , at.add_type_code            AddTypCode " & _
                            " , a.address_1                 Address_1 " & _
                            " , a.address_2                 Address_2 " & _
                            " , a.city                      City " & _
                            " , a.state                     State " & _
                            " , a.zip                       Zip " & _
                            " , TRUNC(a.effective_date)     EffDate " & _
                            " , a.active_flag               Active_Flag " & _
                            " , TRUNC(a.termination_date)   TermDate " & _
                    " FROM " & _
                            " addresses     a " & _
                            " JOIN address_types    at  ON (at.add_type_id = a.add_type_id) " & _
                    " WHERE " & _
                            " a.pty_id = " & Pty_ID & _
                            l_filterExpression.ToUpper & _
                            sortExp

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Addresses = New Addresses
                Addresses.AddID = dr("AddID").ToString
                Addresses.AddTypID = dr("AddTypID").ToString
                Addresses.PtyID = dr("PtyID").ToString
                Addresses.Add_Type_Code = dr("AddTypCode").ToString
                Addresses.Address_1 = dr("Address_1").ToString
                Addresses.Address_2 = dr("Address_2").ToString
                Addresses.City = dr("City").ToString
                Addresses.State = dr("State").ToString
                Addresses.Zip = dr("Zip").ToString
                If dr("EffDate") Is DBNull.Value Then
                    Addresses.Effective_Date = ""
                Else
                    Addresses.Effective_Date = Format(dr("EffDate"), "MM-dd-yyyy")
                End If
                Addresses.Active_Flag = dr("Active_Flag").ToString
                If dr("TermDate") Is DBNull.Value Then
                    Addresses.Termination_Date = ""
                Else
                    Addresses.Termination_Date = Format(dr("TermDate"), "MM-dd-yyyy")
                End If
                Addresses.ErrMsg = "SUCCESS"
                AddressesList.Add(Addresses)
            Next
        Catch ex As Exception
            Addresses = New Addresses
            Addresses.ErrMsg = ex.Message.Replace("""", "'")
            AddressesList.Add(Addresses)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AddressesList
    End Function

    Public Class Addresses
        Private _AddID As String
        Private _AddTypID As String
        Private _PtyID As String
        Private _Add_Type_Code As String
        Private _Address_1 As String
        Private _Address_2 As String
        Private _City As String
        Private _State As String
        Private _Zip As String
        Private _Effective_Date As String
        Private _Active_Flag As String
        Private _Termination_Date As String
        Private _ErrMsg As String

        Public Property AddID As String
            Get
                Return _AddID
            End Get
            Set(ByVal value As String)
                If Me._AddID <> value Then
                    Me._AddID = value
                End If
            End Set
        End Property

        Public Property AddTypID As String
            Get
                Return _AddTypID
            End Get
            Set(ByVal value As String)
                If Me._AddTypID <> value Then
                    Me._AddTypID = value
                End If
            End Set
        End Property

        Public Property PtyID As String
            Get
                Return _PtyID
            End Get
            Set(ByVal value As String)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property

        Public Property Add_Type_Code As String
            Get
                Return _Add_Type_Code
            End Get
            Set(ByVal value As String)
                If Me._Add_Type_Code <> value Then
                    Me._Add_Type_Code = value
                End If
            End Set
        End Property
        Public Property Address_1 As String
            Get
                Return _Address_1
            End Get
            Set(ByVal value As String)
                If Me._Address_1 <> value Then
                    Me._Address_1 = value
                End If
            End Set
        End Property

        Public Property Address_2 As String
            Get
                Return _Address_2
            End Get
            Set(ByVal value As String)
                If Me._Address_2 <> value Then
                    Me._Address_2 = value
                End If
            End Set
        End Property

        Public Property City As String
            Get
                Return _City
            End Get
            Set(ByVal value As String)
                If Me._City <> value Then
                    Me._City = value
                End If
            End Set
        End Property

        Public Property State As String
            Get
                Return _State
            End Get
            Set(ByVal value As String)
                If Me._State <> value Then
                    Me._State = value
                End If
            End Set
        End Property

        Public Property Zip As String
            Get
                Return _Zip
            End Get
            Set(ByVal value As String)
                If Me._Zip <> value Then
                    Me._Zip = value
                End If
            End Set
        End Property

        Public Property Effective_Date As String
            Get
                Return _Effective_Date
            End Get
            Set(ByVal value As String)
                If Me._Effective_Date <> value Then
                    Me._Effective_Date = value
                End If
            End Set
        End Property

        Public Property Active_Flag As String
            Get
                Return _Active_Flag
            End Get
            Set(ByVal value As String)
                If Me._Active_Flag <> value Then
                    Me._Active_Flag = value
                End If
            End Set
        End Property

        Public Property Termination_Date As String
            Get
                Return _Termination_Date
            End Get
            Set(ByVal value As String)
                If Me._Termination_Date <> value Then
                    Me._Termination_Date = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetInsuredList(ByVal PtyID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExp As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of InsuredList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daInsured As New OracleDataAdapter
        Dim dsInsured As New DataSet()
        Dim InsuredList As New System.Collections.Generic.List(Of InsuredList)
        Dim l_Insured As New InsuredList
        Dim query, filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName").ToString = "" Then
            l_Insured = New InsuredList
            l_Insured.ErrMsg = "Session Expired"
            InsuredList.Add(l_Insured)
            Return InsuredList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " Name , FirstName ", sortExp)

        For Each expression As GridFilterExpression In filterExp
            If expression.FieldName = "EffDate" Or expression.FieldName = "TermDate" Or expression.FieldName = "DOB" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " & _
                        " SELECT " & _
                            " q.* " & _
                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                                    " SELECT " & _
                                            " ins.pty_id                                                PtyID " & _
                                         " , ins.name						                            Name " & _
                                         " , ins.first_name					                            FirstName " & _
                                         " , ins.birth_date                      		                DOB " & _
                                         " , ( CASE  WHEN  ins.pty_id = :P_EMP_PTY_ID  THEN  'EMPLOYEE' " & _
                                         " ELSE " & _
                                                   " ( " & _
                                                        " SELECT " & _
                                                                " rt.rel_code " & _
                                                        " FROM " & _
                                                                " party_relationships pr " & _
                                                                " JOIN relationship_types rt ON ( pr.rel_typ_id = rt.rel_typ_id) " & _
                                                        " WHERE " & _
                                                                " pr.principal_pty_id = :P_EMP_PTY_ID " & _
                                                                " AND pr.related_pty_id = ins.pty_id ) " & _
                                        " END )   					                                    rel_code " & _
                                         " , vw.grp_num						                            GrpNum " & _
                                         " , vw.grp_name						                        GrpName " & _
                                         " , vw.network						                            Network " & _
                                         " , vw.net_effective_Date					                    EffDate " & _
                                         " , vw.net_termination_date				                    TermDate " & _
                                " FROM " & _
                                        " parties       ins " & _
                                        " LEFT JOIN plan_participant_networks_view  vw ON ( vw.pty_id = ins.pty_id  AND TRUNC(sysdate) BETWEEN vw.net_effective_date AND NVL(vw.net_termination_date, vw.pln_termination_date)) " & _
                                " WHERE " & _
                                     " ins.pty_id in ( " & _
                                                     " select " & _
                                                            " p2.pty_id " & _
                                                     " from " & _
                                                            " parties         p " & _
                                                            " join parties            p2      on ( 1 = 1) " & _
                                                            " left join party_relationships   pr      on ( p.pty_id = pr.principal_pty_id ) " & _
                                                    " where " & _
                                                            " p.pty_id = :P_EMP_PTY_ID " & _
                                                            " and ( " & _
                                                                    " p2.pty_id = p.pty_id " & _
                                                            " or " & _
                                                                    " p2.pty_id = pr.related_pty_id ) " & _
                                                                " ) " & _
                                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_EMP_PTY_ID", OracleType.Number).Value = PtyID
            daInsured.SelectCommand = cmd
            daInsured.Fill(dsInsured)

            For Each drInsured As DataRow In dsInsured.Tables(0).Rows
                l_Insured = New InsuredList
                l_Insured.PtyID = drInsured("PtyID").ToString
                l_Insured.Name = drInsured("Name").ToString
                l_Insured.FirstName = drInsured("FirstName").ToString
                If drInsured("DOB") Is DBNull.Value Then
                    l_Insured.DOB = ""
                Else
                    l_Insured.DOB = Format(drInsured("DOB"), "MM-dd-yyyy")
                End If
                l_Insured.Rel_Code = drInsured("rel_code").ToString
                l_Insured.GrpNum = drInsured("GrpNum").ToString
                l_Insured.GrpName = drInsured("GrpName").ToString
                l_Insured.Network = drInsured("Network").ToString
                If drInsured("EffDate") Is DBNull.Value Then
                    l_Insured.EffDate = ""
                Else
                    l_Insured.EffDate = Format(drInsured("EffDate"), "MM-dd-yyyy")
                End If
                If drInsured("TermDate") Is DBNull.Value Then
                    l_Insured.TermDate = ""
                Else
                    l_Insured.TermDate = Format(drInsured("TermDate"), "MM-dd-yyyy")
                End If
                l_Insured.RowCount = drInsured("rows_count").ToString
                l_Insured.ErrMsg = "SUCCESS"
                InsuredList.Add(l_Insured)
            Next
        Catch ex As Exception
            l_Insured = New InsuredList
            l_Insured.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InsuredList.Add(l_Insured)
        Finally
            dsInsured.Clear()
            daInsured.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InsuredList
    End Function

    Public Class InsuredList
        Private _PtyID As String
        Private _Name As String
        Private _FirstName As String
        Private _DOB As String
        Private _Rel_Code As String
        Private _GrpNum As String
        Private _GrpName As String
        Private _Network As String
        Private _EffDate As String
        Private _TermDate As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property PtyID As String
            Get
                Return _PtyID
            End Get
            Set(ByVal value As String)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property

        Public Property Name As String
            Get
                Return _Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property FirstName As String
            Get
                Return _FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property DOB As String
            Get
                Return _DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property Rel_Code As String
            Get
                Return _Rel_Code
            End Get
            Set(ByVal value As String)
                If Me._Rel_Code <> value Then
                    Me._Rel_Code = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return _GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property GrpName As String
            Get
                Return _GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property Network As String
            Get
                Return _Network
            End Get
            Set(ByVal value As String)
                If Me._Network <> value Then
                    Me._Network = value
                End If
            End Set
        End Property

        Public Property EffDate As String
            Get
                Return _EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate As String
            Get
                Return _TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property RowCount As Int32
            Get
                Return _RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNetworkList(ByVal PtyID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExp As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of NetworkList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daNetwork As New OracleDataAdapter
        Dim dsNetwork As New DataSet()
        Dim NetworkList As New System.Collections.Generic.List(Of NetworkList)
        Dim l_Network As New NetworkList
        Dim query, filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName").ToString = "" Then
            l_Network = New NetworkList
            l_Network.ErrMsg = "Session Expired"
            NetworkList.Add(l_Network)
            Return NetworkList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " EffDate desc ", sortExp)

        For Each expression As GridFilterExpression In filterExp
            If expression.FieldName = "EffDate" Or expression.FieldName = "TermDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " & _
                        " SELECT " & _
                            " q.* " & _
                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                                   " SELECT " & _
                                          " pty_id                      PtyID " & _
                                           " , grp_id			        GrpID " & _
                                           " , pln_id			        PlnID " & _
                                           " , network			        Network " & _
                                           " , net_effective_date		EffDate " & _
                                           " , net_termination_date		TermDate " & _
                                           " , grp_num			        GrpNum " & _
                                           " , grp_name			        GrpName " & _
                                    " FROM " & _
                                            " plan_participant_networks_view " & _
                                    " WHERE " & _
                                            " pty_id = " & PtyID & _
                                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daNetwork.SelectCommand = cmd
            daNetwork.Fill(dsNetwork)

            For Each drNetwork As DataRow In dsNetwork.Tables(0).Rows
                l_Network = New NetworkList
                l_Network.PtyID = drNetwork("PtyID").ToString
                l_Network.GrpID = drNetwork("GrpID").ToString
                l_Network.PlnID = drNetwork("PlnID").ToString
                l_Network.Network = drNetwork("Network").ToString
                If drNetwork("EffDate") Is DBNull.Value Then
                    l_Network.EffDate = ""
                Else
                    l_Network.EffDate = Format(drNetwork("EffDate"), "MM-dd-yyyy")
                End If
                If drNetwork("TermDate") Is DBNull.Value Then
                    l_Network.TermDate = ""
                Else
                    l_Network.TermDate = Format(drNetwork("TermDate"), "MM-dd-yyyy")
                End If
                l_Network.GrpNum = drNetwork("GrpNum").ToString
                l_Network.GrpName = drNetwork("GrpName").ToString
                l_Network.RowCount = drNetwork("rows_count").ToString
                l_Network.ErrMsg = "SUCCESS"
                NetworkList.Add(l_Network)
            Next
        Catch ex As Exception
            l_Network = New NetworkList
            l_Network.ErrMsg = ex.Message.ToString.Replace("""", "'")
            NetworkList.Add(l_Network)
        Finally
            dsNetwork.Clear()
            daNetwork.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return NetworkList
    End Function

    Public Class NetworkList
        Private _PtyID As String
        Private _GrpID As String
        Private _PlnID As String
        Private _Network As String
        Private _EffDate As String
        Private _TermDate As String
        Private _GrpNum As String
        Private _GrpName As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property PtyID As String
            Get
                Return _PtyID
            End Get
            Set(ByVal value As String)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property

        Public Property GrpID As String
            Get
                Return _GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property PlnID As String
            Get
                Return _PlnID
            End Get
            Set(ByVal value As String)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property

        Public Property Network As String
            Get
                Return _Network
            End Get
            Set(ByVal value As String)
                If Me._Network <> value Then
                    Me._Network = value
                End If
            End Set
        End Property

        Public Property EffDate As String
            Get
                Return _EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate As String
            Get
                Return _TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return _GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property GrpName As String
            Get
                Return _GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property RowCount As Int32
            Get
                Return _RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNotesList(ByVal PtyID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExp As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of NotesList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daNote As New OracleDataAdapter
        Dim dsNote As New DataSet()
        Dim NotesList As New System.Collections.Generic.List(Of NotesList)
        Dim l_Note As New NotesList
        Dim query, filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName").ToString = "" Then
            l_Note = New NotesList
            l_Note.ErrMsg = "Session Expired"
            NotesList.Add(l_Note)
            Return NotesList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " EffDate desc ", sortExp)

        For Each expression As GridFilterExpression In filterExp
            If expression.FieldName = "EffDate" Or expression.FieldName = "TermDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " & _
                        " SELECT " & _
                            " q.* " & _
                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                                   " SELECT " & _
                                        " n.not_id              NotID " & _
                                         " , n.grp_id			GrpID " & _
                                         " , n.comments			Comments " & _
                                         " , n.effective_date		EffDate " & _
                                         " , n.termination_date		TermDate " & _
                                         " , n.not_type_id			NotTypID " & _
                                         " , nt.not_type_code		NotTypCode " & _
                                " FROM " & _
                                        " notes     n " & _
                                        " JOIN notes_types	nt ON (nt.not_type_id=n.not_type_id) " & _
                                " WHERE " & _
                                        " n.pty_id = " & PtyID & _
                                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daNote.SelectCommand = cmd
            daNote.Fill(dsNote)

            For Each drNote As DataRow In dsNote.Tables(0).Rows
                l_Note = New NotesList
                l_Note.NotID = drNote("NotID").ToString
                l_Note.GrpId = drNote("GrpID").ToString
                l_Note.Comments = drNote("Comments").ToString
                If drNote("EffDate") Is DBNull.Value Then
                    l_Note.EffDate = ""
                Else
                    l_Note.EffDate = Format(drNote("EffDate"), "MM-dd-yyyy")
                End If
                If drNote("TermDate") Is DBNull.Value Then
                    l_Note.TermDate = ""
                Else
                    l_Note.TermDate = Format(drNote("TermDate"), "MM-dd-yyyy")
                End If
                l_Note.NotTypID = drNote("NotTypID").ToString
                l_Note.NotTypCode = drNote("NotTypCode").ToString
                l_Note.RowCount = drNote("rows_count").ToString
                l_Note.ErrMsg = "SUCCESS"
                NotesList.Add(l_Note)
            Next
        Catch ex As Exception
            l_Note = New NotesList
            l_Note.ErrMsg = ex.Message.ToString.Replace("""", "'")
            NotesList.Add(l_Note)
        Finally
            dsNote.Clear()
            daNote.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return NotesList
    End Function

    Public Class NotesList
        Private _NotID As String
        Private _GrpId As String
        Private _Comments As String
        Private _EffDate As String
        Private _TermDate As String
        Private _NotTypID As String
        Private _NotTypCode As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property NotID As String
            Get
                Return _NotID
            End Get
            Set(ByVal value As String)
                If Me._NotID <> value Then
                    Me._NotID = value
                End If
            End Set
        End Property
        Public Property GrpId As String
            Get
                Return _GrpId
            End Get
            Set(ByVal value As String)
                If Me._GrpId <> value Then
                    Me._GrpId = value
                End If
            End Set
        End Property
        Public Property Comments As String
            Get
                Return _Comments
            End Get
            Set(ByVal value As String)
                If Me._Comments <> value Then
                    Me._Comments = value
                End If
            End Set
        End Property
        Public Property EffDate As String
            Get
                Return _EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property
        Public Property TermDate As String
            Get
                Return _TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property NotTypID As String
            Get
                Return _NotTypID
            End Get
            Set(ByVal value As String)
                If Me._NotTypID <> value Then
                    Me._NotTypID = value
                End If
            End Set
        End Property
        Public Property NotTypCode As String
            Get
                Return _NotTypCode
            End Get
            Set(ByVal value As String)
                If Me._NotTypCode <> value Then
                    Me._NotTypCode = value
                End If
            End Set
        End Property

        Public Property RowCount As Int32
            Get
                Return _RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


