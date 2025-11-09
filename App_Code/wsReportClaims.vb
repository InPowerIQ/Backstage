'' Who                  When            What  
'' ----------          ----------       -------
'' Kavikumar          16-Jun-2016       Initial
''
'' Saravanan T        01-Aug-2016       Telerik RadGrid Excel Caption changes
''
'' Anandhi &          04-Oct-2016       Removed unwanted codes and set ErrMsg attrribute for GetGroupName, GetReportDestType, 
'' Saranya. A                           GetReportName, GetReportFormat, GetBankAccounts and GetRptFrequency 
''
'' Poorna K           11-Apr-2017       Added Additional Context (grpid) for GetGroupName function.
''
'' Poorna K           22-Sep-2017       Added con_con_id Attribute in GetGroupName function.
''
'' Kamatchi M         01-Mar-18         Removed con_con_id Attribute and changed EnterKeyCond in GetGroupName function. 
''
'' Kamatchi M         14-Mar-18         Changed EnterKeyCond in GetGroupName function. 
''
'' Monica V K         04-May-2020       Added trdx_report_name Attribute in GetReportName function.
''
'' Monica V K         13-Aug-2020       Added allow_pdf_flag, allow_excel_flag in in GetReportName function 
''                                      and modified GetReportFormat function query.
''
'' Padmanaban R       11-Aug-2023       Added member_id in GetRepParties().
''================================================================================================================================

Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsReportClaims
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    <WebMethod()>
    Public Function HelloWorld() As String
        Return "Hello World"
    End Function

    ''Kavikumar Added on 16-Jun-2016 for Networks
    <WebMethod(EnableSession:=True)>
    Public Function GetCBNetworks(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format(" WHERE ( n.pty_num LIKE '{0}' OR n.name LIKE '{0}') ", matchStr)
        End If



        '   If context("matchStr").ToString <> "" Then

        query = " SELECT " &
                         " n.pty_id " &
                         " , n.pty_num " &
                         " , n.name " &
                         " , n.fid_ssn " &
                  " FROM " &
                         " network_view    n  " &
                            EnterKeyCond

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_num").ToString()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Attributes("pty_num") = dtRow("pty_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        ' End If
        Return comboData
    End Function
    ''Kavikumar Added on 16-Jun-2016 for Parties
    <WebMethod(EnableSession:=True)>
    Public Function GetRepParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            whereCond = String.Format(" AND (p.fid_ssn LIKE '{0}' OR p.member_id LIKE '{0}' )", matchStr)
        Else
            whereCond = ""
        End If

        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                             " * " &
                    " FROM " &
                            " ( " &
                                " SELECT " &
                                        "   SUBSTR(pty_pkg.Get_Pty_Name(p.pty_id), 1, 30)     PartyName " &
                                        " , p.fid_ssn " &
                                        " , p.member_id " &
                                        " , p.name  " &
                                        " , p.first_name   " &
                                        " , p.gender " &
                                        " , TO_CHAR(p.birth_date,'MM-dd-yyyy')  birth_date " &
                                        " , p.marital_status   " &
                                        " , p.pty_id   " &
                                " FROM  " &
                                        " parties                  p  " &
                                " WHERE " &
                                        " EXISTS(SELECT 1 FROM group_insured gi WHERE gi.pty_id = p.pty_id) " &
                                        whereCond &
                                        " ORDER BY " &
                                                " p.fid_ssn ASC,  p.birth_date ASC " &
                            " ) " &
                    " WHERE " &
                                " rownum <= 50 "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                daParty.Fill(dtParty)
                For Each dtRow As DataRow In dtParty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("member_id").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("PartyName") = dtRow("PartyName").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("marital_status") = dtRow("marital_status").ToString()

                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    ''Kavikumar Added on 16-Jun-2016 for BenefitCodes
    <WebMethod(EnableSession:=True)>
    Public Function GetBenefitCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCond As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            WhereCond = String.Format("WHERE  ben_code like '{0}' ", matchStr)
        End If

        query = " SELECT " &
                         " ben_id " &
                         " , ben_code " &
                         " , description " &
                  " FROM " &
                         " benefit_codes  " &
                            WhereCond &
              " ORDER BY " &
                         " ben_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenefitCodes As New OracleDataAdapter(cmd)
        Dim dtBenefitCodes As New DataTable()

        Try

            con.Open()
            daBenefitCodes.Fill(dtBenefitCodes)
            For Each dtRow As DataRow In dtBenefitCodes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("ben_code").ToString()
                itemData.Value = dtRow("ben_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtBenefitCodes.Dispose()
            daBenefitCodes.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
    ''Kavikumar Added on 16-Jun-2016 for Ineligible Codea

    <WebMethod(EnableSession:=True)>
    Public Function GetIneligibleCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCond As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            WhereCond = String.Format("WHERE  Ine_code like '{0}' ", matchStr)
        End If

        query = " SELECT " &
                         " Ine_id " &
                         " , Ine_code " &
                         " , Ine_comment " &
                  " FROM " &
                         " ineligible_codes  " &
                            WhereCond &
              " ORDER BY " &
                         " Ine_code ASC"


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daIneligCodes As New OracleDataAdapter(cmd)
        Dim dtIneligCodes As New DataTable()

        Try

            con.Open()
            daIneligCodes.Fill(dtIneligCodes)
            For Each dtRow As DataRow In dtIneligCodes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("Ine_code").ToString()
                itemData.Value = dtRow("Ine_id").ToString()
                itemData.Attributes("Ine_comment") = dtRow("Ine_comment").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtIneligCodes.Dispose()
            daIneligCodes.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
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

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("grpUniversity").ToString = "Y" Then
            whereCond = "AND g.school_flag='Y'"
        ElseIf context("Corporate").ToString = "Y" Then
            whereCond = "AND g.corporate_flag='Y'"
        End If
        '' Added by Karthik on 29-Dec-15
        If context.ContainsKey("additionalWhere") Then
            If context("additionalWhere").ToString <> "" Then
                whereCond = whereCond + context("additionalWhere").ToString
            End If
        End If

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " g.grp_num || ' (' || g.name || ') '  grpName " &
                             " , g.grp_id " &
                             " , g.grp_num " &
                             " , g.name " &
                             " , g.aca_report_basis" &
                             " , g.mbi_grp_num" &
                      " FROM " &
                             " groups g " &
                     " WHERE " &
                            EnterKeyCond &
                              whereCond &
                  " ORDER BY " &
                             " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    '''Kavikumar Added on 16-Jun-2016 for get Plan Types
    <WebMethod(EnableSession:=True)>
    Public Function GetPlanTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCond As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            WhereCond = String.Format("WHERE  pt.pln_typ_code LIKE '{0}' ", matchStr)
        End If

        query = " SELECT " &
                         "  pt.pln_typ_id " &
                         " , pt.pln_typ_code " &
                         " , pt.description " &
                  " FROM " &
                         " plan_types pt  " &
                            WhereCond &
              " ORDER BY " &
                         " pt.pln_typ_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanTypes As New OracleDataAdapter(cmd)
        Dim dtPlanTypes As New DataTable()

        Try

            con.Open()
            daPlanTypes.Fill(dtPlanTypes)
            For Each dtRow As DataRow In dtPlanTypes.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pln_typ_code").ToString()
                itemData.Value = dtRow("pln_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPlanTypes.Dispose()
            daPlanTypes.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
    ''Kavikumar Added on 16-Jun-2016 for Get Place of services
    <WebMethod(EnableSession:=True)>
    Public Function GetPlaceofServices(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCond As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            WhereCond = String.Format("WHERE  pos_code LIKE '{0}' ", matchStr)
        End If

        query = " SELECT " &
                         " pos_id " &
                         " , pos_code " &
                         " , description " &
                  " FROM " &
                         " place_of_services  " &
                            WhereCond &
              " ORDER BY " &
                         " pos_code "



        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPOS As New OracleDataAdapter(cmd)
        Dim dtPOS As New DataTable()

        Try

            con.Open()
            daPOS.Fill(dtPOS)
            For Each dtRow As DataRow In dtPOS.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pos_code").ToString()
                itemData.Value = dtRow("pos_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPOS.Dispose()
            daPOS.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
    ''Kavikumar Added on 17-Jun-2016 for Get Place of services
    <WebMethod(EnableSession:=True)>
    Public Function GetAccurualLevel(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCond As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            WhereCond = String.Format("WHERE  Acc_lvl_code LIKE '{0}' ", matchStr)
        End If

        query = " SELECT " &
                         " Acc_lvl_id " &
                         " , Acc_lvl_code " &
                  " FROM " &
                         " Accrual_levels  " &
                            WhereCond &
              " ORDER BY " &
                         " Acc_lvl_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAccLvl As New OracleDataAdapter(cmd)
        Dim dtAccLVL As New DataTable()

        Try

            con.Open()
            daAccLvl.Fill(dtAccLVL)
            For Each dtRow As DataRow In dtAccLVL.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("Acc_lvl_code").ToString()
                itemData.Value = dtRow("Acc_lvl_id").ToString()
                itemData.Attributes("Acc_lvl_code") = dtRow("Acc_lvl_code").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtAccLVL.Dispose()
            daAccLvl.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
    ''Kavikumar Added on 17-Jun-2016 for Get Claim Form Types
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimFormTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim WhereCond As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            WhereCond = String.Format("WHERE  cft.frm_typ_code LIKE '{0}' ", matchStr)
        End If

        query = " SELECT " &
                         " cft.frm_typ_id " &
                         " , cft.frm_typ_code " &
                         " , cft.description " &
                  " FROM " &
                         " claim_form_types cft  " &
                            WhereCond


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPOS As New OracleDataAdapter(cmd)
        Dim dtPOS As New DataTable()

        Try

            con.Open()
            daPOS.Fill(dtPOS)
            For Each dtRow As DataRow In dtPOS.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("frm_typ_code").ToString()
                itemData.Value = dtRow("frm_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPOS.Dispose()
            daPOS.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function
    ''Kavikumar Added on 17-Jun-2016 for Get Procedure Codes
    <WebMethod(EnableSession:=True)>
    Public Function GetProccodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If



        If context("matchStr").ToString <> "" Then
            match = context("matchStr").ToString.ToUpper & "%"
            query = "SELECT " &
                        "  pc.prc_code " &
                        ", pc.description " &
                        ", pc.Prc_type " &
                        ", pc.Prc_id " &
          " FROM " &
                          " procedure_codes pc " &
                          " WHERE pc.prc_code  LIKE '" & match & "'" &
                          " OR pc.description LIKE '" & match & "'" &
               " ORDER BY " &
                             "pc.prc_code "


            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daPrcCode As New OracleDataAdapter(cmd)
            Dim dtPrcCode As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daPrcCode.Fill(dtPrcCode)

                If endOffset > dtPrcCode.Rows.Count Then
                    endOffset = dtPrcCode.Rows.Count
                End If

                If endOffset = dtPrcCode.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If
                For DataItem As Integer = itemOffset To endOffset - 1

                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dtPrcCode.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Value = dtPrcCode.Rows(DataItem)("Prc_id").ToString()
                    rcbItemData.Attributes.Add("prc_code", dtPrcCode.Rows(DataItem)("prc_code").ToString())
                    rcbItemData.Attributes.Add("description", dtPrcCode.Rows(DataItem)("description").ToString())
                    rcbItemData.Attributes.Add("Prc_type", dtPrcCode.Rows(DataItem)("Prc_type").ToString())
                    result.Add(rcbItemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPrcCode.Dispose()
                daPrcCode.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function
    ''Kavikumar Added on 22-Jun-2016 for validate ProviderSSN
    <WebMethod(EnableSession:=True)>
    Public Function GetProvierSSN(ByVal ProvidSSN As String) As String
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = ""
        Dim Query As String = ""
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Result = "ERROR" + "|" + "Session Expired"
            Return Result
        End If
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Query = " SELECT " &
                          " COUNT(*) " &
                    " FROM " &
                          " parties pty " &
                    " WHERE " &
                          " fid_ssn = '" & ProvidSSN & "'" &
                                " AND EXISTS( " &
                                                " SELECT " &
                                                            "  1 " &
                                                " FROM " &
                                                            " party_usages pu " &
                                                            " JOIN  party_types pt ON ( pt.pty_typ_id = pu.pty_typ_id) " &
                                                " WHERE " &
                                                            "  pu.pty_id = pty.pty_id " &
                                                            "  AND pt.pty_typ_code = 'PRO') "

            cmd = New OracleCommand(Query, con)
            Result = "SUCCESS" + "|" + cmd.ExecuteScalar().ToString
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString().Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    'Added by Saravanan Thangaraj for Telerik RadGrid Excel Caption changes
    <WebMethod(True)>
    Public Function RemoveTags(ByVal RadGridCaption As String) As String
        RadGridCaption = Regex.Replace(RadGridCaption, "&nbsp;", " ")
        RadGridCaption = Regex.Replace(RadGridCaption, "<.*?>", "")
        Return RadGridCaption
    End Function

    ''Kavikumar Added on 14-JuL-2016 for SetupSchedule -- Begin
    <WebMethod(EnableSession:=True)>
    Public Function GetRptFrequency(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim cmd As New OracleCommand
        Dim daRptFrq As New OracleDataAdapter
        Dim dtRptFrq As New DataTable


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("report_id").ToString <> "" Then
            query = " SELECT " &
                        " srf.sch_rpt_frq_id " &
                        " ,srf.frequency " &
                        " ,srf.description " &
                    " FROM " &
                        " sch_rpt_frequencies srf " &
                    " WHERE " &
                            " srf.sch_rpt_frq_id  " &
                                " IN ( " &
                                        " SELECT " &
                                                    " sch_rpt_frq_id  " &
                                        " FROM " &
                                                    " sch_rep_allowed_frequencies " &
                                        " WHERE " &
                                                    " report_id = " & context("report_id").ToString & ") "
            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                daRptFrq.SelectCommand = cmd
                daRptFrq.Fill(dtRptFrq)
                For Each dtRow As DataRow In dtRptFrq.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("frequency").ToString()
                    itemData.Value = dtRow("sch_rpt_frq_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("frequency") = dtRow("frequency").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtRptFrq.Dispose()
                daRptFrq.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetBankAccounts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim cmd As New OracleCommand
        Dim daBnkAcc As New OracleDataAdapter
        Dim dtBnkAcc As New DataTable

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("GrpNum").ToString <> "" Then
            query = " SELECT " &
                        " ba.bnk_acc_id " &
                        " ,ba.bnk_acc_code " &
                        " ,ba.description " &
                        " ,ba.bnk_acc_num " &
                    " FROM " &
                        " bank_accounts ba " &
                    " WHERE " &
                            " ba.bnk_acc_id IN (" &
                                                " SELECT " &
                                                         " distinct bnk_acc_id " &
                                                " FROM " &
                                                         " plan_claim_info pci " &
                                                         " , plans p" &
                                                         " , groups  g " &
                                                " WHERE  " &
                                                         "pci.pln_id = p.pln_id " &
                                                         " and g.grp_id = p.grp_id " &
                                                         " and g.grp_num = '" & context("GrpNum").ToString & "') " &
                  " ORDER BY " &
                                    " bnk_acc_code"
            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                daBnkAcc.SelectCommand = cmd
                daBnkAcc.Fill(dtBnkAcc)
                For Each dtRow As DataRow In dtBnkAcc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("bnk_acc_code").ToString()
                    itemData.Value = dtRow("bnk_acc_id").ToString()
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    itemData.Attributes("bnk_acc_num") = dtRow("bnk_acc_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBnkAcc.Dispose()
                daBnkAcc.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetReportFormat(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim cmd As New OracleCommand
        Dim daRepFormat As New OracleDataAdapter
        Dim dtRepFormat As New DataTable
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
            EnterKeyCond = String.Format(" AND rof.fmt_code LIKE '{0}' ", matchStr)
        End If

        '   If context("matchStr").ToString <> "" Then
        query = " SELECT " &
                    " rof.fmt_code " &
                    " ,rof.fmt_id " &
                    " ,rof.description " &
                " FROM " &
                    " report_output_formats rof " &
                " WHERE " &
                    " ( " &
                        " ( '" & context("allow_pdf_flag") & "' = 'Y' AND rof.fmt_code = 'PDF' " & " ) " &
                        " OR " &
                        " ( '" & context("allow_excel_flag") & "' = 'Y' AND rof.fmt_code = 'XLS' " & " ) " &
                    " ) " &
                    EnterKeyCond

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daRepFormat.SelectCommand = cmd
            daRepFormat.Fill(dtRepFormat)
            For Each dtRow As DataRow In dtRepFormat.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("fmt_code").ToString()
                itemData.Value = dtRow("fmt_id").ToString()
                itemData.Attributes("fmt_code") = dtRow("fmt_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtRepFormat.Dispose()
            daRepFormat.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        'End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetReportName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim cmd As New OracleCommand
        Dim daSchReport As New OracleDataAdapter
        Dim dtSchReport As New DataTable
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
            EnterKeyCond = String.Format(" WHERE  sr.report_code LIKE '{0}' OR sr.report_name LIKE '{0}' ", matchStr)
        End If


        '   If context("matchStr").ToString <> "" Then
        query = " SELECT " &
                    " sr.report_id " &
                    " ,sr.report_code " &
                    " ,sr.report_name " &
                    " ,sr.failure_message " &
                    " ,sr.failure_email_to " &
                    " ,sr.trdx_report_name " &
                    " ,sr.allow_pdf_flag " &
                    " ,sr.allow_excel_flag " &
                " FROM " &
                    " scheduled_reports sr " &
                    EnterKeyCond

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daSchReport.SelectCommand = cmd
            daSchReport.Fill(dtSchReport)
            For Each dtRow As DataRow In dtSchReport.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("report_code").ToString()
                itemData.Value = dtRow("report_id").ToString()
                itemData.Attributes("report_code") = dtRow("report_code").ToString()
                itemData.Attributes("report_name") = dtRow("report_name").ToString()
                itemData.Attributes("failure_message") = dtRow("failure_message").ToString()
                itemData.Attributes("failure_email_to") = dtRow("failure_email_to").ToString()
                itemData.Attributes("trdx_report_name") = dtRow("trdx_report_name").ToString()
                itemData.Attributes("allow_pdf_flag") = dtRow("allow_pdf_flag").ToString
                itemData.Attributes("allow_excel_flag") = dtRow("allow_excel_flag").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtSchReport.Dispose()
            daSchReport.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        '   End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetReportDestType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim cmd As New OracleCommand
        Dim daRepDestType As New OracleDataAdapter
        Dim dtRepDestType As New DataTable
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
            EnterKeyCond = String.Format(" WHERE  rdt.Description LIKE '{0}' ", matchStr)
        End If



        query = " SELECT " &
                    " rdt.Des_id " &
                    " ,rdt.Description " &
                " FROM " &
                    " report_destination_types rdt " &
                    EnterKeyCond

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daRepDestType.SelectCommand = cmd
            daRepDestType.Fill(dtRepDestType)
            For Each dtRow As DataRow In dtRepDestType.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("Description").ToString()
                itemData.Value = dtRow("Des_id").ToString()
                itemData.Attributes("Description") = dtRow("Description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtRepDestType.Dispose()
            daRepDestType.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetGroupName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim itemData As RadComboBoxItemData

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim comboData As New RadComboBoxData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim cmd As New OracleCommand
        Dim daRepDestType As New OracleDataAdapter
        Dim dtRepDestType As New DataTable
        Dim matchStr As String = ""
        Dim grpid As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            If context("matchStr").ToString.Substring(0, 1) <> "%" Then
                If context("matchStr").ToString.Substring(context("matchStr").ToString.Length - 1) <> "%" Then
                    matchStr = context("matchStr").ToString.ToUpper & "%"
                Else
                    matchStr = context("matchStr").ToString.ToUpper
                End If
            End If
            EnterKeyCond = String.Format(" WHERE g.grp_num LIKE '{0}' ", matchStr)
        End If

        If context("matchStr").ToString <> "" Then
            If context("matchStr").ToString.Substring(0, 1) <> "%" Then
                query = " SELECT " &
                            " cci.con_con_id " &
                            " , ci.info " &
                            " , cit.inf_typ_code " &
                            " , p.first_name " &
                            " , p.fid_ssn " &
                            " , p.name " &
                            " , rl.rep_loc_code " &
                            " , rl.Description  RepDesc" &
                            " , g.grp_num " &
                            " , g.grp_id " &
                            " , g.name GrpName " &
                            " , ct.con_typ_code " &
                            " , p.name || decode(p.first_name, null, ' ', ',  ' )|| p.first_name    FullName" &
                            " , c.effective_date " &
                            " , c.termination_date " &
                        " FROM " &
                            " contact_contact_info                     cci " &
                            " JOIN contact_info                         ci   ON (ci.con_inf_id = cci.con_inf_id) " &
                            " JOIN contact_info_types                   cit  ON (cit.inf_typ_id = ci.inf_typ_id) " &
                            " JOIN Parties                              p    ON (p.pty_id = ci.pty_id) " &
                            " JOIN Contacts                             c    ON (c.con_id = cci.con_id) " &
                            " JOIN contact_types                        ct   ON (c.con_typ_id = ct.con_typ_id) " &
                            "  LEFT JOIN ( " &
                                        " reporting_locations                        rl  " &
                                        "  JOIN Groups                      g    ON (g.grp_id = rl.grp_id)   " &
                            "  )   ON (rl.rep_loc_id = c.rep_loc_id) " &
                            EnterKeyCond &
                            " AND SYSDATE BETWEEN c.effective_date AND NVL (c.termination_date, SYSDATE) " &
                " ORDER BY " &
                            " g.grp_num " &
                            " , rl.rep_loc_code "

                Try
                    con.Open()
                    cmd = New OracleCommand(query, con)
                    daRepDestType.SelectCommand = cmd
                    daRepDestType.Fill(dtRepDestType)
                    For Each dtRow As DataRow In dtRepDestType.Rows
                        itemData = New RadComboBoxItemData()
                        itemData.Text = dtRow("grp_num").ToString()
                        itemData.Value = dtRow("con_con_id").ToString()
                        itemData.Attributes("con_con_id") = dtRow("con_con_id").ToString()
                        itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                        itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                        itemData.Attributes("GrpName") = dtRow("GrpName").ToString()
                        itemData.Attributes("RepDesc") = dtRow("RepDesc").ToString()
                        itemData.Attributes("info") = dtRow("info").ToString()
                        itemData.Attributes("inf_typ_code") = dtRow("inf_typ_code").ToString()
                        itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                        itemData.Attributes("FullName") = dtRow("FullName").ToString()
                        itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                        itemData.Attributes("con_typ_code") = dtRow("con_typ_code").ToString()
                        itemData.Attributes("effective_date") = Format(Convert.ToDateTime(dtRow("effective_date")), "MM-dd-yyyy")
                        If dtRow("termination_date").ToString() <> "" Then
                            itemData.Attributes("termination_date") = Format(Convert.ToDateTime(dtRow("termination_date")), "MM-dd-yyyy")
                        Else
                            itemData.Attributes("termination_date") = ""
                        End If
                        result.Add(itemData)
                    Next
                    comboData.Items = result.ToArray()
                Catch ex As Exception
                    itemData = New RadComboBoxItemData
                    itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                    itemData.Text = "Error"
                    itemData.Value = "0"
                    result.Add(itemData)
                    comboData.Items = result.ToArray()
                Finally
                    dtRepDestType.Dispose()
                    daRepDestType.Dispose()
                    con.Close()
                    cmd.Dispose()
                End Try
            End If
        End If
        Return comboData
    End Function

    ''Kavikumar Added on 14-JuL-2016 for SetupSchedule -- End

End Class