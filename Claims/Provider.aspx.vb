'========================================================================
' Purpose : Provider in Claims
''=======================================================================
''================================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya           11-Mar-15           Initial 
''   
'' Anupriya           13-Oct-15           Added New ClaimProviderModel for UserControl
''
'' Anupriya           10-Dec-15           Changed ImageButton for Save,Update to RadButton
''
'' Vijayalakshmi,     30-Jun-16            Revisit  
'' Malathy
''
'' Malathy           08-Sep-2016           Pty Id filter added in find Provider
''
''Vijayalakshmi      30-Sep-2016           Added condition to rebind the rgProviders
''
''Vijayalakshmi      03-Oct-2016           Added Address column in Provider Search
''
''M.Ushanandhini     14-Dec-2016           ucAttachment changed to ucClientAttachment 
''
''R.Surendar         07-Apr-2017           Changed Entity Data source to Client side.
''
''Sahimeenal K       31-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''====================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Claims_Provider
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsClaims.asmx"))

        If Request("Context") = "View" Then
            InsertAddButton.Visible = False
            rtbFID.ReadOnly = True
            rtbnpi.ReadOnly = True
            rtbname.ReadOnly = True
            rtbfirstname.ReadOnly = True
            rtbMiddle.ReadOnly = True
            rntbptyid.ReadOnly = True
            rcbgender.Enabled = False
            rcbcategory.Enabled = False
            rbProviderInsert.Visible = False
            rbProviderSaveCancel.Visible = False
            lblfid.Visible = False
            lblvalname.Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("EditAddress").Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("DeleteAddress").Visible = False
            rgContactInfo.MasterTableView.Columns.FindByUniqueName("EditContactInfo").Visible = False
            rgContactInfo.MasterTableView.Columns.FindByUniqueName("DeleteContactInfo").Visible = False
            rgProviderClassUsage.MasterTableView.Columns.FindByUniqueName("EditClass").Visible = False
            rgProviderClassUsage.MasterTableView.Columns.FindByUniqueName("DeleteClass").Visible = False
            rgProviderNetwork.MasterTableView.Columns.FindByUniqueName("EditNetwork").Visible = False
            rgProviderNetwork.MasterTableView.Columns.FindByUniqueName("DeleteNetwork").Visible = False
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("EditAltKey").Visible = False
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("DeleteAltKey").Visible = False
            rgProviderAffiliations.MasterTableView.Columns.FindByUniqueName("EditProvAff").Visible = False
            rgProviderAffiliations.MasterTableView.Columns.FindByUniqueName("DeleteProvAff").Visible = False
            rgProviderCredentials.MasterTableView.Columns.FindByUniqueName("DeleteProvCreden").Visible = False
            rgAlias.MasterTableView.Columns.FindByUniqueName("EditProvAlias").Visible = False
            rgAlias.MasterTableView.Columns.FindByUniqueName("DeleteProvAlias").Visible = False
            hfReqContext.Value = Request("Context")
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProviders(ByVal ptyid As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " & _
                            " fid_ssn " & _
                            " , pty_id " & _
                            " , npi " & _
                            " , name " & _
                            " , first_name " & _
                            " , middle_initial " & _
                            " , gender " & _
                            " , provider_category " & _
                    " FROM " & _
                            " parties  pty  " & _
                    " WHERE " & _
                            " pty_id=" & ptyid


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("fid_ssn").ToString + "|" + dr("npi").ToString + "|" + dr("name").ToString + "|" + dr("first_name").ToString +
                    "|" + dr("middle_initial").ToString + "|" + dr("pty_id").ToString + "|" + dr("gender").ToString + "|" + dr("provider_category").ToString
                dr.Close()
            Else
                result = "NO_RECORD"
            End If
            dr.Dispose()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPartySearch(ByVal pageIndex As Int32, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Party)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim PartyList As New System.Collections.Generic.List(Of Party)
        Dim l_Party As New Party
        Dim query As String = String.Empty
        Dim whereCond As String = ""
        Dim fromRecNo, toRecNo As Integer
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Party = New Party
            l_Party.ErrMsg = "Session Expired"
            PartyList.Add(l_Party)
        End If
        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fid_ssn ", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " & _
                                                            " SELECT " & _
                                                                    " q.* " & _
                                                                    " , Count(*) OVER() PartyCnt" & _
                                                                    " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                    " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                            " FROM ( " & _
                                                                    " SELECT " & _
                                                                                " pty.fid_ssn " & _
                                                                                " ,pty.npi " & _
                                                                                " , pty.pty_id " & _
                                                                                " , pty.name " & _
                                                                                " , pty.first_name " & _
                                                                                " , pty.middle_initial " & _
                                                                                " , pty.gender " & _
                                                                                " , pty.provider_category " & _
                                                                                " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 80)	    FullName" & _
                                                                                " , NVL2(a_typ.add_type_code, a_typ.add_type_code || ' - ', '') " & _
                                                                                "   || a.address_1 " & _
                                                                                "   || NVL2(a.address_2, ', ' || a.address_2, '') " & _
                                                                                "   || NVL2(a.address_3, ', ' || a.address_3, '') " & _
                                                                                "   || NVL2(a.city, ', ' || a.city, '') " & _
                                                                                "   || NVL2(a.state, ' ' || a.state, '') " & _
                                                                                "   || NVL2(a.zip, ' ' || a.zip, '')     address " & _
                                                                    " FROM " & _
                                                                                    " parties  pty " & _
                                                                                    " LEFT JOIN addresses a ON ( pty.pty_id = a.pty_id ) " & _
                                                                                    " LEFT JOIN address_types a_typ ON ( a.add_type_id = a_typ.add_type_id ) " & _
                                                                    " WHERE " & _
                                                                                    " exists(select 1 from party_usages pu, party_types pt " & _
                                                                                    " WHERE pu.pty_id = pty.pty_id AND pt.pty_typ_id=pu.pty_typ_id AND pt.pty_typ_code='PRO') " & _
                                                                    " ORDER BY " & _
                                                                                    " pty.fid_ssn " & _
                                                                 " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
                cmdParty = New OracleCommand(query, con)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)
                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_Party = New Party
                    l_Party.pty_id = drParty("pty_id").ToString
                    l_Party.fid_ssn = drParty("fid_ssn").ToString
                    l_Party.name = drParty("name").ToString
                    l_Party.first_name = drParty("first_name").ToString
                    l_Party.FullName = drParty("FullName").ToString
                    l_Party.address = drParty("address").ToString
                    l_Party.npi = drParty("npi").ToString
                    l_Party.middle_initial = drParty("middle_initial").ToString
                    l_Party.gender = drParty("gender").ToString
                    l_Party.provider_category = drParty("provider_category").ToString
                    l_Party.RowCount = drParty("rows_count")
                    l_Party.ErrMsg = "SUCCESS"
                    PartyList.Add(l_Party)
                Next
            Catch ex As Exception
                l_Party = New Party
                l_Party.ErrMsg = ex.Message.ToString
                PartyList.Add(l_Party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                con.Close()
            End Try
        End If
        Return PartyList
    End Function

    Public Class Party
        Private _pty_id As String
        Private _fid_ssn As String
        Private _name As String
        Private _FullName As String
        Private _address As String
        Private _npi As String
        Private _first_name As String
        Private _middle_initial As String
        Private _gender As String
        Private _provider_category As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property

        Public Property FullName() As String
            Get
                Return Me._FullName
            End Get
            Set(ByVal value As String)
                If Me._FullName <> value Then
                    Me._FullName = value
                End If
            End Set
        End Property

        Public Property npi() As String
            Get
                Return Me._npi
            End Get
            Set(ByVal value As String)
                If Me._npi <> value Then
                    Me._npi = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property middle_initial() As String
            Get
                Return Me._middle_initial
            End Get
            Set(ByVal value As String)
                If Me._middle_initial <> value Then
                    Me._middle_initial = value
                End If
            End Set
        End Property

        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property provider_category() As String
            Get
                Return Me._provider_category
            End Get
            Set(ByVal value As String)
                If Me._provider_category <> value Then
                    Me._provider_category = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function Partysave(ByVal Partymode As String, ByVal tin As String, ByVal npi As String, ByVal Name As String, ByVal Firstname As String, ByVal Mi As String, ByVal ptyid As String, ByVal gender As String, ByVal category As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Parties As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            query = " DECLARE " & _
                            " l_pty_id	NUMBER ; " & _
                    " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                            " SELECT cla_pty_seq.nextval INTO l_pty_id FROM DUAL ; " & _
                                " INSERT INTO parties ( " & _
                                            " pty_id " & _
                                            " ,name " & _
                                            " ,first_name " & _
                                            " ,middle_initial " & _
                                            " ,fid_ssn " & _
                                            " ,NPI " & _
                                            " ,pty_type" & _
                                            " ,gender " & _
                                            " ,provider_category " &
                                            " ,pty_num " & _
                                            " , risk_pool_candidate " & _
                                            " ) " & _
                                " VALUES ( " & _
                                            "  l_pty_id " & _
                                            " , :P_NAME " & _
                                            " , :P_FIRST_NAME " & _
                                            " , :P_MIDDLE_INITIAL " & _
                                            " , :P_FID_SSN " & _
                                            " , :P_NPI " & _
                                            " , 'PTY' " & _
                                            " , :P_GENDER " & _
                                            " , :P_PROVIDER_CATEGORY " & _
                                            " , l_pty_id " & _
                                            " , 'N'" & _
                                            " ) " & _
                                " RETURNING pty_id INTO :P_PTY_ID ; " & _
                            " pty_pkg.insert_pty_usage ( l_pty_id, 'PRO' ); " & _
                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                    " UPDATE parties  SET  " & _
                                        " name			          =  :P_NAME " & _
                                        " ,first_name		      =  :P_FIRST_NAME " & _
                                        " ,middle_initial		  =  :P_MIDDLE_INITIAL " & _
                                        " ,fid_ssn		          =  :P_FID_SSN " & _
                                        " ,NPI			          =  :P_NPI " & _
                                        " ,gender			      =  :P_GENDER " & _
                                        " ,provider_category	  =  :P_PROVIDER_CATEGORY " & _
                                    " WHERE " & _
                                        " pty_id  = :P_PTY_ID ; " & _
                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                    " DELETE FROM parties WHERE  pty_id   = :P_PTY_ID ; " & _
                            " END IF ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                        " END;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Parties = New OracleParameter("P_PTY_ID", OracleType.Number, 10)
            l_Parties.Direction = ParameterDirection.InputOutput
            If ptyid = "" Then
                l_Parties.Value = DBNull.Value
            Else
                l_Parties.Value = ptyid
            End If

            cmd.Parameters.Add(l_Parties)
            cmd.Parameters.Add("P_FID_SSN", OracleType.VarChar, 12).Value = IIf(tin <> "", tin, DBNull.Value)
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 80).Value = IIf(npi <> "", npi, DBNull.Value)
            cmd.Parameters.Add("P_NAME", OracleType.VarChar, 40).Value = IIf(Name <> "", Name, DBNull.Value)
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = IIf(Firstname <> "", Firstname, DBNull.Value)
            cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = IIf(Mi <> "", Mi, DBNull.Value)
            cmd.Parameters.Add("P_GENDER", OracleType.VarChar, 1).Value = IIf(gender <> "", gender, DBNull.Value)
            cmd.Parameters.Add("P_PROVIDER_CATEGORY", OracleType.VarChar, 10).Value = IIf(category <> "", category, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Partymode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Partymode <> "DELETE" Then
                    result = result + "|" + l_Parties.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    'address tab
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddress(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Address)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim Address As New Address
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim AddressList As New System.Collections.Generic.List(Of Address)

        If HttpContext.Current.Session("username") Is Nothing Then
            Address = New Address
            Address.ErrMsg = "Session Expired"
            AddressList.Add(Address)
        End If

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " addID ", SortExpression)

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effectivaDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "terminationDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
            End If
        Next

        Try
            con.Open()


            query = "SELECT " & _
                        " q.* " & _
                            " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        "FROM ( " & _
                        " SELECT " & _
                                        "   add_id                                      addID " & _
                                        " , adt.add_type_code                          addTypeCode " & _
                                        " , adr.add_type_id                            addTypID" & _
                                        " , address_1                                  address_1 " & _
                                        " , address_2                                  address_2 " & _
                                        " , address_3                                  address_3 " & _
                                        " , city                                       city" & _
                                        " , state                                      state" & _
                                        " , zip                                        zip" & _
                                        " , active_flag                                activeFlag" & _
                                        " , effective_date                             effectivaDate" & _
                                        " , termination_date                           terminationDate " & _
                                " FROM " & _
                                        " addresses		adr " & _
                                        " JOIN address_types	adt	ON (adt.add_type_id = adr.add_type_id) " & _
                                " WHERE " & _
                                        " pty_id = " & ptyID & _
                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)

            For Each dr As DataRow In dsAddress.Tables(0).Rows
                Address = New Address
                Address.addTypeCode = dr("addTypeCode").ToString
                Address.addID = dr("addID").ToString
                Address.addTypID = dr("addTypID").ToString
                Address.address_1 = dr("address_1").ToString
                Address.address_2 = dr("address_2").ToString
                Address.address_3 = dr("address_3").ToString
                Address.city = dr("city").ToString
                Address.state = dr("state").ToString
                Address.zip = dr("zip").ToString
                If dr("effectivaDate").ToString <> "" Then
                    Address.effectivaDate = Format(dr("effectivaDate"), "MM-dd-yyyy")
                End If
                If dr("terminationDate").ToString <> "" Then
                    Address.terminationDate = Format(dr("terminationDate"), "MM-dd-yyyy")
                End If
                Address.activeFlag = dr("activeFlag").ToString
                Address.ErrMsg = "SUCCESS"
                AddressList.Add(Address)
            Next
        Catch ex As Exception
            Address = New Address
            Address.ErrMsg = ex.Message.Replace("""", "'")
            AddressList.Add(Address)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AddressList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddressType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                             "   adt.add_type_id " & _
                             " , adt.add_type_code " & _
                " FROM " & _
                            " address_types adt " & _
                " ORDER BY " & _
                            " adt.add_type_code"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAddrType As New OracleDataAdapter(cmd)
        Dim dtAddrType As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daAddrType.Fill(dtAddrType)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtAddrType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("add_type_id").ToString()
                itemData.Text = dtRow("add_type_code").ToString()
                itemData.Attributes("add_type_code") = dtRow("add_type_code").ToString()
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
            dtAddrType.Dispose()
            daAddrType.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function AddressSave(ByVal addressType As String, ByVal addressID As String, ByVal addressTypID As String, ByVal address1 As String, ByVal address2 As String, ByVal address3 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal effectivaDate As String, ByVal terminationDate As String, ByVal activeFlag As String, ByVal ptyID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, AddID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            If addressType = "Insert" Then
                query = " BEGIN " & _
                                    " 	INSERT INTO " & _
                                    " 		addresses ( " & _
                                    " 			add_type_id " & _
                                    " 			, address_1 " & _
                                    " 			, address_2 " & _
                                    " 			, address_3 " & _
                                    " 			, city " & _
                                    " 			, state " & _
                                    " 			, zip " & _
                                    " 			, effective_date " & _
                                    " 			, termination_date " & _
                                    " 			, active_flag " & _
                                    " 			, pty_id " & _
                                    " 			) " & _
                                    " 		VALUES ( " & _
                                    " 			:P_ADD_TYPE_ID " & _
                                    " 			, :P_ADDRESS_1 " & _
                                    " 			, :P_ADDRESS_2 " & _
                                    " 			, :P_ADDRESS_3 " & _
                                    " 			, :P_CITY " & _
                                    " 			, :P_STATE " & _
                                    " 			, :P_ZIP " & _
                                    " 			, :P_EFFECTIVE_DATE " & _
                                    " 			, :P_TERMINATION_DATE " & _
                                    " 			, :P_ACTIVE_FLAG " & _
                                    " 			, :P_PTY_ID " & _
                                    " 			) " & _
                                    " 		RETURNING  " & _
                                    " 			add_id  " & _
                                    " 		INTO " & _
                                    " 			:P_ADD_ID ; " & _
                                    "  " & _
                                    " 		:P_MESSAGE := 'SUCCESS' ; " & _
                         " EXCEPTION " & _
                            " 	WHEN OTHERS THEN " & _
                                    " 	:P_MESSAGE := SQLERRM ; " & _
                        " END ; "

            ElseIf addressType = "Update" Then
                query = " BEGIN " & _
                                        " 	/* -- Updating the Address */ " & _
                                        " 	UPDATE " & _
                                                " 		addresses " & _
                                        " 	SET " & _
                                                " 		add_type_id	= :P_ADD_TYPE_ID " & _
                                                " 		, address_1	= :P_ADDRESS_1 " & _
                                                " 		, address_2	= :P_ADDRESS_2 " & _
                                                " 		, address_3	= :P_ADDRESS_3 " & _
                                                " 		, city		= :P_CITY " & _
                                                " 		, state		= :P_STATE " & _
                                                " 		, zip		= :P_ZIP " & _
                                                " 		, effective_date	= :P_EFFECTIVE_DATE " & _
                                                " 		, termination_date	= :P_TERMINATION_DATE " & _
                                                " 		, active_flag	= :P_ACTIVE_FLAG " & _
                                        " 	WHERE " & _
                                                " 		add_id = :P_ADD_ID ; " & _
                                                "  " & _
                                                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                    " 	WHEN OTHERS THEN " & _
                                        " 		:P_MESSAGE := SQLERRM ; " & _
                        " END ; "

            ElseIf addressType = "Delete" Then

                query = " BEGIN " & _
                                " 	/* -- Deleting the address */ " & _
                                " 	DELETE FROM addresses WHERE add_id = :P_ADD_ID ; " & _
                                "  " & _
                                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                " 		:P_MESSAGE := SQLERRM ; " & _
                        " END ; "
            End If
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If addressType = "Insert" Then
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = ptyID
            End If
            If addressType = "Insert" Or addressType = "Update" Then
                cmd.Parameters.Add("P_ADD_TYPE_ID", OracleType.Number, 10).Value = addressTypID
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = address1
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = address2
                cmd.Parameters.Add("P_ADDRESS_3", OracleType.VarChar, 60).Value = address3
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = city
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = state
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = zip
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = effectivaDate
                If terminationDate = Nothing Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = terminationDate
                End If

                cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 2).Value = activeFlag
                AddID = New OracleParameter("P_ADD_ID", OracleType.Number, 10)
                AddID.Direction = ParameterDirection.InputOutput
                If addressID = "" Then
                    AddID.Value = DBNull.Value
                Else
                    AddID.Value = addressID
                End If
                cmd.Parameters.Add(AddID)
            End If

            If addressType = "Delete" Then
                cmd.Parameters.Add("P_ADD_ID", OracleType.Number, 10).Value = addressID
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}|{1}", ErrMsg.Value, AddID.Value)
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Class Address
        Private _addTypeCode As String
        Private _addID As Int32
        Private _addTypID As Int32
        Private _address_1 As String
        Private _address_2 As String
        Private _address_3 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _effectivaDate As String
        Private _activeFlag As String
        Private _terminationDate As String
        Private _errMsg As String

        Public Property addID() As Int32
            Get
                Return Me._addID
            End Get
            Set(ByVal value As Int32)
                If Me._addID <> value Then
                    Me._addID = value
                End If
            End Set
        End Property
        Public Property addTypID() As Int32
            Get
                Return Me._addTypID
            End Get
            Set(ByVal value As Int32)
                If Me._addTypID <> value Then
                    Me._addTypID = value
                End If
            End Set
        End Property

        Public Property addTypeCode() As String
            Get
                Return Me._addTypeCode
            End Get
            Set(ByVal value As String)
                If Me._addTypeCode <> value Then
                    Me._addTypeCode = value
                End If
            End Set
        End Property

        Public Property address_1() As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property
        Public Property address_2() As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property

        Public Property address_3() As String
            Get
                Return Me._address_3
            End Get
            Set(ByVal value As String)
                If Me._address_3 <> value Then
                    Me._address_3 = value
                End If
            End Set
        End Property

        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property

        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property

        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property effectivaDate() As String
            Get
                Return Me._effectivaDate
            End Get
            Set(ByVal value As String)
                If Me._effectivaDate <> value Then
                    Me._effectivaDate = value
                End If
            End Set
        End Property

        Public Property activeFlag() As String
            Get
                Return Me._activeFlag
            End Get
            Set(ByVal value As String)
                If Me._activeFlag <> value Then
                    Me._activeFlag = value
                End If
            End Set
        End Property

        Public Property terminationDate() As String
            Get
                Return Me._terminationDate
            End Get
            Set(ByVal value As String)
                If Me._terminationDate <> value Then
                    Me._terminationDate = value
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

    Protected Sub rgAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAddress.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Address"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    'address end
    'contact info
    Protected Sub rgContactInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgContactInfo.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Contact Info"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageContactInfo(ByVal l_ConInfID As String, ByVal pty_id As String, ByVal inf_typ_id As String, ByVal info As String, ByVal effective_date As String, ByVal termination_date As String, ByVal Qualifier As String, ByVal Notes As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ConInfID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN " & _
                                                " INSERT INTO " & _
                                                        " contact_info ( " & _
                                                                    " info " & _
                                                                    " , qualifier " & _
                                                                    " , effective_date " & _
                                                                    " , termination_date " & _
                                                                    " , notes " & _
                                                                    " , pty_id " & _
                                                                    " , inf_typ_id " & _
                                                                " ) " & _
                                                    " VALUES ( " & _
                                                                    " :P_INFO " & _
                                                                    " , :P_QUALIFIER " & _
                                                                    " , :P_EFFECTIVE_DATE " & _
                                                                    " , :P_TERMINATION_DATE " & _
                                                                    " , :P_NOTES " & _
                                                                    " , :P_PTY_ID " & _
                                                                    " , :P_INF_TYP_ID " & _
                                                                " )  " & _
                                                " RETURNING con_inf_id INTO :P_CON_INF_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                    " contact_info " & _
                                                " SET " & _
                                                    " info = :P_INFO " & _
                                                    " , qualifier = :P_QUALIFIER " & _
                                                    " , effective_date = :P_EFFECTIVE_DATE " & _
                                                    " , termination_date = :P_TERMINATION_DATE " & _
                                                    " , notes = :P_NOTES " & _
                                                " WHERE " & _
                                                    " con_inf_id = :P_CON_INF_ID ; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                            " DELETE FROM contact_info WHERE con_inf_id = :P_CON_INF_ID ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERR ==== ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            ConInfID = New OracleParameter("P_CON_INF_ID", OracleType.Number, 10)
            ConInfID.Direction = ParameterDirection.InputOutput
            If l_ConInfID = "" Then
                ConInfID.Value = DBNull.Value
            Else
                ConInfID.Value = l_ConInfID
            End If
            cmd.Parameters.Add(ConInfID)
            cmd.Parameters.Add("P_INFO", OracleType.VarChar, 60).Value = info
            cmd.Parameters.Add("P_QUALIFIER", OracleType.VarChar, 20).Value = Qualifier
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effective_date <> "", effective_date, DBNull.Value)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(termination_date <> "", termination_date, DBNull.Value)
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 80).Value = Notes
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(pty_id <> "", pty_id, DBNull.Value)
            cmd.Parameters.Add("P_INF_TYP_ID", OracleType.Number, 10).Value = IIf(inf_typ_id <> "", inf_typ_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + ConInfID.Value.ToString
                End If
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetContactInfo(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ContactInfo)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daConInfo As New OracleDataAdapter
        Dim dsConInfo As New DataSet()
        Dim ConInfoList As New System.Collections.Generic.List(Of ContactInfo)
        Dim l_ConInfo As New ContactInfo
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String
        Dim l_sortExpressions As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ConInfo = New ContactInfo
            l_ConInfo.ErrMsg = "Session Expired"
            ConInfoList.Add(l_ConInfo)
        End If

        If SortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & SortExpression & ""
        Else
            l_sortExpressions = " ORDER BY effective_date desc, termination_date desc "
        End If


        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
            End If
        Next

        Try
            query = "SELECT " & _
                        " q.* " & _
                             " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                             " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM ( " & _
                            " SELECT " & _
                                    " ci.con_inf_id " & _
                                    " , cit.inf_typ_code " & _
                                    " , ci.inf_typ_id " & _
                                    " , ci.info " & _
                                    " , ci.effective_date " & _
                                    " , ci.termination_date " & _
                                    " , ci.qualifier " & _
                                    " , ci.notes " & _
                        " FROM " & _
                                    " contact_info                ci " & _
                                    " JOIN contact_info_types         cit        ON (cit.inf_typ_id = ci.inf_typ_id) " & _
                        " WHERE " & _
                                    " ci.pty_id = :P_PTY_ID  " & _
                        " ORDER BY " & _
                                    " ci.effective_date desc, ci.termination_date desc " & _
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = ptyID
            daConInfo.SelectCommand = cmd
            daConInfo.Fill(dsConInfo)

            For Each drConInfo As DataRow In dsConInfo.Tables(0).Rows
                l_ConInfo = New ContactInfo
                l_ConInfo.con_inf_id = drConInfo("con_inf_id").ToString
                l_ConInfo.inf_typ_code = drConInfo("inf_typ_code").ToString
                l_ConInfo.inf_typ_id = drConInfo("inf_typ_id").ToString
                l_ConInfo.info = drConInfo("info").ToString
                If drConInfo("effective_date").ToString <> "" Then
                    l_ConInfo.effective_date = Format(drConInfo("effective_date"), "MM-dd-yyyy")
                End If
                If drConInfo("termination_date").ToString <> "" Then
                    l_ConInfo.termination_date = Format(drConInfo("termination_date"), "MM-dd-yyyy")
                End If
                l_ConInfo.qualifier = drConInfo("qualifier").ToString
                l_ConInfo.notes = drConInfo("notes").ToString
                l_ConInfo.ErrMsg = "SUCCESS"
                ConInfoList.Add(l_ConInfo)
            Next
        Catch ex As Exception
            l_ConInfo = New ContactInfo
            l_ConInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ConInfoList.Add(l_ConInfo)
        Finally
            dsConInfo.Clear()
            daConInfo.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ConInfoList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetContactType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If
        query = " SELECT " & _
                        " cit.inf_typ_id " & _
                        " , cit.inf_typ_code " & _
                " FROM " & _
                        " contact_info_types      cit " & _
                "  WHERE " & _
                        " cit.inf_typ_code LIKE '" & matchStr & "'" & _
                " ORDER BY " & _
                        " cit.inf_typ_code  "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daTyp.Fill(dtTyp)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("inf_typ_id").ToString()
                itemData.Text = dtRow("inf_typ_code").ToString()
                itemData.Attributes("inf_typ_code") = dtRow("inf_typ_code").ToString()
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
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    Public Class ContactInfo
        Private _con_inf_id As String
        Private _inf_typ_code As String
        Private _inf_typ_id As String
        Private _info As String
        Private _effective_date As String
        Private _termination_date As String
        Private _qualifier As String
        Private _notes As String
        Private _errMsg As String

        Public Property con_inf_id() As String
            Get
                Return Me._con_inf_id
            End Get
            Set(ByVal value As String)
                If Me._con_inf_id <> value Then
                    Me._con_inf_id = value
                End If
            End Set
        End Property

        Public Property inf_typ_code() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
                End If
            End Set
        End Property

        Public Property inf_typ_id() As String
            Get
                Return Me._inf_typ_id
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_id <> value Then
                    Me._inf_typ_id = value
                End If
            End Set
        End Property

        Public Property info() As String
            Get
                Return Me._info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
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

        Public Property qualifier() As String
            Get
                Return Me._qualifier
            End Get
            Set(ByVal value As String)
                If Me._qualifier <> value Then
                    Me._qualifier = value
                End If
            End Set
        End Property

        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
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
    'contact info end
    'class start
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSpecialtyClass(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SpecialtyClass)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daSpecialtyClass As New OracleDataAdapter
        Dim dsSpecialtyClass As New DataSet
        Dim SpecialtyClass As New SpecialtyClass
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim SpecialtyClassList As New System.Collections.Generic.List(Of SpecialtyClass)

        If HttpContext.Current.Session("username") Is Nothing Then
            SpecialtyClass = New SpecialtyClass
            SpecialtyClass.ErrMsg = "Session Expired"
            SpecialtyClassList.Add(SpecialtyClass)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " pty_id ", SortExpression)

            For Each expression As GridFilterExpression In filterExpressionlist
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next


            query = "SELECT " & _
                                " q.* " & _
                                 " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    "FROM ( " & _
                            " SELECT " & _
                                        " pcu.pcu_id" & _
                                        " ,pcu.pty_id " & _
                                        " ,pc.prv_cls_id " & _
                                        " ,pc.prv_cls_code	         Code" & _
                                        " ,pc.description		     Description" & _
                                " FROM " & _
                                        " provider_class_usages    pcu " & _
                                        " JOIN provider_classes	pc	ON (pc.prv_cls_id = pcu.prv_cls_id) " & _
                                " WHERE " & _
                                        " pcu.pty_id = " & ptyID & _
                               " ORDER BY " & _
                                    " prv_cls_code ASC " & _
                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(query, con)
            daSpecialtyClass.SelectCommand = cmd
            daSpecialtyClass.Fill(dsSpecialtyClass)

            For Each dr As DataRow In dsSpecialtyClass.Tables(0).Rows
                SpecialtyClass = New SpecialtyClass
                SpecialtyClass.pcu_id = dr("pcu_id").ToString
                SpecialtyClass.Code = dr("Code").ToString
                SpecialtyClass.Description = dr("Description").ToString
                SpecialtyClass.prv_cls_id = dr("prv_cls_id").ToString
                SpecialtyClass.ErrMsg = "SUCCESS"
                SpecialtyClassList.Add(SpecialtyClass)
            Next
        Catch ex As Exception
            SpecialtyClass = New SpecialtyClass
            SpecialtyClass.ErrMsg = ex.Message.Replace("""", "'")
            SpecialtyClassList.Add(SpecialtyClass)
        Finally
            dsSpecialtyClass.Clear()
            daSpecialtyClass.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SpecialtyClassList
    End Function

    Public Class SpecialtyClass
        Private _pcu_id As String
        Private _Code As String
        Private _Description As String
        Private _prv_cls_id As String
        Private _ErrMsg As String

        Public Property pcu_id() As String
            Get
                Return Me._pcu_id
            End Get
            Set(ByVal value As String)
                If Me._pcu_id <> value Then
                    Me._pcu_id = value
                End If
            End Set
        End Property

        Public Property prv_cls_id() As String
            Get
                Return Me._prv_cls_id
            End Get
            Set(ByVal value As String)
                If Me._prv_cls_id <> value Then
                    Me._prv_cls_id = value
                End If
            End Set
        End Property

        Public Property Code() As String
            Get
                Return Me._Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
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
    End Class
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function SpecClassSave(ByVal SpecType As String, ByVal ConInfId As String, ByVal ptyId As String, ByVal ProviderClassCode As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_ConInfId As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                " INSERT INTO provider_class_usages( " & _
                                            " pty_id " & _
                                            " ,prv_cls_id) " & _
                                " VALUES( " & _
                                            "   :P_PTY_ID " & _
                                            " , :P_PRV_CLS_ID) " & _
                                " RETURNING pcu_id INTO :P_PCU_ID ; " & _
                            " ELSIF :P_MODE = 'UPDATE'THEN " & _
                                    " UPDATE provider_class_usages SET" & _
                                        " prv_cls_id = :P_PRV_CLS_ID " & _
                                    " WHERE  " & _
                                        " pcu_id = :P_PCU_ID; " & _
                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                    " DELETE FROM provider_class_usages WHERE" & _
                                        " pcu_id = :P_PCU_ID; " & _
                            " END IF;  " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                        " END;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_ConInfId = New OracleParameter("P_PCU_ID", OracleType.Number, 10)
            l_ConInfId.Direction = ParameterDirection.InputOutput
            If ConInfId = "" Then
                l_ConInfId.Value = DBNull.Value
            Else
                l_ConInfId.Value = ConInfId
            End If

            cmd.Parameters.Add(l_ConInfId)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(ptyId <> "", ptyId, DBNull.Value)
            cmd.Parameters.Add("P_PRV_CLS_ID", OracleType.Number, 10).Value = IIf(ProviderClassCode <> "", ProviderClassCode, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = SpecType
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If SpecType <> "DELETE" Then
                    result = result + "|" + l_ConInfId.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub rgProviderClassUsage_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProviderClassUsage.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgProviderClassUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Specialty/Class"
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProviderClassCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemdata As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        query = " SELECT " & _
                    " PRV_CLS_ID        prv_cls_id " & _
                    " ,PRV_CLS_CODE      prv_cls_code " & _
                    " ,DESCRIPTION       description " & _
                " FROM " & _
                     " PROVIDER_CLASSES " & _
                " ORDER BY " & _
                    " prv_cls_code ASC "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daSpecClass As New OracleDataAdapter(cmd)
        Dim dtSpecClass As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daSpecClass.Fill(dtSpecClass)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtSpecClass.Rows
                itemdata = New RadComboBoxItemData
                itemdata.Value = dtRow("prv_cls_id").ToString
                itemdata.Text = dtRow("prv_cls_code").ToString
                itemdata.Attributes("description") = dtRow("description").ToString
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemdata = New RadComboBoxItemData
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray
        Finally
            dtSpecClass.Dispose()
            daSpecClass.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function
    'class tab end
    'network tab start
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNetwork(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Network)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daNetwork As New OracleDataAdapter
        Dim dsNetwork As New DataSet
        Dim l_Network As New Network
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim NetworkList As New System.Collections.Generic.List(Of Network)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Network = New Network
            l_Network.ErrMsg = "Session Expired"
            NetworkList.Add(l_Network)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " prv_net_id ", SortExpression)

            For Each expression As GridFilterExpression In filterExpressionlist
                If expression.FieldName = "EffectiveDate" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                If expression.FieldName = "TerminationDate" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next

            query = "SELECT " & _
                            " q.* " & _
                                " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    "FROM ( " & _
                        " SELECT " & _
                                    " p.pty_id " & _
                                    " ,p.pty_num                 PartyNum" & _
                                    " ,pn.prv_net_id " & _
                                    " ,pn.pty_id_network " & _
                                    " ,pn.pty_id_provider" & _
                                    " ,pn.effective_date         EffectiveDate" & _
                                    " ,pn.termination_date       TerminationDate" & _
                            " FROM " & _
                                    " provider_networks pn " & _
                                    " JOIN parties  p ON (p.pty_id = pn.pty_id_network) " & _
                            " WHERE " & _
                                    " pn.pty_id_provider = " & ptyID & _
                            " ORDER BY " & _
                                " pn.prv_net_id " & _
                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daNetwork.SelectCommand = cmd
            daNetwork.Fill(dsNetwork)

            For Each dr As DataRow In dsNetwork.Tables(0).Rows
                l_Network = New Network
                l_Network.pty_id = dr("pty_id").ToString
                l_Network.prv_net_id = dr("prv_net_id").ToString
                l_Network.PartyNum = dr("PartyNum").ToString
                If dr("EffectiveDate").ToString <> "" Then
                    l_Network.EffectiveDate = Format(dr("EffectiveDate"), "MM-dd-yyyy")
                End If

                If dr("TerminationDate").ToString <> "" Then
                    l_Network.TerminationDate = Format(dr("TerminationDate"), "MM-dd-yyyy")
                End If
                l_Network.ErrMsg = "SUCCESS"
                NetworkList.Add(l_Network)
            Next
        Catch ex As Exception
            l_Network = New Network
            l_Network.ErrMsg = ex.Message.Replace("""", "'")
            NetworkList.Add(l_Network)
        Finally
            dsNetwork.Clear()
            daNetwork.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return NetworkList
    End Function

    Public Class Network
        Private _pty_id As String
        Private _prv_net_id As String
        Private _PartyNum As String
        Private _EffectiveDate As String
        Private _TerminationDate As String
        Private _ErrMsg As String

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

        Public Property prv_net_id() As String
            Get
                Return Me._prv_net_id
            End Get
            Set(ByVal value As String)
                If Me._prv_net_id <> value Then
                    Me._prv_net_id = value
                End If
            End Set
        End Property

        Public Property PartyNum() As String
            Get
                Return Me._PartyNum
            End Get
            Set(ByVal value As String)
                If Me._PartyNum <> value Then
                    Me._PartyNum = value
                End If
            End Set
        End Property

        Public Property EffectiveDate() As String
            Get
                Return Me._EffectiveDate
            End Get
            Set(ByVal value As String)
                If Me._EffectiveDate <> value Then
                    Me._EffectiveDate = value
                End If
            End Set
        End Property
        Public Property TerminationDate() As String
            Get
                Return Me._TerminationDate
            End Get
            Set(ByVal value As String)
                If Me._TerminationDate <> value Then
                    Me._TerminationDate = value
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
    End Class
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function NetworkSave(ByVal l_NetID As String, ByVal pty_id As String, ByVal partynum As String, ByVal effective_date As String, ByVal termination_date As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim NetworkID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN " & _
                                                " INSERT INTO " & _
                                                        " provider_networks ( " & _
                                                                    " pty_id_provider " & _
                                                                    " , effective_date " & _
                                                                    " , termination_date " & _
                                                                    " , pty_id_network " & _
                                                                    " ) " & _
                                                    " VALUES ( " & _
                                                                    " :P_PTY_ID_PROVIDER " & _
                                                                    " , :P_EFFECTIVE_DATE " & _
                                                                    " , :P_TERMINATION_DATE " & _
                                                                    " , :P_PTY_ID_NETWORK " & _
                                                                    " ) " & _
                                                   " RETURNING prv_net_id INTO :P_PRV_NET_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                    " provider_networks  " & _
                                                " SET " & _
                                                    " pty_id_provider	 = :P_PTY_ID_PROVIDER " & _
                                                    " , effective_date   = :P_EFFECTIVE_DATE " & _
                                                    " , termination_date = :P_TERMINATION_DATE " & _
                                                " WHERE " & _
                                                    " prv_net_id  = :P_PRV_NET_ID ; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                            " DELETE FROM provider_networks  WHERE prv_net_id = :P_PRV_NET_ID ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := ' PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            NetworkID = New OracleParameter("P_PRV_NET_ID", OracleType.Number, 10)
            NetworkID.Direction = ParameterDirection.InputOutput
            If l_NetID = "" Then
                NetworkID.Value = DBNull.Value
            Else
                NetworkID.Value = l_NetID
            End If
            cmd.Parameters.Add(NetworkID)
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effective_date <> "", effective_date, DBNull.Value)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(termination_date <> "", termination_date, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ID_NETWORK", OracleType.VarChar, 10).Value = IIf(partynum <> "", partynum, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ID_PROVIDER", OracleType.Number, 10).Value = IIf(pty_id <> "", pty_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + NetworkID.Value.ToString
                End If
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNetPty(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                             " nv.pty_id             " & _
                             " , nv.pty_num    " & _
                             " , nv.name       " & _
                " FROM " & _
                            " network_view nv " & _
                " ORDER BY " & _
                            " nv.name, nv.pty_num"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daNetpty As New OracleDataAdapter(cmd)
        Dim dtNetpty As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daNetpty.Fill(dtNetpty)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtNetpty.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Text = dtRow("pty_num").ToString()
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
            dtNetpty.Dispose()
            daNetpty.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub rgProviderNetwork_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProviderNetwork.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgProviderNetwork.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Network"
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    'network tab end
    'Alt keys start
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAltKeysValue(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AltKeyValues)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAltKeyValue As New OracleDataAdapter
        Dim dsAltKeyValue As New DataSet
        Dim AltKeyValues As New AltKeyValues
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim AltKeyList As New System.Collections.Generic.List(Of AltKeyValues)

        If HttpContext.Current.Session("username") Is Nothing Then
            AltKeyValues = New AltKeyValues
            AltKeyValues.ErrMsg = "Session Expired"
            AltKeyList.Add(AltKeyValues)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " objClsValue ", SortExpression)

            For Each expression As GridFilterExpression In filterExpressionlist
                If expression.FieldName = "effectivaDate" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                If expression.FieldName = "terminationDate" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next

            query = "SELECT " & _
                            " q.* " & _
                                  " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                                  " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM ( " & _
                    " SELECT " & _
                                    "   oi.effective_date              effectivaDate " & _
                                    " , oi.effective_date              effective_date " & _
                                    " , oi.obj_val_id                  objValID" & _
                                    " , oi.obj_ins_id                  objInsID " & _
                                    " , oi.termination_date            terminationDate" & _
                                    " , oi.termination_date            termination_date" & _
                                    " , oi.notes                       notes" & _
                                    " , ov.obj_cls_value               objClsValue" & _
                                    " , oc.name                        name" & _
                            " FROM " & _
                                    " object_class_instances	oi " & _
                                    " JOIN object_class_values	ov	ON (ov.obj_val_id = oi.obj_val_id) " & _
                                    " JOIN object_classifications	oc	ON (oc.obj_cls_id = ov.obj_cls_id) " & _
                            " WHERE " & _
                                    " oi.pty_id = " & ptyID & _
                             " ORDER BY " & _
                                    " ov.obj_cls_value  " & _
                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper



            cmd = New OracleCommand(query, con)
            daAltKeyValue.SelectCommand = cmd
            daAltKeyValue.Fill(dsAltKeyValue)

            For Each dr As DataRow In dsAltKeyValue.Tables(0).Rows
                AltKeyValues = New AltKeyValues
                If dr("effectivaDate").ToString <> "" Then
                    AltKeyValues.effectivaDate = Format(dr("effectivaDate"), "MM-dd-yyyy")
                End If
                If dr("terminationDate").ToString <> "" Then
                    AltKeyValues.terminationDate = Format(dr("terminationDate"), "MM-dd-yyyy")
                End If
                AltKeyValues.notes = dr("notes").ToString
                AltKeyValues.objValID = dr("objValID").ToString
                AltKeyValues.name = dr("name").ToString
                AltKeyValues.objInsID = dr("objInsID").ToString
                AltKeyValues.objClsValue = dr("objClsValue").ToString
                AltKeyValues.ErrMsg = "SUCCESS"
                AltKeyList.Add(AltKeyValues)
            Next
        Catch ex As Exception
            AltKeyValues = New AltKeyValues
            AltKeyValues.ErrMsg = ex.Message.Replace("""", "'")
            AltKeyList.Add(AltKeyValues)
        Finally
            dsAltKeyValue.Clear()
            daAltKeyValue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AltKeyList
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function AltKeySave(ByVal mode As String, ByVal objInsClsID As String, ByVal objValueID As String, ByVal effectivaDate As String, ByVal terminationDate As String, ByVal notes As String, ByVal ptyID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, ObjInsID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            If mode = "Insert" Then
                query = " BEGIN " & _
                                    " 		INSERT INTO " & _
                                    " 			object_class_instances ( " & _
                                    " 				  effective_date " & _
                                    " 				, termination_date " & _
                                    " 				, notes " & _
                                    " 				, pty_id " & _
                                    " 				, obj_val_id " & _
                                    " 				) " & _
                                    " 		VALUES ( " & _
                                    " 				  :P_EFFECTIVE_DATE " & _
                                    " 				, :P_TERMINATION_DATE " & _
                                    " 				, :P_NOTES " & _
                                    " 				, :P_PTY_ID " & _
                                    " 				, :P_OBJ_VAL_ID " & _
                                    " 				) " & _
                                    " 		RETURNING  " & _
                                    " 				obj_ins_id " & _
                                    " 		  INTO " & _
                                    " 				:P_OBJ_INS_ID ; " & _
                                    "  " & _
                                    " 		:P_MESSAGE := 'SUCCESS' ; " & _
                         " EXCEPTION " & _
                            " 	WHEN OTHERS THEN " & _
                                    " 	:P_MESSAGE := SQLERRM ; " & _
                        " END ; "

            ElseIf mode = "Update" Then
                query = " BEGIN " & _
                                        " 	/* -- Updating the Address */ " & _
                                       " UPDATE " & _
                                            "  object_class_instances " & _
                                       "  SET " & _
                                            "   effective_date = :P_EFFECTIVE_DATE " & _
                                            " , termination_date = :P_TERMINATION_DATE " & _
                                            " , notes = :P_NOTES " & _
                                            " , obj_val_id = :P_OBJ_VAL_ID " & _
                                    " WHERE " & _
                                        "  obj_ins_id = :P_OBJ_INS_ID; " & _
                                 "  " & _
                            " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                            " 	WHEN OTHERS THEN " & _
                                                    "  :P_MESSAGE := SQLERRM ; " & _
                        " END ; "
            End If


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If mode = "Insert" Then
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = ptyID
            End If
            If mode = "Insert" Or mode = "Update" Then
                cmd.Parameters.Add("P_OBJ_VAL_ID", OracleType.Number, 10).Value = objValueID
                cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 600).Value = notes
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime, 10).Value = effectivaDate
                If terminationDate = Nothing Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime, 10).Value = terminationDate
                End If

                ObjInsID = New OracleParameter("P_OBJ_INS_ID", OracleType.Number, 10)
                ObjInsID.Direction = ParameterDirection.InputOutput
                If objInsClsID = "" Then
                    ObjInsID.Value = DBNull.Value
                Else
                    ObjInsID.Value = objInsClsID
                End If
                cmd.Parameters.Add(ObjInsID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                result = String.Format("{0}|{1}", ErrMsg.Value, ObjInsID.Value)
            End If

            If mode = "Delete" Then
                query = " DELETE FROM object_class_instances WHERE obj_ins_id = " & objInsClsID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Class AltKeyValues
        Private _objInsID As Int32
        Private _notes As String
        Private _name As String
        Private _objClsValue As String
        Private _effectivaDate As String
        Private _terminationDate As String
        Private _objValID As String
        Private _errMsg As String

        Public Property objInsID() As Int32
            Get
                Return Me._objInsID
            End Get
            Set(ByVal value As Int32)
                If Me._objInsID <> value Then
                    Me._objInsID = value
                End If
            End Set
        End Property

        Public Property objValID() As String
            Get
                Return Me._objValID
            End Get
            Set(ByVal value As String)
                If Me._objValID <> value Then
                    Me._objValID = value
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
        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
        Public Property objClsValue() As String
            Get
                Return Me._objClsValue
            End Get
            Set(ByVal value As String)
                If Me._objClsValue <> value Then
                    Me._objClsValue = value
                End If
            End Set
        End Property

        Public Property effectivaDate() As String
            Get
                Return Me._effectivaDate
            End Get
            Set(ByVal value As String)
                If Me._effectivaDate <> value Then
                    Me._effectivaDate = value
                End If
            End Set
        End Property

        Public Property terminationDate() As String
            Get
                Return Me._terminationDate
            End Get
            Set(ByVal value As String)
                If Me._terminationDate <> value Then
                    Me._terminationDate = value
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
    Public Shared Function GetAltKeyName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                        "   oc.obj_cls_id " & _
                        " , oc.name " & _
                " FROM " & _
                        "  object_classifications	oc " & _
                        "  JOIN object_types		ot	ON (ot.obj_typ_id = oc.obj_typ_id) " & _
                 " WHERE " & _
                        "  ot.obj_typ_code = 'PARTY'" & _
                 " ORDER BY " & _
                        "  oc.name "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAltKeyName As New OracleDataAdapter(cmd)
        Dim dtAltKeyName As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daAltKeyName.Fill(dtAltKeyName)

            For Each dtRow As DataRow In dtAltKeyName.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("obj_cls_id").ToString()
                itemData.Text = dtRow("name").ToString()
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
            dtAltKeyName.Dispose()
            daAltKeyName.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindAltKeysValue(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                         " ocv.obj_cls_value " & _
                         " , ocv.obj_val_id " & _
                         " , ocv.obj_cls_id " & _
                  " FROM " & _
                         " object_class_values ocv " & _
                 " WHERE " & _
                         " ocv.obj_cls_id = '" & context("obj_cls_id") & "'" &
              " ORDER BY " & _
                         " ocv.obj_cls_value "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAltKeyValue As New OracleDataAdapter(cmd)
        Dim dtAltKeyValue As New DataTable()

        Try

            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daAltKeyValue.Fill(dtAltKeyValue)
            For Each dtRow As DataRow In dtAltKeyValue.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("obj_cls_value").ToString()
                itemData.Value = dtRow("obj_val_id").ToString()
                itemData.Attributes("obj_cls_value") = dtRow("obj_cls_value").ToString()
                itemData.Attributes("obj_val_id") = dtRow("obj_val_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtAltKeyValue.Dispose()
            daAltKeyValue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub rgAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAltKeys.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Alt Key"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    'Alt keys end
    'affiliations
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAffiliations(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Affiliations)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAffiliations As New OracleDataAdapter
        Dim dsAffiliations As New DataSet
        Dim l_Affiliations As New Affiliations
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim AffiliationsList As New System.Collections.Generic.List(Of Affiliations)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Affiliations = New Affiliations
            l_Affiliations.ErrMsg = "Session Expired"
            AffiliationsList.Add(l_Affiliations)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " TIN ", SortExpression)



            For Each expression As GridFilterExpression In filterExpressionlist
                If expression.FieldName = "EffDate" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                If expression.FieldName = "TermDate" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next


            query = "SELECT " & _
                        " q.* " & _
                             " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                             " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    "FROM ( " & _
                            " SELECT " & _
                                    " pha.pro_hos_id " & _
                                        " ,TRUNC (pha.effective_date)	    EffDate  " & _
                                        " ,TRUNC (pha.termination_date)	   TermDate " & _
                                        " ,pha.pty_id_provider             Providerid" & _
                                        " ,pha.pty_id_hospital             Hospitalid" & _
                                        " ,p.fid_ssn                       TIN" & _
                                        " ,p.name                          Name	  " & _
                                " FROM " & _
                                        " prov_hosp_affiliations	pha   " & _
                                        " JOIN parties  p ON (p.pty_id = pha.pty_id_hospital) " & _
                                " WHERE " & _
                                        " pha.pty_id_provider = " & ptyID & _
                                " ORDER BY " & _
                                    " p.fid_ssn " & _
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(query, con)
            daAffiliations.SelectCommand = cmd
            daAffiliations.Fill(dsAffiliations)

            For Each dr As DataRow In dsAffiliations.Tables(0).Rows
                l_Affiliations = New Affiliations
                l_Affiliations.pro_hos_id = dr("pro_hos_id").ToString
                l_Affiliations.TIN = dr("TIN").ToString
                l_Affiliations.Name = dr("Name").ToString
                If dr("EffDate").ToString <> "" Then
                    l_Affiliations.EffDate = Format(dr("EffDate"), "MM-dd-yyyy")
                End If
                If dr("TermDate").ToString <> "" Then
                    l_Affiliations.TermDate = Format(dr("TermDate"), "MM-dd-yyyy")
                End If
                l_Affiliations.Hospitalid = dr("Hospitalid").ToString
                l_Affiliations.ErrMsg = "SUCCESS"
                AffiliationsList.Add(l_Affiliations)
            Next
        Catch ex As Exception
            l_Affiliations = New Affiliations
            l_Affiliations.ErrMsg = ex.Message.Replace("""", "'")
            AffiliationsList.Add(l_Affiliations)
        Finally
            dsAffiliations.Clear()
            daAffiliations.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AffiliationsList
    End Function

    Public Class Affiliations
        Private _pro_hos_id As String
        Private _TIN As String
        Private _Name As String
        Private _EffDate As String
        Private _TermDate As String
        Private _Hospitalid As String
        Private _ErrMsg As String

        Public Property pro_hos_id() As String
            Get
                Return Me._pro_hos_id
            End Get
            Set(ByVal value As String)
                If Me._pro_hos_id <> value Then
                    Me._pro_hos_id = value
                End If
            End Set
        End Property

        Public Property TIN() As String
            Get
                Return Me._TIN
            End Get
            Set(ByVal value As String)
                If Me._TIN <> value Then
                    Me._TIN = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property Hospitalid() As String
            Get
                Return Me._Hospitalid
            End Get
            Set(ByVal value As String)
                If Me._Hospitalid <> value Then
                    Me._Hospitalid = value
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
    End Class
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function AffiliationSave(ByVal AffType As String, ByVal Pro_Hos_Id As String, ByVal Pty_Id_Hos As String, ByVal EffDate As String, ByVal TermDate As String, ByVal Pty_Id As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Pro_Hos_Id As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            query = " BEGIN " & _
                        " IF :P_MODE = 'INSERT' " & _
                            " THEN " & _
                                " INSERT INTO prov_hosp_affiliations( " & _
                                            " pty_id_provider " & _
                                            " ,pty_id_hospital " & _
                                            " ,Effective_date " & _
                                            " ,Termination_date) " & _
                                " VALUES( " & _
                                            "  :P_PTY_ID_PROVIDER " & _
                                            " ,:P_PTY_ID_HOSPITAL " & _
                                            " ,:P_EFFECTIVE_DATE " & _
                                            " ,:P_TERMINATION_DATE) " & _
                                " RETURNING pro_hos_id INTO :P_PRO_HOS_ID ;" & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                " UPDATE prov_hosp_affiliations  " & _
                                " SET " & _
                                    " pty_id_hospital = :P_PTY_ID_HOSPITAL" & _
                                    " ,effective_date = :P_EFFECTIVE_DATE " & _
                                    " ,termination_date = :P_TERMINATION_DATE " & _
                                " WHERE  " & _
                                    " pro_hos_id = :P_PRO_HOS_ID; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                " DELETE FROM prov_hosp_affiliations " & _
                                " WHERE " & _
                                    " pro_hos_id = :P_PRO_HOS_ID; " & _
                        " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                    " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                    " ROLLBACK ; " & _
                    " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Pro_Hos_Id = New OracleParameter("P_PRO_HOS_ID", OracleType.Number, 10)
            l_Pro_Hos_Id.Direction = ParameterDirection.InputOutput
            If Pro_Hos_Id = "" Then
                l_Pro_Hos_Id.Value = DBNull.Value
            Else
                l_Pro_Hos_Id.Value = Pro_Hos_Id
            End If

            cmd.Parameters.Add(l_Pro_Hos_Id)
            cmd.Parameters.Add("P_PTY_ID_PROVIDER", OracleType.Number, 10).Value = IIf(Pty_Id <> "", Pty_Id, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ID_HOSPITAL", OracleType.Number, 10).Value = IIf(Pty_Id_Hos <> "", Pty_Id_Hos, DBNull.Value)
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.VarChar, 10).Value = IIf(EffDate = "" Or EffDate = "null", DBNull.Value, EffDate)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.VarChar, 10).Value = IIf(TermDate = "" Or TermDate = "null", DBNull.Value, TermDate)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = AffType
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If AffType <> "DELETE" Then
                    result = result + "|" + l_Pro_Hos_Id.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetrcbSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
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
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " & _
                            " pty.fid_ssn " & _
                            " , pty.pty_id " & _
                            " , pty.name	  " & _
                    " FROM " & _
                            " parties  pty " & _
                    " WHERE " & _
                            " exists(select 1 from party_usages pu, party_types pt " & _
                            " WHERE pu.pty_id = pty.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code='PRO') " & _
                            " AND pty.fid_ssn LIKE '" & matchStr & "' " & _
                " ORDER BY " & _
                            " pty.fid_ssn "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daSSN As New OracleDataAdapter(cmd)
            Dim dtSSN As New DataTable()

            Try
                con.Open()
                daSSN.Fill(dtSSN)
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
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
                dtSSN.Dispose()
                daSSN.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rgProviderAffiliations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProviderAffiliations.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgProviderAffiliations.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Affiliation"
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    'affiliations end
    'credentials start
    <WebMethod(EnableSession:=True)> _
    Public Shared Function Getcredentials(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of credentials)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dacredentials As New OracleDataAdapter
        Dim dscredentials As New DataSet
        Dim l_credentials As New credentials
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim credentialsList As New System.Collections.Generic.List(Of credentials)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_credentials = New credentials
            l_credentials.ErrMsg = "Session Expired"
            credentialsList.Add(l_credentials)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " name ", SortExpression)

            For Each expression As GridFilterExpression In filterExpressionlist
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next

            query = "SELECT " & _
                            " q.* " & _
                             " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                             " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    "FROM ( " & _
                            " SELECT " & _
                                        " pc.pc_id " & _
                                        " ,c.cre_id " & _
                                        " ,ct.ct_id  " & _
                                        " ,c.name		Name " & _
                                        " ,ct.ct_code		Code" & _
                                        " ,pc.pty_id " & _
                                " FROM " & _
                                        " provider_credentials    pc  " & _
                                        " JOIN credentials        c	ON ( pc.cre_id = c.cre_id ) " & _
                                        " JOIN credential_types   ct	ON ( c.ct_id = ct.ct_id ) " & _
                                " WHERE " & _
                                        " pc.pty_id =  " & ptyID & _
                                " ORDER BY " & _
                                        " c.name " & _
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            dacredentials.SelectCommand = cmd
            dacredentials.Fill(dscredentials)

            For Each dr As DataRow In dscredentials.Tables(0).Rows
                l_credentials = New credentials
                l_credentials.pc_id = dr("pc_id").ToString
                l_credentials.Name = dr("Name").ToString
                l_credentials.Code = dr("Code").ToString
                l_credentials.ErrMsg = "SUCCESS"
                credentialsList.Add(l_credentials)
            Next
        Catch ex As Exception
            l_credentials = New credentials
            l_credentials.ErrMsg = ex.Message.Replace("""", "'")
            credentialsList.Add(l_credentials)
        Finally
            dscredentials.Clear()
            dacredentials.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return credentialsList
    End Function

    Public Class credentials
        Private _Name As String
        Private _Code As String
        Private _pc_id As String
        Private _ErrMsg As String

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property Code() As String
            Get
                Return Me._Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property pc_id() As String
            Get
                Return Me._pc_id
            End Get
            Set(ByVal value As String)
                If Me._pc_id <> value Then
                    Me._pc_id = value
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
    End Class
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function Credentialsave(ByVal Credentials As String, ByVal Pc_Id As String, ByVal Cre_Id As String, ByVal Pty_Id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_creid As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim Result = "SUCCESS"

        Try
            query = " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " 	INSERT INTO " & _
                            " 		provider_credentials ( " & _
                            " 			pty_id " & _
                            " 			,cre_id " & _
                            " 			) " & _
                            " 		VALUES ( " & _
                            " 			    :P_PTY_ID " & _
                            " 			   ,:P_CRE_ID " & _
                            " 			) " & _
                            "       RETURNING " & _
                            "           pc_id " & _
                            "       INTO " & _
                            "       :P_PC_ID;    " & _
                            "       :P_MESSAGE := 'SUCCESS'; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM provider_credentials  WHERE pc_id = :P_PC_ID ; " & _
                        " END IF ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := ' PROBLEM IN PROCEDURE ' || SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "


            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            l_creid = New OracleParameter("P_PC_ID", OracleType.Number, 10)
            l_creid.Direction = ParameterDirection.InputOutput
            If Pc_Id = "" Then
                l_creid.Value = DBNull.Value
            Else
                l_creid.Value = Pc_Id
            End If

            cmd.Parameters.Add(l_creid)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(Pty_Id <> "", Pty_Id, DBNull.Value)
            cmd.Parameters.Add("P_CRE_ID", OracleType.Number, 10).Value = IIf(Cre_Id <> "", Cre_Id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Credentials
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                Result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Credentials <> "DELETE" Then
                    Result = Result + "|" + l_creid.Value.ToString
                End If
            End If
        Catch ex As Exception
            Result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCreName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                             " c.name           name " & _
                             " ,c.description   description " & _
                             " ,ct.ct_code      code " & _
                             " , c.cre_id       cre_id" & _
                " FROM " & _
                            " CREDENTIALS           c  " & _
                            " JOIN CREDENTIAL_TYPES ct ON (ct.ct_id = c.ct_id) " & _
                " ORDER BY " & _
                            " c.name, ct.ct_code"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daCreName As New OracleDataAdapter(cmd)
        Dim dtCreName As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daCreName.Fill(dtCreName)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtCreName.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("cre_id").ToString()
                itemData.Text = dtRow("name").ToString()
                itemData.Attributes("code") = dtRow("code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtCreName.Dispose()
            daCreName.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub rgProviderCredentials_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProviderCredentials.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgProviderCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Credential"
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    'credentials end
    'alias start
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAlias(ByVal ptyID As String, ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AliasClass)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAlias As New OracleDataAdapter
        Dim dsAlias As New DataSet
        Dim filterExp As String
        Dim l_AliasClass As New AliasClass
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim AliasList As New System.Collections.Generic.List(Of AliasClass)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AliasClass = New AliasClass
            l_AliasClass.ErrMsg = "Session Expired"
            AliasList.Add(l_AliasClass)
        End If

        Try
            con.Open()

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " AliasType ", SortExpression)

            For Each expression As GridFilterExpression In filterExpressionlist
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next

            query = " SELECT " & _
                           " q.* " & _
                             " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " & _
                             " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM ( " & _
                                " SELECT " & _
                                            " pa.pty_id " & _
                                            " ,pa.pty_als_id  " & _
                                            " ,pa.pty_als_typ_id " & _
                                            " ,pa.pty_alias	ptyAlias" & _
                                            " ,pat.pty_als_typ_code	AliasType " & _
                                            " ,pat.description	Description " & _
                                    " FROM " & _
                                            " party_alias		pa  " & _
                                            " JOIN party_alias_types  pat ON ( pa.pty_als_typ_id = pat.pty_als_typ_id )  " & _
                                    " WHERE " & _
                                            " pa.pty_id =  " & ptyID & _
                                    " ORDER BY " & _
                                            " pat.pty_als_typ_code " & _
                        " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daAlias.SelectCommand = cmd
            daAlias.Fill(dsAlias)

            For Each dr As DataRow In dsAlias.Tables(0).Rows
                l_AliasClass = New AliasClass
                l_AliasClass.pty_als_id = dr("pty_als_id").ToString
                l_AliasClass.pty_als_typ_id = dr("pty_als_typ_id").ToString
                l_AliasClass.AliasType = dr("AliasType").ToString
                l_AliasClass.Description = dr("Description").ToString
                l_AliasClass.ptyAlias = dr("ptyAlias").ToString
                l_AliasClass.ErrMsg = "SUCCESS"
                AliasList.Add(l_AliasClass)
            Next
        Catch ex As Exception
            l_AliasClass = New AliasClass
            l_AliasClass.ErrMsg = ex.Message.Replace("""", "'")
            AliasList.Add(l_AliasClass)
        Finally
            dsAlias.Clear()
            daAlias.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AliasList
    End Function

    Public Class AliasClass
        Private _pty_als_id As String
        Private _AliasType As String
        Private _Description As String
        Private _ptyAlias As String
        Private _pty_als_typ_id As String
        Private _ErrMsg As String

        Public Property pty_als_id() As String
            Get
                Return Me._pty_als_id
            End Get
            Set(ByVal value As String)
                If Me._pty_als_id <> value Then
                    Me._pty_als_id = value
                End If
            End Set
        End Property

        Public Property pty_als_typ_id() As String
            Get
                Return Me._pty_als_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pty_als_typ_id <> value Then
                    Me._pty_als_typ_id = value
                End If
            End Set
        End Property

        Public Property AliasType() As String
            Get
                Return Me._AliasType
            End Get
            Set(ByVal value As String)
                If Me._AliasType <> value Then
                    Me._AliasType = value
                End If
            End Set
        End Property

        Public Property ptyAlias() As String
            Get
                Return Me._ptyAlias
            End Get
            Set(ByVal value As String)
                If Me._ptyAlias <> value Then
                    Me._ptyAlias = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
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
    End Class
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function AliasSave(ByVal Aliasmode As String, ByVal AliastypId As String, ByVal ptyId As String, ByVal ClassCode As String, ByVal ptyAlias As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Aliastype As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                " INSERT INTO party_alias( " & _
                                            " pty_alias " & _
                                            " ,pty_id " & _
                                            " ,pty_als_typ_id) " & _
                                " VALUES( " & _
                                            " :P_PTY_ALIAS" & _
                                            " , :P_PTY_ID " & _
                                            " , :P_PTY_ALS_TYP_ID) " & _
                                " RETURNING pty_als_id INTO :P_PTY_ALS_ID ; " & _
                            " ELSIF :P_MODE = 'UPDATE'THEN " & _
                                    " UPDATE party_alias  SET" & _
                                        " pty_alias = :P_PTY_ALIAS " & _
                                        " ,pty_als_typ_id = :P_PTY_ALS_TYP_ID " & _
                                    " WHERE  " & _
                                        " pty_als_id = :P_PTY_ALS_ID; " & _
                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                    " DELETE FROM party_alias  WHERE" & _
                                        " pty_als_id  = :P_PTY_ALS_ID; " & _
                            " END IF;  " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                        " END;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Aliastype = New OracleParameter("P_PTY_ALS_ID", OracleType.Number, 10)
            l_Aliastype.Direction = ParameterDirection.InputOutput
            If AliastypId = "" Then
                l_Aliastype.Value = DBNull.Value
            Else
                l_Aliastype.Value = AliastypId
            End If

            cmd.Parameters.Add(l_Aliastype)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(ptyId <> "", ptyId, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ALIAS", OracleType.VarChar, 20).Value = IIf(ptyAlias <> "", ptyAlias, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ALS_TYP_ID", OracleType.Number, 10).Value = IIf(ClassCode <> "", ClassCode, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Aliasmode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Aliasmode <> "DELETE" Then
                    result = result + "|" + l_Aliastype.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAliasTypeCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemdata As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        query = " SELECT " & _
                    " PTY_ALS_TYP_ID        pty_als_typ_id " & _
                    " ,PTY_ALS_TYP_CODE     pty_als_typ_code " & _
                    " ,DESCRIPTION          description " & _
                " FROM " & _
                     " PARTY_ALIAS_TYPES " & _
                " ORDER BY " & _
                    " pty_als_typ_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAliastype As New OracleDataAdapter(cmd)
        Dim dtAliastype As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daAliastype.Fill(dtAliastype)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtAliastype.Rows
                itemdata = New RadComboBoxItemData
                itemdata.Value = dtRow("pty_als_typ_id").ToString
                itemdata.Text = dtRow("pty_als_typ_code").ToString
                itemdata.Attributes("description") = dtRow("description").ToString
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemdata = New RadComboBoxItemData
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray
        Finally
            dtAliastype.Dispose()
            daAliastype.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    Protected Sub rgAlias_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAlias.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAlias.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Alias"
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub
    'alias end
End Class

