'=====================================================================================
'' Purpose : To get PM/Immu Admin Code

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi        20-Mar-2015            Initial

'' Vijayalakshmi        19-Jun-2015           Added GetEraReceipts

'' Vigneshwari          01-May-2015            Added GetProccodes.
''
'' Balkis               23-Apr-2015            Added GetChkNumAmt, GetStudentName.     
''
'' Balkis               05-May-2015            Added GetAllocationCodes, GetAllocType, ManageAllocCodes, GetAllocationCodeList.
''
'' Balkis               04-Jun-2015            Added PostReceipt.
''
'' Balkis               05-Jun-2015            Added GetJournalList.
''
'' Balkis               16-Jul-2015            Added ManageAllocCodesInRevClm.
''
'' Balkis               11-Aug-2015            Added CheckCarrier.
''
'' Prasanna             21-Aug-2015            Added GetContracts and GetGroupsWithHC. 
''
'' Balkis               21-Aug-2015            Modified GetAllocationCodeList and CheckCarrier.
''
'' Vigneshwari          25-Aug-2015            Added GetGrpwithHealthCenter.
''
'' Vigneshwari          24-Sep-2015            Added GetSubscriberDetails

'' Yogesh               20-Oct-2015            Added where condition in view
''
'' Prasanna             29-Oct-2015              CheckCarrier Query Modified
''
'' Balkis               06-Nov-2015             Added grp_id as additional parameter in get_carrier_name() function used in CheckCarrier.
''
'' Vijayalakshmi        19-Nov-2015             Added grp_id column directly in GetEraReceipts query and checked status condition
''
'' Balkis               19-Nov-2015             Added GetReaCodeDesc.
''
'' Yogesh               25-Nov-2015             Added address_1, address_2, addr_state, city, zip, emcid columns in GetSoftCareCarrier function.
''
'' Vijayalakshmi        26-Nov-2015             Added GetERADelink() and Added EdiEraID as additional parameter in GetEraReceipts()
''
'' Vigneshwari          07-Dec-2015             Removed hc.display_flag = 'Y' in GetGrpwithHealthCenter and GetGroupsWithHC function
''
'' Balkis               09-Dec-2015             Added GetExcAmtList(), Add memo column in GetAllocationCodeList() and GetJournalList().
''
'' Balkis               13-Jan-2016             Modified query in GetJournalList function.
''
'' Balkis               19-Jan-2016             Added P_AMD_CLM_HDR_ID and P_CLM_PAYER_CTRL_NUM parameters in PM_INV_PKG.MNG_CLM_ALLOCATIONS procedure.
''
''Vijayalakshmi         10-Feb-2016             PayerId type changed from Int32 to String
''
'' Balkis               24-Feb-2016             Call "PM_AR_PKG.MNG_AR_CLAIM" procedure in ManageAllocCodes and ManageAllocCodesInRevClm Webmethods.
''
'' Kavikumar            03-Mar-2016             Add GetVWAttachments for View Attachments User Control

'' Yogesh               24-Mar-2016             Modified the Query in GetJournalList Function.
''
'' Balkis               13-Apr-2016             Modified query in GetChkNumAmt and GetExcAmtList function.
''
'' Santhi               20-Apr-2016             Added Reclaim function
''
'' Balkis               29-Apr-2016             Add GetERAJournalList - to show journal in post ERA tab.
''
'' Prasanna             25-May-2016             Added GetStudentInfo() and UpdateStudentInfo() functions for ucPMStudent usercontrol.
''
'' Jaiyanthi            19-Jul-2016             In GetSubscriberDetails Added _gender to get gender Column in Insurance Info
''
'' Balkis               12-Sep-2016             Added GetCarrierInsuranceInfo()  to show Carrier Info.
''
'' Balkis               12-Oct-2016             Added GetVOIHistory() and BindEDIRejReasons() - To show eligibility history and rejected reasons.
''
'' Nandhinidevi         07-Nov-2016             Added id_payer as one of the attribute in GetSoftCareCarrier web method.
''
'' Vignesh Babu.S.S     07-Dec-2016             To Get Record based on Page index value in GetReceipts web Method
''
'' Karthik              11-Nov-2017             Formatted number in GetChkNumAmt Method.
''
'' Karthik              14-Nov-2017             Reverted changes in GetChkNumAmt and added GetCheckNumAmt method
''
'' Priyanka C.S.        06-Apr-2018             Added acc_mgr_org_usr_id,username column in GetGroupsWithHC
''
'' Madhumitha M         11-Dec-2019             Added P_ADS_PRE_AUTH_CALL_RESP_ID in GetVWAttachments For Exposing PreAuth History.
''
'' KKSri                25-Mar-2020             Change datatype from 'varchar' to char for oracleparameters with OUTPUT
'' , Poorna K
''
''Ashok, Poorna         19-Jul-2021             Added new functions for KAMS
''
'' Arun Pandian. S      22-Sep-2021             Added a new column HCCode in GetGroupsWithHC()
''
'' Nandini R            25-May-2023             Added P_PROVIDER_CONTEXT, P_BANK_CONTEXT in GetVWAttachments() for EFT.
'==========================================================================================================================

Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsPMSystem
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    ''Added By Vijayalakshmi on 19-Mar-2015

    <WebMethod(EnableSession:=True)>
    Public Function GetImmuAdmin(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            query = "SELECT " &
                        "pc.prc_code " &
                        " ,pc.description " &
          " FROM " &
                          " procedure_codes pc " &
          " WHERE " &
                        "NOT EXISTS " &
                " ( " &
                        "SELECT " &
                                "1 " &
                        " FROM " &
                            " pm_immu_procedures pip " &
                        "WHERE " &
                            "pip.prc_code = pc.prc_code" &
                           If(context("mode") = "Edit", " AND pip.prc_code <> '" & context("match") & "'", "") &
                " ) " &
                              " AND pc.prc_code  LIKE '" & match & "'" &
                              " OR pc.description LIKE '" & match & "'" &
               " ORDER BY " &
                             "pc.prc_code "


            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daImmu As New OracleDataAdapter(cmd)
            Dim dtImmu As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daImmu.Fill(dtImmu)

                If endOffset > dtImmu.Rows.Count Then
                    endOffset = dtImmu.Rows.Count
                End If

                If endOffset = dtImmu.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If


                For DataItem As Integer = itemOffset To endOffset - 1

                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dtImmu.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Value = dtImmu.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Attributes.Add("prc_code", dtImmu.Rows(DataItem)("prc_code").ToString())
                    rcbItemData.Attributes.Add("description", dtImmu.Rows(DataItem)("description").ToString())
                    result.Add(rcbItemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtImmu.Dispose()
                daImmu.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetCarrierName(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match") <> "" Then
            match = "%" & context("match").ToString.ToUpper & "%"
            wherecond = String.Format(" AND vaic.grp_id = " & context("GrpID") &
                    " AND (UPPER(vaic.carrier_name) LIKE '{0}' OR UPPER(vaic.address_1) LIKE '{0}' OR UPPER(vaic.payer_id) LIKE '{0}') ", match)

        End If


        If wherecond <> "" Then

            query = " SELECT " &
                                                            "   vaic.ins_car_id                                                              ins_car_id " &
                                                            " , vaic.amd_ext_car_look_id                                                     amd_ext_car_look_id " &
                                                            " , vaic.carrier_name                                                            carrier_name " &
                                                            " , vaic.address_1                                                               address_1 " &
                                                            " , vaic.address_2                                                               address_2   " &
                                                            " , vaic.city                                                                    city   " &
                                                            " , vaic.state                                                                   state   " &
                                                            " , vaic.zip                                                                     zip " &
                                                            " , vaic.pm_ins_car_id                                                           pm_ins_car_id " &
                                                            " , vaic.amd_car_id                                                             amd_car_id " &
                                                            " , vaic.amd_car_code                                                           amd_car_code " &
                                                            " , vaic.payer_id                                                               payer_id " &
                                                    " FROM " &
                                                        "  vw_amd_insurance_carriers     vaic " &
                                                    " WHERE " &
                                                            "(vaic.ins_car_id IS NOT NULL or vaic.pm_ins_car_id IS NOT NULL) " &
                                                           wherecond



            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()

            Try

                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daCarrier.Fill(dtCarrier)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("carrier_name").ToString()
                    itemData.Value = dtRow("ins_car_id").ToString()
                    If dtRow("ins_car_id").ToString() <> "" Then
                        itemData.Value = dtRow("ins_car_id").ToString()
                    Else
                        itemData.Value = dtRow("pm_ins_car_id").ToString()
                    End If
                    itemData.Attributes("address_1") = dtRow("address_1").ToString()
                    itemData.Attributes("address_2") = dtRow("address_2").ToString()
                    itemData.Attributes("city") = dtRow("city").ToString()
                    itemData.Attributes("state") = dtRow("state").ToString()
                    itemData.Attributes("zip") = dtRow("zip").ToString()
                    itemData.Attributes("carrier_name") = dtRow("carrier_name").ToString()
                    itemData.Attributes("ins_car_id") = dtRow("ins_car_id").ToString()
                    itemData.Attributes("pm_ins_car_id") = dtRow("pm_ins_car_id").ToString()
                    itemData.Attributes("amd_car_id") = dtRow("amd_car_id").ToString()
                    itemData.Attributes("amd_car_code") = dtRow("amd_car_code").ToString()
                    itemData.Attributes("payer_id") = dtRow("payer_id").ToString()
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
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetReceipts(ByVal sortExpression As String, ByVal filterExpression As String, ByVal mode As String, ByVal ReceiptQuery As String, ByVal pageIndex As String) As System.Collections.Generic.IList(Of Receipts)
        Dim conStud As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdStud As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Dim cmd As New OracleCommand
        Dim daRecp As New OracleDataAdapter
        Dim dtRecp As New DataTable()
        'Dim dsRecp As New DataSet()
        Dim RecpList As New System.Collections.Generic.List(Of Receipts)
        Dim recp As New Receipts
        Dim query As String = String.Empty
        Dim table As String = String.Empty

        Dim fromRecNo, toRecNo As Integer

        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression
        End If

        '' Added By Vignesh Babu.S.S on 12-07-2016
        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " BatchDate DESC", sortExpression)
        Try
            If ReceiptQuery = "Yes" Then

                If mode = "Claim" Then

                    '' Modified By Vignesh Babu.S.S on 12-07-2016
                    query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                            "SELECT " &
                                    "pm_rec_bch_id		BatchID" &
                                    " , pm_rec_bch_date	 BatchDate" &
                                    " , description		Description" &
                                         " , status		Status " &
                         " FROM " &
                                " PM_RECEIPT_BATCHES" &
                                    filterExpression.ToUpper() &
                                " )  q  " &
                                      "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo & " ORDER BY rnum")

                ElseIf mode = "Invoice" Then

                    '' Modified By Vignesh Babu.S.S on 12-07-2016
                    query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                            "SELECT " &
                                "pm_inv_rec_bch_id	BatchID" &
                                " , batch_date		BatchDate" &
                                " , description		Description" &
                                 " , ''			Status " &
                        " FROM " &
                                    "PM_INV_REC_BATCHES" &
                                     filterExpression.ToUpper() &
                                     " )  q  " &
                                      "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo & " ORDER BY rnum")


                End If

            ElseIf ReceiptQuery = "No" Then

                If mode = "Claim" Then

                    '' Modified By Vignesh Babu.S.S on 12-07-2016
                    query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                        "SELECT " &
                                                  "pm_rec_bch_id		BatchID" &
                                                  " , pm_rec_bch_date	 BatchDate" &
                                                  " , description		Description" &
                                                  " , status		Status " &
                                       " FROM " &
                                               " PM_RECEIPT_BATCHES " &
                                                 filterExpression.ToUpper() &
                                                  " )  q  " &
                                                "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo & " ORDER BY rnum")


                ElseIf mode = "Invoice" Then

                    '' Modified By Vignesh Babu.S.S on 12-07-2016
                    query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                "SELECT " &
                                "pm_inv_rec_bch_id	BatchID" &
                                " , batch_date		BatchDate" &
                                " , description		Description" &
                                 " , ''			Status " &
                        " FROM " &
                                    "PM_INV_REC_BATCHES" &
                                     " )  q  " &
                                                "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo & " ORDER BY rnum")
                End If
            End If


            cmd = New OracleCommand(query, con)
            daRecp.SelectCommand = cmd
            con.Open()
            daRecp.Fill(dtRecp)


            For Each drRecp As DataRow In dtRecp.Rows
                recp = New Receipts
                recp.BatchID = drRecp("BatchID").ToString

                If drRecp("BatchDate").ToString <> "" Then
                    recp.BatchDate = Format(drRecp("BatchDate"), "MM-dd-yyyy")
                End If

                recp.DESCRIPTION = drRecp("Description").ToString
                recp.STATUS = drRecp("Status").ToString
                '' Added By Vignesh Babu.S.S on 12-07-2016
                recp.RowCount = drRecp("rows_count").ToString
                recp.ErrMsg = "SUCCESS"
                RecpList.Add(recp)
            Next
        Catch ex As Exception
            recp = New Receipts
            recp.ErrMsg = "Problem in retrieving Receipt List. Please contact Administrator"
            RecpList.Add(recp)
        Finally
            dtRecp.Clear()
            daRecp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RecpList

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetEraReceipts(ByVal sortExpression As String, ByVal filterExpression As String, ByVal ImaGrpID As String, ByVal edi_era_id As String, ByVal ImaAmount As String, ByVal EraQuery As String) As System.Collections.Generic.IList(Of ImagingEra)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim daEra As New OracleDataAdapter
        Dim dtEra As New DataTable()
        Dim EraList As New System.Collections.Generic.List(Of ImagingEra)
        Dim Era As New ImagingEra
        Dim query As String = String.Empty
        Dim table As String = String.Empty

        filterExpression = "" & filterExpression

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " EraDate DESC", sortExpression)
        Try
            If edi_era_id = "" Then
                If EraQuery = "Yes" Then

                    query = "SELECT " &
                                    " ee.EDI_ERA_ID             EraID " &
                                    " ,ee.PM_REC_ID             PmRecID " &
                                    " , ee.CHECK_DATE           EraDate " &
                                    " , ee.PAYER_ID             PayerID " &
                                    " , ee.PAYER_NAME           PayerName " &
                                    " , ee.TOTAL_PAYMENT_AMT    Amount " &
                                    " , ee.CHECK_NUMBER         DocNumber " &
                       " FROM " &
                                    " edi_eras ee " &
                      " WHERE " &
                                        " ee.grp_id = " & ImaGrpID &
                                        " AND ee.pm_rec_id IS NULL " &
                                    " AND " &
                                         "ee.status = 'MATCHED' " &
                                                             filterExpression.ToUpper() &
                                                                sortExpression
                ElseIf EraQuery = "No" Then

                    query = "SELECT " &
                                    " ee.EDI_ERA_ID             EraID " &
                                    " ,ee.PM_REC_ID             PmRecID " &
                                    " , ee.CHECK_DATE           EraDate " &
                                    " , ee.PAYER_ID             PayerID " &
                                    " , ee.PAYER_NAME           PayerName " &
                                    " , ee.TOTAL_PAYMENT_AMT    Amount " &
                                    " , ee.CHECK_NUMBER         DocNumber " &
                       " FROM " &
                                    " edi_eras ee " &
                       " WHERE " &
                                        " ee.grp_id = " & ImaGrpID &
                                         " AND ee.pm_rec_id IS NULL " &
                                    " AND " &
                                        "ee.status = 'MATCHED' " &
                                    " AND ee.total_payment_amt = " & ImaAmount &
                                        " ORDER BY " &
                                                        " ee.CHECK_DATE Desc "

                End If
            Else
                query = "SELECT " &
                                    " ee.EDI_ERA_ID             EraID " &
                                    " ,ee.PM_REC_ID             PmRecID " &
                                    " , ee.CHECK_DATE           EraDate " &
                                    " , ee.PAYER_ID             PayerID " &
                                    " , ee.PAYER_NAME           PayerName " &
                                    " , ee.TOTAL_PAYMENT_AMT    Amount " &
                                    " , ee.CHECK_NUMBER         DocNumber " &
                       " FROM " &
                                    " edi_eras ee " &
                       " WHERE " &
                                   " ee.edi_era_id = " & edi_era_id
            End If
            cmd = New OracleCommand(query, con)
            daEra.SelectCommand = cmd
            con.Open()
            daEra.Fill(dtEra)

            For Each drEra As DataRow In dtEra.Rows
                Era = New ImagingEra
                Era.EraID = drEra("EraID").ToString
                Era.PayerID = drEra("PayerID").ToString
                Era.PayerName = drEra("PayerName").ToString
                Era.Amount = String.Format("{0:n}", drEra("Amount"))
                Era.DocNumber = drEra("DocNumber").ToString
                Era.ErrMsg = "SUCCESS"
                EraList.Add(Era)
            Next
        Catch ex As Exception
            Era = New ImagingEra
            Era.ErrMsg = "Problem in retrieving Era List.Please contact Administrator"
            EraList.Add(Era)
        Finally
            dtEra.Clear()
            daEra.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return EraList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)

        'If HttpContext.Current.Session("UserName") Is Nothing Then
        '    itemData = New RadComboBoxItemData()
        '    itemData.Text = "Session Expired"
        '    itemData.Value = "0"
        '    result.Add(itemData)
        '    comboData.Items = result.ToArray()
        '    Return comboData
        'End If

        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            whereCond = " ( g.grp_num LIKE '" & matchStr & "'" &
                                    " OR g.name LIKE '" & matchStr & "' )" &
                        "AND " &
                                    " EXISTS " &
                                    " (" &
                                    "SELECT " &
                                            "1 " &
                                    "FROM " &
                                           " group_amd_billing_info ga " &
                                    "WHERE " &
                                        " g.grp_id = ga.grp_id " &
                                    "AND " &
                                        " (ga.ads_billing_method <>  'NONE' " &
                                    " OR" &
                                        " ga.medical_billing_method <> 'NONE' " &
                                    " OR " &
                                        "ga.counsel_billing_method <> 'NONE' )" &
                                    ")"

        End If

        If whereCond <> "" Then

            query = " SELECT " &
                            " g.grp_num || ' (' || g.name || ') '  grpName " &
                            " , g.grp_id " &
                            " , g.grp_num " &
                            " , g.name " &
                            " , gabi.bill_through_amd_flag " &
                " FROM " &
                            " groups g " &
                            " JOIN group_amd_billing_info  gabi ON (g.grp_id=gabi.grp_id)" &
                " WHERE " &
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
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("bill_through_amd_flag") = dtRow("bill_through_amd_flag").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetERADelink(ByVal ImagEdiERAID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim l_msg As OracleParameter
        Try

            Dim query As String = " DECLARE " &
                                             " l_posted_amt	NUMBER ; " &
                                    " BEGIN " &
                                             " /* Check whether the receipt associated with this ERA is posted or not */ " &
                                             " SELECT " &
                                                    " NVL(SUM(arcd.amount), 0) " &
                                             " INTO " &
                                                    " l_posted_amt " &
                                             " FROM " &
                                                    " edi_eras ee " &
                                                    " JOIN amd_receipt_claim_details arcd ON ( arcd.pm_rec_id = ee.pm_rec_id ) " &
                                             " WHERE " &
                                                    " ee.edi_era_id = :P_EDI_ERA_ID " &
                                                    " AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF') ; " &
                                            " " &
                                            " IF l_posted_amt = 0 THEN " &
                                                    " UPDATE edi_eras SET pm_rec_id = NULL WHERE edi_era_id = :P_EDI_ERA_ID ;  " &
                                            " ELSE " &
                                                    " :P_MESSAGE := 'Claims are posted with this ERA. Please revert all posted transactions.' ; " &
                                                    " RETURN ; " &
                                            " END IF ; " &
                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := SQLERRM ; " &
                                        " ROLLBACK ; " &
                                    " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_EDI_ERA_ID", OracleType.Number, 10).Value = Convert.ToInt16(ImagEdiERAID)

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)      ' kksri modified on 3/25/2020   250 to 500
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            con.Close()
            result = l_msg.Value
        Catch ex As Exception
            result = "ERROR |" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Dispose()
        End Try
        Return result
    End Function

    ''Added By Vijayalakshmi -End

    ''Added By Vigneshwari on 14-May-2015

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



        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            query = "SELECT " &
                        "  pc.prc_code " &
                        ", pc.description " &
          " FROM " &
                          " procedure_codes pc " &
                          " WHERE pc.prc_code  LIKE '" & match & "'" &
                          " OR pc.description LIKE '" & match & "'" &
               " ORDER BY " &
                             "pc.prc_code "


            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daImmu As New OracleDataAdapter(cmd)
            Dim dtImmu As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daImmu.Fill(dtImmu)

                If endOffset > dtImmu.Rows.Count Then
                    endOffset = dtImmu.Rows.Count
                End If

                If endOffset = dtImmu.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If
                For DataItem As Integer = itemOffset To endOffset - 1

                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dtImmu.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Value = dtImmu.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Attributes.Add("prc_code", dtImmu.Rows(DataItem)("prc_code").ToString())
                    rcbItemData.Attributes.Add("description", dtImmu.Rows(DataItem)("description").ToString())
                    result.Add(rcbItemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtImmu.Dispose()
                daImmu.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetProcGroupCount(ByVal PrimaryID As String, ByVal ContextGrid As String) As String
        Dim l_Count As String = ""
        If ContextGrid = "ProcedureGroup" Or ContextGrid = "ProcGroupRanges" Then


            Dim ConProcGroup As OracleConnection
            Dim CmdProcGroup As New OracleCommand
            Dim l_ConnStr As New ConnString

            ConProcGroup = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Try
                Dim l_ProcGroupExist As String = " SELECT " &
                                                       " COUNT(*) " &
                                                " FROM " &
                                                        " pm_proc_groups ppg " &
                                                        " JOIN pm_revenue_shares           prs       ON ( prs.pm_proc_group_id = ppg.pm_proc_group_id )" &
                                                        " JOIN pm_monthly_rev_shares       pmrs      ON ( pmrs.pm_rev_share_id = prs.pm_rev_share_id )" &
                                                "  WHERE " &
                                                        " ppg.pm_proc_group_id = " & PrimaryID



                ConProcGroup.Open()
                CmdProcGroup = New OracleCommand(l_ProcGroupExist, ConProcGroup)
                l_Count = CmdProcGroup.ExecuteScalar().ToString

            Catch ex As Exception
                l_Count = "Error"
            Finally
                CmdProcGroup.Dispose()
                ConProcGroup.Close()
            End Try
        End If


        If ContextGrid = "RevenueShare" Then
            Dim ConRevShare As OracleConnection
            Dim CmdRevShare As New OracleCommand
            Dim l_ConnStr As New ConnString

            ConRevShare = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Try
                Dim l_RevShareExist As String = " SELECT " &
                                                       " COUNT(*) " &
                                                " FROM " &
                                                        " pm_monthly_rev_shares	pmrs " &
                                                "  WHERE " &
                                                        " pmrs.pm_rev_share_id = " & PrimaryID



                ConRevShare.Open()
                CmdRevShare = New OracleCommand(l_RevShareExist, ConRevShare)
                l_Count = CmdRevShare.ExecuteScalar().ToString

            Catch ex As Exception
                l_Count = "Error"
            Finally
                CmdRevShare.Dispose()
                ConRevShare.Close()
            End Try
        End If


        If ContextGrid = "Contract" Then
            Dim ConContract As OracleConnection
            Dim CmdContract As New OracleCommand
            Dim l_ConnStr As New ConnString

            ConContract = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Try

                Dim l_ContractExist As String = " SELECT " &
                                                     " COUNT(*) " &
                                              " FROM " &
                                                      " pm_proc_groups ppg " &
                                                      " JOIN pm_revenue_shares           prs       ON ( prs.pm_proc_group_id = ppg.pm_proc_group_id )" &
                                                      " JOIN pm_monthly_rev_shares       pmrs      ON ( pmrs.pm_rev_share_id = prs.pm_rev_share_id )" &
                                              "  WHERE " &
                                                      " ppg.pm_contract_id = " & PrimaryID



                ConContract.Open()
                CmdContract = New OracleCommand(l_ContractExist, ConContract)
                l_Count = CmdContract.ExecuteScalar().ToString

            Catch ex As Exception
                l_Count = "Error"
            Finally
                CmdContract.Dispose()
                ConContract.Close()
            End Try
        End If


        If ContextGrid = "MiscCharge" Then
            Dim ConMiscCharge As OracleConnection
            Dim CmdMiscCharge As New OracleCommand
            Dim l_ConnStr As New ConnString

            ConMiscCharge = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Try

                Dim l_MiscExist As String = " SELECT " &
                                                     " COUNT(*) " &
                                              " FROM " &
                                                      " pm_invoice_details pid" &
                                              "  WHERE " &
                                                      " pid.pm_hc_misc_charge_id = " & PrimaryID



                ConMiscCharge.Open()
                CmdMiscCharge = New OracleCommand(l_MiscExist, ConMiscCharge)
                l_Count = CmdMiscCharge.ExecuteScalar().ToString

            Catch ex As Exception
                l_Count = "Error"
            Finally
                CmdMiscCharge.Dispose()
                ConMiscCharge.Close()
            End Try
        End If

        Return l_Count
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetSoftCareCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If



        If context("match") <> "" Then
            match = context("match").ToString.ToUpper & "%"
            wherecond = " where ( UPPER(pm.vivature_payer_desc ) LIKE '" & match & "' " &
                           " OR UPPER(pm.emcid) LIKE '" & match & "' " &
                            " OR UPPER(pm.address_1) LIKE '" & match & "' ) "

        End If


        If wherecond <> "" Then

            query = " SELECT " &
                                   " pm.vivature_payer_desc      " &
                                   " , pm.pm_ins_car_id   " &
                                    " , pm.addr_state " &
                                  " , pm.address_1 " &
                                 " , pm.address_2 " &
                                " , pm.city " &
                                " , pm.zip " &
                                " , pm.emcid " &
                                " , pm.id_payer " &
                       " FROM " &
                                   " pm_insurance_carriers  pm " &
                                    wherecond




            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()

            Try

                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daCarrier.Fill(dtCarrier)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("vivature_payer_desc").ToString()
                    itemData.Value = dtRow("pm_ins_car_id").ToString()
                    itemData.Attributes("addr_state") = dtRow("addr_state").ToString()
                    itemData.Attributes("address_1") = dtRow("address_1").ToString()
                    itemData.Attributes("address_2") = dtRow("address_2").ToString()
                    itemData.Attributes("city") = dtRow("city").ToString()
                    itemData.Attributes("zip") = dtRow("zip").ToString()
                    itemData.Attributes("emcid") = dtRow("emcid").ToString()
                    itemData.Attributes("pm_ins_car_id") = dtRow("pm_ins_car_id").ToString()
                    itemData.Attributes("id_payer") = dtRow("id_payer").ToString()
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
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetGrpwithHealthCenter(ByVal sortExpressions As String, ByVal filterExpressions As String) As System.Collections.Generic.IList(Of GroupHealthCenter)
        Dim conGrp As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Dim cmdGrp As New OracleCommand
        Dim daGrp As New OracleDataAdapter
        Dim dsGrp As New DataSet()
        Dim GroupList As New System.Collections.Generic.List(Of GroupHealthCenter)
        Dim GroupHealthCenter As New GroupHealthCenter
        Dim query As String = String.Empty
        Dim l_sortExpressions As String
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""


        l_filterExpression = " AND " + filterExpressions



        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY GrpNum,HealthCenter"
        End If

        Try
            conGrp.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                                 "SELECT" &
                                                                                                    " g.grp_num           GrpNum " &
                                                                                                    ", g.name             Name " &
                                                                                                    ", g.grp_id           GrpID " &
                                                                                                    ", g.tax_id           TaxID " &
                                                                                                    ", g.aca_report_basis AcaReportBasis" &
                                                                                                    ", hc.hc_name       HealthCenter    " &
                                                                                                    " , hc.hc_id      HCID" &
                                                                                " FROM " &
                                                                                                    " groups g " &
                                                                                                    " join health_centers hc on (hc.grp_id=g.grp_id)  " &
                                                                                                    " WHERE  g.school_flag='Y'" &
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper.Replace("[", "").Replace("]", "") &
                                                    " ) "

            cmdGrp = New OracleCommand(query, conGrp)
            daGrp.SelectCommand = cmdGrp
            daGrp.Fill(dsGrp)

            For Each drGrp As DataRow In dsGrp.Tables(0).Rows
                GroupHealthCenter = New GroupHealthCenter
                GroupHealthCenter.GrpNum = drGrp("GrpNum").ToString
                GroupHealthCenter.Name = drGrp("Name").ToString
                GroupHealthCenter.GrpID = drGrp("GrpID").ToString
                GroupHealthCenter.HCID = drGrp("HCID").ToString
                GroupHealthCenter.TaxID = drGrp("TaxID").ToString
                GroupHealthCenter.HealthCenter = drGrp("HealthCenter").ToString
                GroupHealthCenter.AcaReportBasis = drGrp("AcaReportBasis").ToString
                GroupHealthCenter.RowCount = dsGrp.Tables(0).Rows.Count
                GroupHealthCenter.ErrMsg = "SUCCESS"
                GroupList.Add(GroupHealthCenter)
            Next
        Catch ex As Exception
            GroupHealthCenter = New GroupHealthCenter
            GroupHealthCenter.ErrMsg = "Problem in retrieving Group List. Please contact Administrator"
            GroupList.Add(GroupHealthCenter)
        Finally
            dsGrp.Clear()
            daGrp.Dispose()
            cmdGrp.Dispose()
            conGrp.Close()
        End Try

        Return GroupList
    End Function

    Public Class GroupHealthCenter
        Private _GrpNum As String
        Private _AcaReportBasis As String
        Private _Name As String
        Private _GrpID As String
        Private _TaxID As String
        Private _RowCount As Integer
        Private _errMsg As String
        Private _HealthCenter As String
        Private _HCID As String

        Public Property HealthCenter() As String
            Get
                Return Me._HealthCenter
            End Get
            Set(ByVal value As String)
                If Me._HealthCenter <> value Then
                    Me._HealthCenter = value
                End If
            End Set
        End Property

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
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
        Public Property HCID() As String
            Get
                Return Me._HCID
            End Get
            Set(ByVal value As String)
                If Me._HCID <> value Then
                    Me._HCID = value
                End If
            End Set
        End Property
        Public Property TaxID() As String
            Get
                Return Me._TaxID
            End Get
            Set(ByVal value As String)
                If Me._TaxID <> value Then
                    Me._TaxID = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property AcaReportBasis() As String
            Get
                Return Me._AcaReportBasis
            End Get
            Set(ByVal value As String)
                If Me._AcaReportBasis <> value Then
                    Me._AcaReportBasis = value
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



    '' Added By Vigneshwari -End

    ''Added By Balkis on 23-Apr-2015 - Begin

    <WebMethod(EnableSession:=True)>
    Public Function GetChkNumAmt(ByVal recID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            Dim query As String = " SELECT " &
                                        " pr.document_num chkNum " &
                                        " , pr.amount amount " &
                                        " , pm_inv_pkg.get_rcpt_posted_amt(pr.pm_rec_id) rcptPostedAmt " &
                                        " , pm_inv_pkg.get_rcpt_open_amt(pr.pm_rec_id) rcptOpenAmt " &
                                        " , prb.pm_rec_bch_date " &
                                        " , ( SELECT NVL(SUM(pca.pm_rec_applied_amount), 0) FROM pm_receipt_applications pca WHERE pca.pm_rec_id = pr.pm_rec_id )   amd_applied_amt " &
                                " FROM " &
                                        " pm_receipts pr " &
                                        " JOIN pm_receipt_batches prb ON (prb.pm_rec_bch_id=pr.pm_rec_bch_id) " &
                                " WHERE " &
                                        " pr.pm_rec_id = " & recID

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("chkNum").ToString + "|" + dr("amount").ToString + "|" + dr("rcptPostedAmt").ToString + "|" + dr("rcptOpenAmt").ToString + "|" + dr("pm_rec_bch_date").ToString + "|" + dr("amd_applied_amt").ToString
                dr.Close()
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetStudentName(ByVal stuID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            Dim query As String = " SELECT " &
                                            " vpss.stud_last_name || ', ' || vpss.stud_first_name || ' (' || vpss.student_id || ') ' name " &
                                  " FROM " &
                                            " vw_portal_select_stu vpss " &
                                  " WHERE " &
                                            " vpss.stu_id = " & stuID

            cmd = New OracleCommand(query, con)
            result = result + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    ''Added By Balkis on 05-May-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetAllocationCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)

        'If HttpContext.Current.Session("UserName") Is Nothing Then
        '    itemData = New RadComboBoxItemData()
        '    itemData.Text = "Session Expired"
        '    itemData.Value = "0"
        '    result.Add(itemData)
        '    comboData.Items = result.ToArray()
        '    Return comboData
        'End If

        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                                " cac.clm_alloc_id        clmAllocID " &
                                " , cac.allocation_code   allocCode " &
                                " , cac.allocation_type   allocType " &
                                " , cac.description       description " &
                    " FROM " &
                                " claim_allocation_codes cac " &
                    " WHERE " &
                                " cac.on_screen_flag='N' " &
                                " AND (cac.allocation_code LIKE '" & matchStr & "'" &
                                "       OR cac.allocation_type LIKE '" & matchStr & "') " &
                    " ORDER BY " &
                                " cac.allocation_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("allocCode").ToString()
                    itemData.Value = dtRow("allocCode").ToString()
                    itemData.Attributes("allocCode") = dtRow("allocCode").ToString()
                    itemData.Attributes("allocType") = dtRow("allocType").ToString()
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
                dt.Dispose()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetAllocType(ByVal allocCode As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS|"

        Try
            con.Open()
            Dim query As String = "SELECT allocation_type FROM claim_allocation_codes WHERE allocation_code = '" & allocCode & "'"
            cmd = New OracleCommand(query, con)
            result = result + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function ManageAllocCodes(ByVal receiptID As String, ByVal allocXML As String, ByVal amdClmHdrID As String, ByVal payerCtrlNum As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.MNG_CLM_ALLOCATIONS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = receiptID
            cmd.Parameters.Add("P_ALLOC_XML", OracleType.Clob).Value = allocXML
            cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = amdClmHdrID
            cmd.Parameters.Add("P_CLM_PAYER_CTRL_NUM", OracleType.VarChar, 38).Value = payerCtrlNum
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        'Added by Balkis on 24-Feb-2016 - Begin
        If result = "SUCCESS" Then
            Try
                con.Open()
                cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = amdClmHdrID
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    result = ErrMsg.Value.ToString
                End If

            Catch ex As Exception
                result = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        'Added by Balkis on 24-Feb-2016 - End

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function ManageAllocCodesInRevClm(ByVal receiptID As String, ByVal allocXML As String, ByVal amdClmHdrID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.MNG_CLM_ALLOCATIONS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = receiptID
            cmd.Parameters.Add("P_ALLOC_XML", OracleType.Clob).Value = allocXML
            cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_CLM_PAYER_CTRL_NUM", OracleType.VarChar, 38).Value = ""
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        'Added by Balkis on 24-Feb-2016 - Begin
        If result = "SUCCESS" Then
            Try
                con.Open()
                cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = amdClmHdrID
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    result = ErrMsg.Value.ToString
                End If

            Catch ex As Exception
                result = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        'Added by Balkis on 24-Feb-2016 - End

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetAllocationCodeList(ByVal claimDetID As String) As System.Collections.Generic.IList(Of AllocCodes)
        Dim conAllocCodes As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdAllocCodes As New OracleCommand
        Dim daAllocCodes As New OracleDataAdapter
        Dim dsAllocCodes As New DataSet()
        Dim AllocCodeList As New System.Collections.Generic.List(Of AllocCodes)
        Dim l_Alloc_codes As New AllocCodes
        Dim query As String = String.Empty

        Try
            conAllocCodes.Open()
            query = " SELECT " &
                                " arcd.amd_rec_clm_det_id " &
                                " , arcd.allocation_type " &
                                " , arcd.allocation_code " &
                                " , arcd.amount " &
                                " , (select cac.description from claim_allocation_codes cac where cac.allocation_code=arcd.allocation_code) allocation_desc " &
                                " , ( SELECT document_num FROM pm_receipts pr WHERE pr.pm_rec_id = arcd.pm_rec_id ) document_num " &
                                " , arcd.memo " &
                    " FROM " &
                                " amd_receipt_claim_details arcd " &
                    " WHERE " &
                                " arcd.amd_clm_det_id = " & claimDetID &
                                " AND arcd.on_screen_flag = 'N' " &
                    " ORDER BY " &
                                " arcd.allocation_date,arcd.allocation_type, arcd.allocation_code "

            cmdAllocCodes = New OracleCommand(query, conAllocCodes)
            daAllocCodes.SelectCommand = cmdAllocCodes
            daAllocCodes.Fill(dsAllocCodes)

            For Each drAllocCodes As DataRow In dsAllocCodes.Tables(0).Rows
                l_Alloc_codes = New AllocCodes
                l_Alloc_codes.AmdRecClmDetID = drAllocCodes("amd_rec_clm_det_id").ToString
                l_Alloc_codes.AllocType = drAllocCodes("allocation_type").ToString
                l_Alloc_codes.AllocCode = drAllocCodes("allocation_code").ToString
                l_Alloc_codes.AllocDesc = drAllocCodes("allocation_desc").ToString
                l_Alloc_codes.Amount = String.Format("{0:n}", drAllocCodes("amount"))
                l_Alloc_codes.DocNum = drAllocCodes("document_num").ToString
                l_Alloc_codes.Memo = drAllocCodes("memo").ToString
                l_Alloc_codes.ErrMsg = "SUCCESS"
                AllocCodeList.Add(l_Alloc_codes)
            Next
        Catch ex As Exception
            l_Alloc_codes = New AllocCodes
            l_Alloc_codes.ErrMsg = "Problem in retrieving Allocation Codes. Please contact Administrator."
            AllocCodeList.Add(l_Alloc_codes)
        Finally
            dsAllocCodes.Clear()
            daAllocCodes.Dispose()
            cmdAllocCodes.Dispose()
            conAllocCodes.Close()
        End Try

        Return AllocCodeList
    End Function

    ''Added By Balkis on 04-Jun-2015
    <WebMethod(EnableSession:=True)>
    Public Function PostReceipt(ByVal receiptID As String, ByVal amt As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim l_msg As OracleParameter
        If amt <> "" Then
            Try
                Dim PostQuery As String = " DECLARE" &
                                                        " l_total_amount    NUMBER ; " &
                                                        " l_count           NUMBER ;" &
                                        " BEGIN" &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                                " SELECT " &
                                                        " COUNT(*) " &
                                                " INTO " &
                                                        " l_count " &
                                                " FROM " &
                                                        " pm_receipt_applications " &
                                                " WHERE " &
                                                        " pm_rec_id = :P_PM_REC_ID " &
                                                        " AND amd_batch_number = '~' ; " &
                                                " SELECT  " &
                                                                "SUM (PM_REC_APPLIED_AMOUNT) INTO l_total_amount  " &
                                                " FROM " &
                                                                 " pm_receipt_applications " &
                                                " WHERE " &
                                                                 " pm_rec_id = :P_PM_REC_ID ; " &
                                        " IF l_count = 0 AND l_total_amount = :P_AMOUNT THEN " &
                                                             "UPDATE pm_receipts " &
                                                             "SET status = 'POSTED' " &
                                                             "WHERE pm_rec_id = :P_PM_REC_ID ; " &
                                        " ELSE " &
                                                "IF l_count > 0 THEN " &
                                                        " :P_MESSAGE := 'Please enter AMD Batch' ; " &
                                                " ELSE " &
                                                        " :P_MESSAGE :='Sorry,the total posted amount, '|| TRIM(TO_CHAR(l_total_amount,'999,999,999,999.99')) || ' ,does not equal receipt amount of ' || TRIM(TO_CHAR(:P_AMOUNT, '999,999,999,999.99')); " &
                                                " END IF ;" &
                                        " END IF ; " &
                                    " END; "
                con.Open()
                cmd = New OracleCommand(PostQuery, con)
                cmd.Parameters.Add("P_PM_REC_ID", OracleType.Int32, 10).Value = receiptID
                cmd.Parameters.Add("P_AMOUNT", OracleType.Double, 10).Value = Convert.ToDouble(amt)
                cmd.CommandType = Data.CommandType.Text
                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)  ' kksri modified on 3/25/2020   250 to 500
                l_msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_msg)
                cmd.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()   ' kksri added on 3/25/2020
                con.Close()
                result = l_msg.Value
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        Else
            Try
                con.Open()
                Dim query As String = " UPDATE pm_receipts pr set pr.status = 'POSTED' WHERE pr.pm_rec_id = " & receiptID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function

    ''Added By Balkis on 05-Jun-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetJournalList(ByVal claimDetID As String) As System.Collections.Generic.IList(Of Journal)
        Dim conJournal As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdJournal As New OracleCommand
        Dim daJournal As New OracleDataAdapter
        Dim dsJournal As New DataSet()
        Dim JournalList As New System.Collections.Generic.List(Of Journal)
        Dim l_Journal As New Journal
        Dim query As String = String.Empty

        Try
            conJournal.Open()
            query = " SELECT " &
                                    " arcd.amd_rec_clm_det_id " &
                                    " , arcd.orig_amd_rec_clm_det_id " &
                                    " , arcd.allocation_code " &
                                    " , arcd.allocation_type " &
                                    " , arcd.amount " &
                                    " , TO_CHAR(arcd.allocation_date,'MM-DD-YYYY HH:MI:SS AM') allocation_date " &
                                    " , arcd.last_updated_by" &
                                    " , NVL(( SELECT document_num FROM pm_receipts pr WHERE pr.pm_rec_id = arcd.pm_rec_id ), arcd.check_number) document_num " &
                                    " , arcd.txn_type txnType " &
                                    " , arcd.memo " &
                                    " , acd.entered_prc_code " &
                                    " , DECODE(" &
                                    "     arcd.txn_type" &
                                    "         , 'VOID'" &
                                    "             , 'DONT_SHOW' " &
                                    "         , DECODE(" &
                                    "             (SELECT COUNT(*) FROM amd_receipt_claim_details arcd_v WHERE arcd_v.orig_amd_rec_clm_det_id = arcd.amd_rec_clm_det_id)" &
                                    "                 , 0" &
                                    "                 ,'SHOW'" &
                                    "                 , 'DONT_SHOW'" &
                                    "     ))  showVoidBtn " &
                    " FROM " &
                                    " amd_receipt_claim_details arcd " &
                                    " JOIN amd_claim_details acd ON (acd.amd_clm_det_id = arcd.amd_clm_det_id) " &
                    " WHERE " &
                                    " arcd.amd_clm_det_id = " & claimDetID &
                                    " AND arcd.allocation_type in ('PAYMENT','WRITEOFF') " &
                    " ORDER BY " &
                                    " arcd.allocation_date, arcd.allocation_type, arcd.allocation_code "

            cmdJournal = New OracleCommand(query, conJournal)
            daJournal.SelectCommand = cmdJournal
            daJournal.Fill(dsJournal)

            For Each drAllocCodes As DataRow In dsJournal.Tables(0).Rows
                l_Journal = New Journal
                l_Journal.AmdRecClmDetID = drAllocCodes("amd_rec_clm_det_id").ToString
                l_Journal.OrigAmdRecClmDetID = drAllocCodes("orig_amd_rec_clm_det_id").ToString
                l_Journal.AllocType = drAllocCodes("allocation_type").ToString
                l_Journal.AllocCode = drAllocCodes("allocation_code").ToString
                l_Journal.Amount = String.Format("{0:n}", drAllocCodes("amount"))
                If drAllocCodes("allocation_date").ToString <> "" Then
                    l_Journal.AllocDate = drAllocCodes("allocation_date")
                End If
                l_Journal.LastUpdatedBy = drAllocCodes("last_updated_by").ToString
                l_Journal.DocNum = drAllocCodes("document_num").ToString
                l_Journal.TxnType = drAllocCodes("txnType").ToString
                l_Journal.Memo = drAllocCodes("memo").ToString
                l_Journal.ProcCode = drAllocCodes("entered_prc_code").ToString
                l_Journal.ShowVoidBtn = drAllocCodes("showVoidBtn").ToString
                l_Journal.ErrMsg = "SUCCESS"
                JournalList.Add(l_Journal)
            Next
        Catch ex As Exception
            l_Journal = New Journal
            l_Journal.ErrMsg = ex.Message.ToString.Replace("""", "'")
            JournalList.Add(l_Journal)
        Finally
            dsJournal.Clear()
            daJournal.Dispose()
            cmdJournal.Dispose()
            conJournal.Close()
        End Try

        Return JournalList
    End Function

    ''Added By Balkis on 11-Aug-2015
    <WebMethod(EnableSession:=True)>
    Public Function CheckCarrier(ByVal amdClmHdrID As String, ByVal PMInsCarID As String, ByVal InsCarID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS|"
        Dim query As String = ""
        Try
            con.Open()

            query = " SELECT " &
                            " ach.amd_clm_hdr_id || ' - ' || pm_inv_pkg.get_carrier_name(ach.last_sent_ins_car_id, ach.last_sent_pm_ins_car_id,ach.grp_id) ClaimNum " &
                    " FROM " &
                            " amd_claim_hdrs ach " &
                    " WHERE " &
                            " ach.amd_clm_hdr_id = " & amdClmHdrID &
                            " AND  " &
                            " ( " &
                                    " NVL(ach.last_sent_pm_ins_car_id, 0) <> " & If(PMInsCarID = "", "0", PMInsCarID) &
                                    " OR " &
                                    " (ach.last_sent_pm_ins_car_id IS NULL AND " & If(PMInsCarID = "", "NULL", PMInsCarID) & " IS NULL And NVL(ach.last_sent_ins_car_id, 0) <> " & If(InsCarID = "", "0", InsCarID) & ") " &
                            " ) "
            Dim dr As OracleDataReader
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("ClaimNum").ToString
                dr.Dispose()
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    ''Added By Balkis on 19-Nov-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetReaCodeDesc(ByVal allocCode As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS|"
        Dim query As String = ""
        Try
            con.Open()

            query = " SELECT " &
                            " cac.description " &
                    " FROM " &
                            " claim_allocation_codes cac " &
                    " WHERE " &
                            " cac.allocation_code = '" & allocCode & "'"

            cmd = New OracleCommand(query, con)
            result = result + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    ''Added by Balkis on 09-Dec-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetExcAmtList(ByVal rcptID As String, ByVal clmHdrID As String) As System.Collections.Generic.IList(Of ExcPymt)
        Dim conExcPymt As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdExcPymt As New OracleCommand
        Dim daExcPymt As New OracleDataAdapter
        Dim dsExcPymt As New DataSet()
        Dim ExcPymtList As New System.Collections.Generic.List(Of ExcPymt)
        Dim l_ExcPymt As New ExcPymt
        Dim query As String = String.Empty

        Try
            conExcPymt.Open()
            query = " SELECT " &
                                    " acep.amd_clm_exc_pymt_id                              amdClmExcPymtID" &
                                    " , acep.excess_amount                                  ExcessAmount " &
                                    " , acep.posted_date                                    postedDate " &
                                    " , acep.memo                                           ExcMemo " &
                                    " , pr.document_num                                     DocNum " &
                                    " , prb.pm_rec_bch_date                                 receiptDate " &
                    " FROM " &
                                    " amd_clm_excess_pymts acep " &
                                    " JOIN pm_receipts pr ON (pr.pm_rec_id = acep.pm_rec_id) " &
                                    " JOIN pm_receipt_batches prb ON (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " &
                    " WHERE " &
                                    " acep.amd_clm_hdr_id = " & clmHdrID &
                    " ORDER BY " &
                                    " postedDate "

            cmdExcPymt = New OracleCommand(query, conExcPymt)
            daExcPymt.SelectCommand = cmdExcPymt
            daExcPymt.Fill(dsExcPymt)

            For Each drExcPymt As DataRow In dsExcPymt.Tables(0).Rows
                l_ExcPymt = New ExcPymt
                l_ExcPymt.AmdClmExcPymtID = drExcPymt("amdClmExcPymtID").ToString
                l_ExcPymt.ExcessAmount = String.Format("{0:n}", drExcPymt("ExcessAmount"))
                If drExcPymt("postedDate").ToString <> "" Then
                    l_ExcPymt.PostedDate = Format(drExcPymt("postedDate"), "MM-dd-yyyy  hh:mm:ss tt")
                End If
                If drExcPymt("ExcMemo").ToString = "" Then
                    l_ExcPymt.ExcMemo = " "
                Else
                    l_ExcPymt.ExcMemo = drExcPymt("ExcMemo").ToString
                End If
                l_ExcPymt.DocNum = drExcPymt("DocNum").ToString
                If drExcPymt("receiptDate").ToString <> "" Then
                    l_ExcPymt.ReceiptDate = Format(drExcPymt("receiptDate"), "MM-dd-yyyy")
                End If
                l_ExcPymt.ErrMsg = "SUCCESS"
                ExcPymtList.Add(l_ExcPymt)
            Next
        Catch ex As Exception
            l_ExcPymt = New ExcPymt
            l_ExcPymt.ErrMsg = "Problem in retrieving excess payments. Please contact Administrator."
            ExcPymtList.Add(l_ExcPymt)
        Finally
            dsExcPymt.Clear()
            daExcPymt.Dispose()
            cmdExcPymt.Dispose()
            conExcPymt.Close()
        End Try

        Return ExcPymtList
    End Function

    '' Added by Balkis
    <WebMethod(EnableSession:=True)>
    Public Function GetERAJournalList(ByVal claimHdrID As String) As System.Collections.Generic.IList(Of Journal)
        Dim conJournal As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdJournal As New OracleCommand
        Dim daJournal As New OracleDataAdapter
        Dim dsJournal As New DataSet()
        Dim JournalList As New System.Collections.Generic.List(Of Journal)
        Dim l_Journal As New Journal
        Dim query As String = String.Empty

        Try
            conJournal.Open()
            query = " SELECT " &
                             " arcd.amd_rec_clm_det_id" &
                             " , arcd.orig_amd_rec_clm_det_id " &
                             " , arcd.allocation_code " &
                             " , arcd.allocation_type " &
                             " , arcd.amount  " &
                             " , TO_CHAR(arcd.allocation_date,'MM-DD-YYYY HH:MI:SS AM') allocation_date  " &
                             " , arcd.last_updated_by " &
                             " , NVL(( SELECT document_num FROM pm_receipts pr WHERE pr.pm_rec_id = arcd.pm_rec_id ), arcd.check_number) document_num " &
                             " , arcd.txn_type txnType " &
                             ", arcd.memo  " &
                             " , acd.entered_prc_code " &
                    " FROM " &
                            " amd_claim_details acd " &
                            " JOIN amd_receipt_claim_details arcd ON (acd.amd_clm_det_id = arcd.amd_clm_det_id)  " &
                    " WHERE " &
                            " acd.amd_clm_hdr_id = " & claimHdrID &
                            " AND arcd.allocation_type in ('PAYMENT','WRITEOFF') " &
                    " ORDER BY " &
                            " DECODE(acd.bill_method, 'I', '1', acd.bill_method), acd.amd_clm_det_id, arcd.allocation_date, arcd.allocation_type, arcd.allocation_code "

            cmdJournal = New OracleCommand(query, conJournal)
            daJournal.SelectCommand = cmdJournal
            daJournal.Fill(dsJournal)

            For Each drAllocCodes As DataRow In dsJournal.Tables(0).Rows
                l_Journal = New Journal
                l_Journal.AmdRecClmDetID = drAllocCodes("amd_rec_clm_det_id").ToString
                l_Journal.OrigAmdRecClmDetID = drAllocCodes("orig_amd_rec_clm_det_id").ToString
                l_Journal.AllocType = drAllocCodes("allocation_type").ToString
                l_Journal.AllocCode = drAllocCodes("allocation_code").ToString
                l_Journal.Amount = String.Format("{0:n}", drAllocCodes("amount"))
                If drAllocCodes("allocation_date").ToString <> "" Then
                    l_Journal.AllocDate = drAllocCodes("allocation_date")
                End If
                l_Journal.LastUpdatedBy = drAllocCodes("last_updated_by").ToString
                l_Journal.DocNum = drAllocCodes("document_num").ToString
                l_Journal.TxnType = drAllocCodes("txnType").ToString
                l_Journal.Memo = drAllocCodes("memo").ToString
                l_Journal.ProcCode = drAllocCodes("entered_prc_code").ToString
                l_Journal.ErrMsg = "SUCCESS"
                JournalList.Add(l_Journal)
            Next
        Catch ex As Exception
            l_Journal = New Journal
            l_Journal.ErrMsg = ex.Message.ToString.Replace("""", "'")
            JournalList.Add(l_Journal)
        Finally
            dsJournal.Clear()
            daJournal.Dispose()
            cmdJournal.Dispose()
            conJournal.Close()
        End Try

        Return JournalList
    End Function

    Public Class AllocCodes
        Private _amdRecClmDetID As String
        Private _allocType As String
        Private _allocCode As String
        Private _allocDesc As String
        Private _amount As String
        Private _docNum As String
        Private _memo As String
        Private _ErrMsg As String

        Public Property AmdRecClmDetID As String
            Get
                Return Me._amdRecClmDetID
            End Get
            Set(ByVal value As String)
                If Me._amdRecClmDetID <> value Then
                    Me._amdRecClmDetID = value
                End If
            End Set
        End Property

        Public Property AllocType As String
            Get
                Return Me._allocType
            End Get
            Set(ByVal value As String)
                If Me._allocType <> value Then
                    Me._allocType = value
                End If
            End Set
        End Property

        Public Property AllocCode As String
            Get
                Return Me._allocCode
            End Get
            Set(ByVal value As String)
                If Me._allocCode <> value Then
                    Me._allocCode = value
                End If
            End Set
        End Property

        Public Property AllocDesc As String
            Get
                Return Me._allocDesc
            End Get
            Set(ByVal value As String)
                If Me._allocDesc <> value Then
                    Me._allocDesc = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property DocNum As String
            Get
                Return Me._docNum
            End Get
            Set(ByVal value As String)
                If Me._docNum <> value Then
                    Me._docNum = value
                End If
            End Set
        End Property

        Public Property Memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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

    End Class

    Public Class Journal
        Private _amdRecClmDetID As String
        Private _origAmdRecClmDetID As String
        Private _allocType As String
        Private _allocCode As String
        Private _amount As String
        Private _allocDate As String
        Private _lastUpdatedBy As String
        Private _docNum As String
        Private _txnType As String
        Private _Memo As String
        Private _ProcCode As String
        Private _ShowVoidBtn As String
        Private _ErrMsg As String

        Public Property AmdRecClmDetID As String
            Get
                Return Me._amdRecClmDetID
            End Get
            Set(ByVal value As String)
                If Me._amdRecClmDetID <> value Then
                    Me._amdRecClmDetID = value
                End If
            End Set
        End Property

        Public Property OrigAmdRecClmDetID As String
            Get
                Return Me._origAmdRecClmDetID
            End Get
            Set(ByVal value As String)
                If Me._origAmdRecClmDetID <> value Then
                    Me._origAmdRecClmDetID = value
                End If
            End Set
        End Property

        Public Property AllocType As String
            Get
                Return Me._allocType
            End Get
            Set(ByVal value As String)
                If Me._allocType <> value Then
                    Me._allocType = value
                End If
            End Set
        End Property

        Public Property AllocCode As String
            Get
                Return Me._allocCode
            End Get
            Set(ByVal value As String)
                If Me._allocCode <> value Then
                    Me._allocCode = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property AllocDate As String
            Get
                Return Me._allocDate
            End Get
            Set(ByVal value As String)
                If Me._allocDate <> value Then
                    Me._allocDate = value
                End If
            End Set
        End Property

        Public Property LastUpdatedBy As String
            Get
                Return Me._lastUpdatedBy
            End Get
            Set(ByVal value As String)
                If Me._lastUpdatedBy <> value Then
                    Me._lastUpdatedBy = value
                End If
            End Set
        End Property

        Public Property DocNum As String
            Get
                Return Me._docNum
            End Get
            Set(ByVal value As String)
                If Me._docNum <> value Then
                    Me._docNum = value
                End If
            End Set
        End Property

        Public Property TxnType As String
            Get
                Return Me._txnType
            End Get
            Set(ByVal value As String)
                If Me._txnType <> value Then
                    Me._txnType = value
                End If
            End Set
        End Property

        Public Property Memo As String
            Get
                Return Me._Memo
            End Get
            Set(ByVal value As String)
                If Me._Memo <> value Then
                    Me._Memo = value
                End If
            End Set
        End Property

        Public Property ProcCode As String
            Get
                Return Me._ProcCode
            End Get
            Set(ByVal value As String)
                If Me._ProcCode <> value Then
                    Me._ProcCode = value
                End If
            End Set
        End Property

        Public Property ShowVoidBtn As String
            Get
                Return Me._ShowVoidBtn
            End Get
            Set(ByVal value As String)
                If Me._ShowVoidBtn <> value Then
                    Me._ShowVoidBtn = value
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

    End Class

    Public Class ExcPymt
        Private _amdClmExcPymtID As String
        Private _ExcessAmount As String
        Private _PostedDate As String
        Private _ExcMemo As String
        Private _docNum As String
        Private _ReceiptDate As String
        Private _ErrMsg As String

        Public Property AmdClmExcPymtID As String
            Get
                Return Me._amdClmExcPymtID
            End Get
            Set(ByVal value As String)
                If Me._amdClmExcPymtID <> value Then
                    Me._amdClmExcPymtID = value
                End If
            End Set
        End Property

        Public Property ExcessAmount As String
            Get
                Return Me._ExcessAmount
            End Get
            Set(ByVal value As String)
                If Me._ExcessAmount <> value Then
                    Me._ExcessAmount = value
                End If
            End Set
        End Property

        Public Property PostedDate As String
            Get
                Return Me._PostedDate
            End Get
            Set(ByVal value As String)
                If Me._PostedDate <> value Then
                    Me._PostedDate = value
                End If
            End Set
        End Property

        Public Property ExcMemo As String
            Get
                Return Me._ExcMemo
            End Get
            Set(ByVal value As String)
                If Me._ExcMemo <> value Then
                    Me._ExcMemo = value
                End If
            End Set
        End Property

        Public Property DocNum As String
            Get
                Return Me._docNum
            End Get
            Set(ByVal value As String)
                If Me._docNum <> value Then
                    Me._docNum = value
                End If
            End Set
        End Property

        Public Property ReceiptDate As String
            Get
                Return Me._ReceiptDate
            End Get
            Set(ByVal value As String)
                If Me._ReceiptDate <> value Then
                    Me._ReceiptDate = value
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

    End Class

    '' Added By Balkis - End

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    Public Class Receipts
        Private _RecBatchID As Int32
        Private _BatchDate As String
        Private _Status As String
        Private _Description As String
        Private _errMsg As String
        Private Row_Count As Integer

        Public Property BatchID As Int32
            Get
                Return _RecBatchID
            End Get
            Set(ByVal value As Int32)
                If Me._RecBatchID <> value Then
                    Me._RecBatchID = value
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

        Public Property DESCRIPTION() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property
        Public Property STATUS() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property
        Public Property BatchDate() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property

        '' Added By Vignesh Babu.S.S 12-07-2016
        Public Property RowCount() As String
            Get
                Return Me.Row_Count
            End Get
            Set(ByVal value As String)
                If Me.Row_Count <> value Then
                    Me.Row_Count = value
                End If
            End Set
        End Property
    End Class

    Public Class ImagingEra
        Private _EraID As Int32
        Private _PayerID As String
        Private _PayerName As String
        Private _Amount As Double
        Private _errmsg As String
        Private _DocNumber As String

        Public Property EraID As Int32
            Get
                Return _EraID
            End Get
            Set(ByVal value As Int32)
                If Me._EraID <> value Then
                    Me._EraID = value
                End If
            End Set
        End Property
        Public Property PayerID As String
            Get
                Return _PayerID
            End Get
            Set(ByVal value As String)
                If Me._PayerID <> value Then
                    Me._PayerID = value
                End If
            End Set
        End Property
        Public Property PayerName As String
            Get
                Return _PayerName
            End Get
            Set(ByVal value As String)
                If Me._PayerName <> value Then
                    Me._PayerName = value
                End If
            End Set
        End Property

        Public Property Amount As Double
            Get
                Return _Amount
            End Get
            Set(ByVal value As Double)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property
        Public Property DocNumber As String
            Get
                Return _DocNumber
            End Get
            Set(ByVal value As String)
                If Me._DocNumber <> value Then
                    Me._DocNumber = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errmsg
            End Get
            Set(ByVal value As String)
                If Me._errmsg <> value Then
                    Me._errmsg = value
                End If
            End Set
        End Property
    End Class

    '' Added by Prasanna - Begin

    <WebMethod(EnableSession:=True)>
    Public Function GetDownloadImages(ByVal l_studentID As String, ByVal l_grpID As String) As System.Collections.Generic.IList(Of DownloadImage)
        Dim conImage As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdImage As New OracleCommand
        Dim daImage As New OracleDataAdapter
        Dim dsImage As New DataSet()
        Dim imageList As New System.Collections.Generic.List(Of DownloadImage)
        Dim l_image As New DownloadImage
        Dim query As String = String.Empty

        Try
            conImage.Open()
            query = String.Format(" SELECT " &
                                        " att.file_name " &
                                        " , att.edi_ext_img_id " &
                                        " , att.att_id " &
                                        " , eei.student_id " &
                                        " , eei.download_date " &
                                " FROM " &
                                        " attachments	att " &
                                        " JOIN edi_external_images	eei	ON	(eei.edi_ext_img_id = att.edi_ext_img_id) " &
                                " WHERE " &
                                        " att.edi_ext_img_id IN " &
                                            " (SELECT " &
                                                " eei.edi_ext_img_id " &
                                            " FROM " &
                                                " edi_external_images eei " &
                                            " WHERE " &
                                                " eei.grp_id = {0} " &
                                                " AND eei.student_id = (SELECT student_id FROM students WHERE stu_id = {1}) " &
                                             " ) ", l_grpID, l_studentID)

            cmdImage = New OracleCommand(query, conImage)
            daImage.SelectCommand = cmdImage
            daImage.Fill(dsImage)

            For Each drAllocCodes As DataRow In dsImage.Tables(0).Rows
                l_image = New DownloadImage
                l_image.AttID = drAllocCodes("att_id").ToString
                l_image.EdiExtImgID = drAllocCodes("edi_ext_img_id").ToString
                l_image.FileName = drAllocCodes("file_name").ToString
                l_image.StudentID = drAllocCodes("student_id").ToString
                If drAllocCodes("download_date").ToString <> "" Then
                    l_image.DownloadDate = Format(drAllocCodes("download_date"), "MM-dd-yyyy")
                End If
                l_image.ErrMsg = "SUCCESS"
                imageList.Add(l_image)
            Next
        Catch ex As Exception
            l_image = New DownloadImage
            l_image.ErrMsg = "ERROR"
            imageList.Add(l_image)
        Finally
            dsImage.Clear()
            daImage.Dispose()
            cmdImage.Dispose()
            conImage.Close()
        End Try

        Return imageList

    End Function

    Public Class DownloadImage
        Private l_AttID As Int32
        Private l_downloadDate As String
        Private l_fileName As String
        Private l_studentID As Int32
        Private l_EdiExtImgID As Int32
        Private l_errMsg As String

        Public Property AttID As Int32
            Get
                Return l_AttID
            End Get
            Set(ByVal value As Int32)
                If Me.l_AttID <> value Then
                    Me.l_AttID = value
                End If
            End Set
        End Property

        Public Property DownloadDate As String
            Get
                Return l_downloadDate
            End Get
            Set(ByVal value As String)
                If Me.l_downloadDate <> value Then
                    Me.l_downloadDate = value
                End If
            End Set
        End Property

        Public Property FileName() As String
            Get
                Return Me.l_fileName
            End Get
            Set(ByVal value As String)
                If Me.l_fileName <> value Then
                    Me.l_fileName = value
                End If
            End Set
        End Property

        Public Property StudentID As Int32
            Get
                Return l_studentID
            End Get
            Set(ByVal value As Int32)
                If Me.l_studentID <> value Then
                    Me.l_studentID = value
                End If
            End Set
        End Property

        Public Property EdiExtImgID As Int32
            Get
                Return l_EdiExtImgID
            End Get
            Set(ByVal value As Int32)
                If Me.l_EdiExtImgID <> value Then
                    Me.l_EdiExtImgID = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me.l_errMsg
            End Get
            Set(ByVal value As String)
                If Me.l_errMsg <> value Then
                    Me.l_errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetContracts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_sqlConnStr As New ConnString
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("MatchStr").ToString <> "" Then
            query = String.Format(" SELECT " &
                                        " g.grp_num " &
                                        " , g.name " &
                                        " , hc.hc_name " &
                                        " , pc.tier_type " &
                                        " , pc.invoicing_type " &
                                        " , TO_CHAR(pc.effective_date, 'MM-DD-RRRR') EffDate " &
                                        " , TO_CHAR(pc.termination_date, 'MM-DD-RRRR') TermDate " &
                                        " , pc.termination_date " &
                                        " , pc.pm_contract_id " &
                                        " , pc.hc_id " &
                                " FROM " &
                                        " pm_contracts		pc " &
                                        " JOIN health_centers	hc	ON	( hc.hc_id = pc.hc_id ) " &
                                        " JOIN groups		    g	ON	( g.grp_id = hc.grp_id ) " &
                                " WHERE " &
                                        " (UPPER(g.grp_num) like '{0}%' OR UPPER(g.name) like '{0}%' OR UPPER(hc.hc_name) like '{0}%') " &
                                " ORDER BY " &
                                        " pc.effective_date desc ", context("MatchStr").ToString.ToUpper)

            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()

            Try

                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daCarrier.Fill(dtCarrier)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Attributes("TierType") = dtRow("tier_type").ToString().Replace("_", " ")
                    itemData.Attributes("InvoicingType") = dtRow("invoicing_type").ToString().Replace("_", " ")
                    itemData.Attributes("GrpName") = dtRow("name").ToString()
                    itemData.Attributes("HCName") = dtRow("hc_name").ToString()
                    itemData.Attributes("EffDate") = dtRow("EffDate").ToString()
                    itemData.Attributes("TermDate") = dtRow("TermDate").ToString()
                    itemData.Attributes("HCID") = dtRow("hc_id").ToString()
                    itemData.Value = dtRow("pm_contract_id").ToString()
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
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetGroupsWithHC(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_sqlConnStr As New ConnString
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("MatchStr").ToString <> "" Then
            query = String.Format(" SELECT " &
                                        " g.grp_num " &
                                        " , g.name " &
                                        " , hc.hc_name " &
                                        " , g.grp_id " &
                                        " , hc.hc_id " &
                                        " , gabi.acc_mgr_org_usr_id " &
                                        " , ou.username " &
                                        " , hc.amd_facility_code" &
                                " FROM " &
                                        " groups			                g " &
                                        " JOIN health_centers	            hc	    ON	(hc.grp_id = g.grp_id) " &
                                        " LEFT JOIN ( " &
                                        "       group_amd_billing_info  gabi    " &
                                        "       JOIN organization_users ou      ON ( ou.org_usr_id = gabi.acc_mgr_org_usr_id ) " &
                                        " ) ON ( gabi.grp_id = g.grp_id ) " &
                                " WHERE " &
                                        " (UPPER(g.grp_num) Like '{0}%' OR UPPER(g.name) LIKE '{0}%' OR UPPER(hc.hc_name) LIKE '{0}%') " &
                                        " and school_flag = 'Y'" &
                                " ORDER BY " &
                                        " g.grp_num, hc.hc_name ", context("MatchStr").ToString.ToUpper)

            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()

            Try

                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daCarrier.Fill(dtCarrier)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Attributes("GrpID") = dtRow("grp_id").ToString()
                    itemData.Attributes("GrpName") = dtRow("name").ToString()
                    itemData.Attributes("HCCode") = dtRow("amd_facility_code").ToString()
                    itemData.Attributes("HCName") = dtRow("hc_name").ToString()
                    itemData.Attributes("acc_mgr_org_usr_id") = dtRow("acc_mgr_org_usr_id").ToString()
                    itemData.Attributes("username") = dtRow("username").ToString()
                    itemData.Value = dtRow("hc_id").ToString()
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
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    '' Added by Prasanna - End

    '' Added by Jaiyanthi - Begin

    <WebMethod(EnableSession:=True)>
    Public Function GetInvoiceReceipts(ByVal sortExpression As String, ByVal filterExpression As String, ByVal GrpId As String) As System.Collections.Generic.IList(Of InvoiceReceipts)
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Dim cmd As New OracleCommand
        Dim daRecp As New OracleDataAdapter
        Dim dtInvRecp As New DataTable()
        'Dim dsRecp As New DataSet()
        Dim InvRecpList As New System.Collections.Generic.List(Of InvoiceReceipts)
        Dim Invrecp As New InvoiceReceipts
        Dim query As String = String.Empty
        Dim table As String = String.Empty


        filterExpression = " WHERE pir.grp_id = " & GrpId & "" & filterExpression

        Try
            query = " SELECT * FROM  ( " &
                    " SELECT " &
                              " pir.document_number " &
                              " , pir.pm_inv_rec_bch_id  " &
                              "  , pir.document_type" &
                              " , pir.amount " &
                              "  , pir.pm_inv_rec_id   ReceiptID" &
                              " , pirb.batch_date " &
                              "  , pir.pm_inv_rec_id" &
                              " , (pir.amount - NVL(SUM(pira.APPLIED_AMOUNT), 0))   open_amount" &
                              ", NVL(SUM(pira.APPLIED_AMOUNT), 0)	applied_amount" &
                  " FROM " &
                              " pm_invoice_receipts pir " &
                              " JOIN pm_inv_rec_batches pirb ON	(pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id )" &
                              " LEFT JOIN pm_inv_rec_applications pira ON ( pira.pm_inv_rec_id = pir.pm_inv_rec_id )" &
                              filterExpression &
                 " GROUP BY " &
                             " pir.document_number " &
                              " , pir.pm_inv_rec_bch_id  " &
                              "  , pir.document_type" &
                              " , pir.amount " &
                              " , pirb.batch_date" &
                              "  , pir.pm_inv_rec_id" &
                  " ORDER BY " &
                              "  pirb.batch_date Desc" &
                             " ) pm_inv "

            cmd = New OracleCommand(query, con)
            daRecp.SelectCommand = cmd
            con.Open()
            daRecp.Fill(dtInvRecp)


            For Each drRecp As DataRow In dtInvRecp.Rows
                Invrecp = New InvoiceReceipts
                Invrecp.ReceiptID = drRecp("ReceiptID").ToString

                If drRecp("batch_date").ToString <> "" Then
                    Invrecp.BATCH_DATE = Format(drRecp("batch_date"), "MM-dd-yyyy")
                End If

                Invrecp.DOCUMENT_NUMBER = drRecp("document_number").ToString
                Invrecp.DOCUMENT_TYPE = drRecp("document_type").ToString
                Invrecp.AMOUNT = drRecp("amount").ToString
                Invrecp.OPEN_AMOUNT = drRecp("open_amount").ToString
                Invrecp.APPLIED_AMOUNT = drRecp("applied_amount").ToString

                Invrecp.ErrMsg = "SUCCESS"

                InvRecpList.Add(Invrecp)
            Next
        Catch ex As Exception
            Invrecp = New InvoiceReceipts
            Invrecp.ErrMsg = "Problem in retrieving Receipt List. Please contact Administrator"
            InvRecpList.Add(Invrecp)
        Finally
            dtInvRecp.Clear()
            daRecp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return InvRecpList

    End Function

    Public Class InvoiceReceipts
        Private _batch_date As String
        Private _document_number As String
        Private _ReceiptID As Int32
        Private _errMsg As String
        Private _document_type As String
        Private _amount As Double
        Private _open_amount As Double
        Private _applied_amount As Double


        Public Property ReceiptID As Int32
            Get
                Return _ReceiptID
            End Get
            Set(ByVal value As Int32)
                If Me._ReceiptID <> value Then
                    Me._ReceiptID = value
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

        Public Property DOCUMENT_NUMBER() As String
            Get
                Return Me._document_number
            End Get
            Set(ByVal value As String)
                If Me._document_number <> value Then
                    Me._document_number = value
                End If
            End Set
        End Property
        Public Property BATCH_DATE() As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If
            End Set
        End Property

        Public Property DOCUMENT_TYPE() As String
            Get
                Return Me._document_type
            End Get
            Set(ByVal value As String)
                If Me._document_type <> value Then
                    Me._document_type = value
                End If
            End Set
        End Property

        Public Property AMOUNT() As Double
            Get
                Return Me._amount
            End Get
            Set(ByVal value As Double)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property OPEN_AMOUNT() As Double
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As Double)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property
        Public Property APPLIED_AMOUNT() As Double
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As Double)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property
    End Class

    '' Added by Jaiyanthi - End    

    '' Added by Vigneshwari on 24-Sep-2015

    <WebMethod(EnableSession:=True)>
    Public Function GetSubscriberDetails(ByVal StuID As String) As Generic.List(Of SubscriberDetails)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim daSubscriber As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsSubscriber As New DataSet
        Dim SubscriberReturn As New Generic.List(Of SubscriberDetails)()
        Dim SubscriberData As New SubscriberDetails
        Try

            con.Open()

            Dim StuRelQuery As String = " SELECT  " &
                                                  "  p.stud_first_name      first_name " &
                                                  " , p.stud_last_name      last_name " &
                                                  " , p.birth_date " &
                                                  " , p.gender " &
                                                  ", DECODE ( p.fid_ssn " &
                                                                        ", '999999999', '' " &
                                                                        ", p.fid_ssn )	fid_ssn " &
                                                  " , a.address_1 " &
                                                  " , a.address_2 " &
                                                  " , a.city " &
                                                  " , a.state " &
                                                  " , a.zip " &
                                         " FROM " &
                                                      " vw_portal_select_stu                                     p " &
                                                      " LEFT JOIN addresses                               a         ON ( p.stu_curr_add_id = a.add_id ) " &
                                         " WHERE " &
                                                      " p.stu_id = " & StuID

            cmd = New OracleCommand(StuRelQuery, con)

            daSubscriber = New OracleDataAdapter(cmd)
            daSubscriber.Fill(dsSubscriber)

            Dim i As Integer = 0

            For Each drSubscriber As DataRow In dsSubscriber.Tables(0).Rows
                SubscriberData = New SubscriberDetails()
                SubscriberData.first_name = drSubscriber.Item("first_name").ToString
                SubscriberData.last_name = drSubscriber.Item("last_name").ToString
                SubscriberData.birth_date = drSubscriber.Item("birth_date").ToString
                SubscriberData.fid_ssn = drSubscriber.Item("fid_ssn").ToString
                SubscriberData.gender = drSubscriber.Item("gender").ToString
                SubscriberData.address_1 = drSubscriber.Item("address_1").ToString
                SubscriberData.address_2 = drSubscriber.Item("address_2").ToString
                SubscriberData.city = drSubscriber.Item("city").ToString
                SubscriberData.state = drSubscriber.Item("state").ToString
                SubscriberData.zip = drSubscriber.Item("zip").ToString
                SubscriberData.ErrMsg = "SUCCESS"
                SubscriberReturn.Add(SubscriberData)
            Next

            If SubscriberReturn.Count = 0 Then
                SubscriberData = New SubscriberDetails
                SubscriberData.ErrMsg = "NO RECORD"
                SubscriberReturn.Add(SubscriberData)
            End If
        Catch ex As Exception
            SubscriberData = New SubscriberDetails()
            SubscriberData.ErrMsg = "Problem in retrieving Subscriber Details. Please Contact Administrator"
            SubscriberReturn.Add(SubscriberData)

            If CBool(con.State) Then
                dsSubscriber.Dispose()
                daSubscriber.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                daSubscriber.Dispose()
                dsSubscriber.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return SubscriberReturn
    End Function

    Public Class SubscriberDetails
        Private _first_name, _last_name, _birth_date, _fid_ssn, _address_1, _address_2, _city, _state, _zip, _Error_msg, _gender As String
        Public Sub New()
        End Sub

        Public Property first_name As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If (Me._first_name <> value) Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property last_name As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If (Me._last_name <> value) Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property birth_date As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If (Me._birth_date <> value) Then
                    Me._birth_date = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If (Me._fid_ssn <> value) Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property address_1 As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If (Me._address_1 <> value) Then
                    Me._address_1 = value
                End If
            End Set
        End Property

        Public Property address_2 As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If (Me._address_2 <> value) Then
                    Me._address_2 = value
                End If
            End Set
        End Property

        Public Property city As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If (Me._city <> value) Then
                    Me._city = value
                End If
            End Set
        End Property

        Public Property state As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If (Me._state <> value) Then
                    Me._state = value
                End If
            End Set
        End Property

        Public Property zip As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If (Me._zip <> value) Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._Error_msg
            End Get
            Set(ByVal value As String)
                If (Me._Error_msg <> value) Then
                    Me._Error_msg = value
                End If
            End Set
        End Property

        Public Property gender As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If (Me._gender <> value) Then
                    Me._gender = value
                End If
            End Set
        End Property
    End Class


    ''Added by Kavikumar  on 03-Mar-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetVWAttachments(ByVal pageIndex As String, ByVal context As String, ByVal ShowHierarchy As String, ByVal grp_id As String, ByVal pln_id As String, ByVal pty_id As String, ByVal OutCorID As String, ByVal LetID As String, ByVal clm_hdr_id As String, ByVal RepLocId As String, ByVal TryID As String, ByVal GrpASOId As String, ByVal ComRecHdrId As String, ByVal RefRecId As String, ByVal PortOthrLnkId As String, ByVal EmpPayInfoId As String, ByVal ClntPayInfoId As String, ByVal CommgrpId As String, ByVal GrpComDocId As String, ByVal ReleaseNotId As String, ByVal PMRecId As String, ByVal PmInvRecId As String, ByVal BacMenId As String, ByVal PmARQueueTxnId As String, ByVal PmAdsPreAuthCallRespId As String) As Generic.List(Of VwAttachments)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim daVwAttach As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim dsVwAttach As New DataSet
        Dim VwAttachmentsList As New Generic.List(Of VwAttachments)()
        Dim VwAttachments As New VwAttachments
        Dim l_where, l_OrderBy, AttachErrMsg, GroupName, PlanName, PartyName, usr_mng_att, EnableEDIButton, WindowTitle, ProviderName, BankName, usr_can_mode As OracleParameter
        Dim L_WhereCondition As String = ""
        Dim SortExpression As String = ""
        Dim Query As String = ""
        Dim fromRecNo, toRecNo As Integer

        If context <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("backstage_pkg.mng_attach_set_param", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CONTEXT_COL", OracleType.VarChar, 60).Value = context.ToString
                cmd.Parameters.Add("P_SHOW_IN_HIERARCHY", OracleType.VarChar, 1).Value = ShowHierarchy.ToString
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grp_id = "", DBNull.Value, grp_id)
                cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(pln_id = "", DBNull.Value, pln_id)
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(pty_id = "", DBNull.Value, pty_id)
                cmd.Parameters.Add("P_OUT_COR_ID", OracleType.Number, 10).Value = IIf(OutCorID = "", DBNull.Value, OutCorID)
                cmd.Parameters.Add("P_LET_ID", OracleType.Number, 10).Value = IIf(LetID = "", DBNull.Value, LetID)
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = IIf(clm_hdr_id = "", DBNull.Value, clm_hdr_id)
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(RepLocId = "", DBNull.Value, RepLocId)
                cmd.Parameters.Add("P_TRY_ID", OracleType.Number, 10).Value = IIf(TryID = "", DBNull.Value, TryID)
                cmd.Parameters.Add("P_GRP_ASO_TXN_ID", OracleType.Number, 10).Value = IIf(GrpASOId = "", DBNull.Value, GrpASOId)
                cmd.Parameters.Add("P_COMM_REC_HDR_ID", OracleType.Number, 10).Value = IIf(ComRecHdrId = "", DBNull.Value, ComRecHdrId)
                cmd.Parameters.Add("P_REF_REC_ID", OracleType.Number, 10).Value = IIf(RefRecId = "", DBNull.Value, RefRecId)
                cmd.Parameters.Add("P_PORT_OTHER_LINK_ID", OracleType.Number, 10).Value = IIf(PortOthrLnkId = "", DBNull.Value, PortOthrLnkId)
                cmd.Parameters.Add("P_EMP_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(EmpPayInfoId = "", DBNull.Value, EmpPayInfoId)
                cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(ClntPayInfoId = "", DBNull.Value, ClntPayInfoId)
                cmd.Parameters.Add("P_COMM_GRP_ID", OracleType.Number, 10).Value = IIf(CommgrpId = "", DBNull.Value, CommgrpId)
                cmd.Parameters.Add("P_GRP_COMP_DOC_ID", OracleType.Number, 10).Value = IIf(GrpComDocId = "", DBNull.Value, GrpComDocId)
                cmd.Parameters.Add("P_RELEASE_NOTE_ID", OracleType.Number, 10).Value = IIf(ReleaseNotId = "", DBNull.Value, ReleaseNotId)
                cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = IIf(PMRecId = "", DBNull.Value, PMRecId)
                cmd.Parameters.Add("P_PM_INV_REC_ID", OracleType.Number, 10).Value = IIf(PmInvRecId = "", DBNull.Value, PmInvRecId)
                cmd.Parameters.Add("P_BAC_MEN_ID", OracleType.Number, 10).Value = IIf(BacMenId = "", DBNull.Value, BacMenId)
                cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = IIf(PmARQueueTxnId = "", DBNull.Value, PmARQueueTxnId)
                cmd.Parameters.Add("P_ADS_PRE_AUTH_CALL_RESP_ID", OracleType.Number, 10).Value = IIf(PmAdsPreAuthCallRespId = "", DBNull.Value, PmAdsPreAuthCallRespId)
                GroupName = New OracleParameter("P_GRP_CONTEXT", OracleType.Char, 500)   ' kksri modified on 3/25/2020  - 250 to 500
                GroupName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(GroupName)

                PlanName = New OracleParameter("P_PLN_CONTEXT", OracleType.Char, 500)   ' kksri modified on 3/25/2020  - 250 to 500
                PlanName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(PlanName)


                PartyName = New OracleParameter("P_PTY_CONTEXT", OracleType.Char, 500)   ' kksri modified on 3/25/2020  - 250 to 500
                PartyName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(PartyName)

                ProviderName = New OracleParameter("P_PROVIDER_CONTEXT", OracleType.Char, 500)
                ProviderName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ProviderName)

                BankName = New OracleParameter("P_BANK_CONTEXT", OracleType.Char, 500)
                BankName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(BankName)

                EnableEDIButton = New OracleParameter("P_ENABLE_EDI_BUTTON", OracleType.Char, 500)   ' kksri modified on 3/25/2020  - 250 to 500
                EnableEDIButton.Direction = ParameterDirection.Output
                cmd.Parameters.Add(EnableEDIButton)

                l_where = New OracleParameter("P_WHERE_STR", OracleType.Char, 2000) ' kksri modified on 3/25/2020
                l_where.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_where)

                l_OrderBy = New OracleParameter("P_ORDER_BY", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
                l_OrderBy.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_OrderBy)

                usr_mng_att = New OracleParameter("P_USER_CAN_MANAGE_ATT", OracleType.Char, 2000)   ' kksri modified on 3/25/2020
                usr_mng_att.Direction = ParameterDirection.Output
                cmd.Parameters.Add(usr_mng_att)

                WindowTitle = New OracleParameter("P_WINDOW_TITLE", OracleType.Char, 2000)  ' kksri modified on 3/25/2020
                WindowTitle.Direction = ParameterDirection.Output
                cmd.Parameters.Add(WindowTitle)

                AttachErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)  ' kksri modified on 3/25/2020
                AttachErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(AttachErrMsg)
                cmd.ExecuteNonQuery()

                GroupName.Value = GroupName.Value.ToString().Trim()   ' kksri added on 3/25/2020
                PlanName.Value = PlanName.Value.ToString().Trim()   ' kksri added on 3/25/2020
                PartyName.Value = PartyName.Value.ToString().Trim()   ' kksri added on 3/25/2020
                EnableEDIButton.Value = EnableEDIButton.Value.ToString().Trim()   ' kksri added on 3/25/2020
                l_where.Value = l_where.Value.ToString().Trim()   ' kksri added on 3/25/2020
                l_OrderBy.Value = l_OrderBy.Value.ToString().Trim()   ' kksri added on 3/25/2020
                usr_mng_att.Value = usr_mng_att.Value.ToString().Trim()   ' kksri added on 3/25/2020
                WindowTitle.Value = WindowTitle.Value.ToString().Trim()   ' kksri added on 3/25/2020
                AttachErrMsg.Value = AttachErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

                If AttachErrMsg.Value = "SUCCESS" Then
                    L_WhereCondition = l_where.Value
                End If

            Catch ex As Exception
                VwAttachments = New VwAttachments
                VwAttachments.ErrMsg = "ERROR"
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If


        If L_WhereCondition <> "" Then

            fromRecNo = (pageIndex * 10) + 1
            toRecNo = fromRecNo + 9


            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "attachment_type", SortExpression)

            Try
                Query = " SELECT * FROM ( " &
                                                          " SELECT " &
                                                                  " q.* " &
                                                                  " , ROW_NUMBER() OVER (  " & SortExpression & " ) rnum " &
                                                                  " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                          " FROM ( " & " SELECT " &
                                                                                  "  att_id " &
                                                                                  " , att_typ_id " &
                                                                                  " , attachment_type " &
                                                                                  " , context_type " &
                                                                                  " , TO_CHAR(creation_date,'MM-DD-YYYY') Date_Created " &
                                                                                  " , att_desc " &
                                                                                  " , portal_view_flag " &
                                                                                  " , context_desc " &
                                                                                  " , created_by " &
                                                                                  " , context_column " &
                                                                                   " , portal_user " &
                                                                           " FROM " &
                                                                                  " vw_backstage_attachments   vw " &
                                                                          " WHERE " &
                                                                                       " " & L_WhereCondition & " " &
                                                                                      "  ) q   WHERE  1 = 1 " &
                                  " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
                con.Open()
                cmd = New OracleCommand(Query, con)
                daVwAttach.SelectCommand = cmd
                daVwAttach.Fill(dsVwAttach)

                Query = " SELECT COUNT(*) FROM ( " &
                      " SELECT " &
                              " q.* " &
                      " FROM ( " &
                              " SELECT " &
                                            "  att_id " &
                                            " , att_typ_id " &
                                            " , attachment_type " &
                                            " , context_type " &
                                            " , TO_CHAR(creation_date,'MM-DD-YYYY') Date_Created " &
                                            " , att_desc " &
                                            " , portal_view_flag " &
                                            " , context_desc " &
                                            " , created_by " &
                                            " , context_column " &
                                            " , portal_user " &
                                    " FROM " &
                                            " vw_backstage_attachments   vw " &
                                    " WHERE " &
                                                " " & L_WhereCondition & " " &
                                     "ORDER BY " &
                                                " attachment_type " &
                                                "  ) q  WHERE  1 = 1 " &
                                " ) "
                cmd = New OracleCommand(Query, con)
                Dim AttCnt As Integer = cmd.ExecuteScalar


                For Each drVwAttach As DataRow In dsVwAttach.Tables(0).Rows
                    VwAttachments = New VwAttachments()
                    VwAttachments.att_id = drVwAttach("att_id").ToString
                    VwAttachments.att_Typ_id = drVwAttach("att_typ_id").ToString
                    VwAttachments.attachment_type = drVwAttach("attachment_type").ToString
                    VwAttachments.context_type = drVwAttach("context_type").ToString
                    VwAttachments.Date_Created = drVwAttach("Date_Created").ToString
                    VwAttachments.att_desc = drVwAttach("att_desc").ToString
                    VwAttachments.portal_view_flag = (drVwAttach("portal_view_flag").ToString = "Y")
                    VwAttachments.context_column = drVwAttach("context_desc").ToString
                    VwAttachments.created_by = drVwAttach("created_by").ToString
                    VwAttachments.context_desc = drVwAttach("context_column").ToString
                    VwAttachments.portal_user = drVwAttach("portal_user").ToString
                    VwAttachments.RowCount = AttCnt
                    VwAttachments.ErrMsg = "SUCCESS"
                    VwAttachmentsList.Add(VwAttachments)
                Next

            Catch ex As Exception
                VwAttachments = New VwAttachments()
                VwAttachments.ErrMsg = "Problem in Execute Notes. Please Contact Administrator"
                VwAttachmentsList.Add(VwAttachments)

            Finally
                If CBool(con.State) Then
                    daVwAttach.Dispose()
                    dsVwAttach.Dispose()
                    cmd.Dispose()
                    con.Close()
                End If
            End Try

        End If
        Return VwAttachmentsList
    End Function

    Public Class VwAttachments
        Private _att_id As String
        Private _att_Typ_id As String
        Private _attachment_type As String
        Private _context_type As String
        Private _Date_Created As String
        Private _att_desc As String
        Private _portal_view_flag As Boolean
        Private _created_by As String
        Private _portal_user As String
        Private _context_desc As String
        Private _context_column As String
        Private _ProviderName As String
        Private _BankName As String
        Private _ErrMsg As String
        Private _RowCount As String


        Public Property att_id As String
            Get
                Return _att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property att_Typ_id As String
            Get
                Return _att_Typ_id
            End Get
            Set(ByVal value As String)
                If Me._att_Typ_id <> value Then
                    Me._att_Typ_id = value
                End If
            End Set
        End Property

        Public Property attachment_type As String
            Get
                Return _attachment_type
            End Get
            Set(ByVal value As String)
                If Me._attachment_type <> value Then
                    Me._attachment_type = value
                End If
            End Set
        End Property

        Public Property context_type() As String
            Get
                Return Me._context_type
            End Get
            Set(ByVal value As String)
                If Me._context_type <> value Then
                    Me._context_type = value
                End If
            End Set
        End Property

        Public Property Date_Created() As String
            Get
                Return Me._Date_Created
            End Get
            Set(ByVal value As String)
                If Me._Date_Created <> value Then
                    Me._Date_Created = value
                End If
            End Set
        End Property

        Public Property att_desc() As String
            Get
                Return Me._att_desc
            End Get
            Set(ByVal value As String)
                If Me._att_desc <> value Then
                    Me._att_desc = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property context_desc() As String
            Get
                Return Me._context_desc
            End Get
            Set(ByVal value As String)
                If Me._context_desc <> value Then
                    Me._context_desc = value
                End If
            End Set
        End Property

        Public Property context_column() As String
            Get
                Return Me._context_column
            End Get
            Set(ByVal value As String)
                If Me._context_column <> value Then
                    Me._context_column = value
                End If
            End Set
        End Property
        Public Property portal_user() As String
            Get
                Return Me._portal_user
            End Get
            Set(ByVal value As String)
                If Me._portal_user <> value Then
                    Me._portal_user = value
                End If
            End Set
        End Property
        Public Property ProviderName As String
            Get
                Return Me._ProviderName
            End Get
            Set(value As String)
                If Me._ProviderName <> value Then
                    Me._ProviderName = value
                End If
            End Set
        End Property
        Public Property BankName As String
            Get
                Return Me._BankName
            End Get
            Set(value As String)
                If Me._BankName <> value Then
                    Me._BankName = value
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

        Public Property portal_view_flag() As Boolean
            Get
                Return Me._portal_view_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._portal_view_flag <> value Then
                    Me._portal_view_flag = value
                End If
            End Set
        End Property
    End Class

    ' Added by Santhi on 20-Apr-2016 for Call the Reclaim Procedure - Begin

    <WebMethod(EnableSession:=True)>
    Public Function Reclaim(ByVal pm_rec_id As String, ByVal Reclaim_XML As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim retVal As String = "SUCCESS"

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try

            con.Open()
            cmd = New OracleCommand("pm_inv_pkg.reclaim_pm_receipt", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 20).Value = pm_rec_id
            cmd.Parameters.Add("P_RECLAIM_XML", OracleType.Clob).Value = Reclaim_XML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            retVal = ErrMsg.Value

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    ' Added by Santhi on 20-Apr-2016 for Call the Reclaim Procedure - End

    '' Added by Prasanna on 25-May-2016 - Begin - For ucPMStudent user control
    <WebMethod(EnableSession:=True)>
    Public Function GetStudentInfo(ByVal stuID As String) As Generic.List(Of Student)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drStudent As OracleDataReader
        Dim l_stuList As New Generic.List(Of Student)

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim employeequery As String
            employeequery = " SELECT " &
                                     " s.student_id " &
                                     " , portal_pkg.get_pty_cont_info( p.pty_id ,'EMAIL')	emp_email " &
                                     " , p.first_name " &
                                     " , p.middle_initial " &
                                     " , p.name " &
                                     " , p.suffix " &
                                     " , p.birth_date " &
                                     " , p.fid_ssn " &
                                     " , p.gender " &
                                     " , p.marital_status " &
                                     " , gi.hire_date " &
                                     " , s.enrollment_type " &
                                     " , s.sch_of_stu_id " &
                                     " , (SELECT sos.description FROM school_of_study sos WHERE sos.sch_of_stu_id = s.sch_of_stu_id) SchOfStudy " &
                                     " , (SELECT och.description FROM on_campus_housing och WHERE och.on_camp_hou_id = s.on_camp_hou_id) OnCampHouse " &
                                     " , (SELECT sc.description FROM student_classifications sc WHERE sc.stu_class_id = s.stu_class_id ) StuClass" &
                                     " , pm_pkg.get_resource_name(s.pm_res_id) Provider" &
                                     " , s.international_student_flag " &
                                     " , s.on_camp_hou_id " &
                                     " , s.stu_class_id " &
                                     " , s.hc_chart_number " &
                                     " , s.hc_notes " &
                                     " , s.pm_res_id " &
                                     " , s.EDH_ADMINISTRATED_TPA_FLAG" &
                                     " , portal_pkg.get_pty_cont_info( p.pty_id ,'CELL')	cell " &
                                     " , portal_pkg.get_pty_cont_info( p.pty_id ,'HOME_PHONE')	home_phone " &
                                     " , a.add_id                                                                                            emp_curr_add_id " &
                                     " , a.address_1 " &
                                     " , a.address_2 " &
                                     " , a.city " &
                                     " , a.state " &
                                     " , a.zip " &
                                     " , ps.payroll_state_id " &
                                     " , gi.grp_id " &
                                     " , p.pty_id " &
                         " FROM " &
                                     " parties p " &
                                     " JOIN students 		    s	ON	( s.pty_id = p.pty_id ) " &
                                     " JOIN group_insured	    gi	ON	( gi.pty_id = p.pty_id ) " &
                                     " LEFT JOIN addresses      a   ON  ( a.add_id = portal_payroll_pkg.get_emp_curr_add_id (p.pty_id) ) " &
                                     " LEFT JOIN payroll_states ps ON ( ps.state_code = a.state ) " &
                        " WHERE " &
                                     " s.stu_id =" & stuID


            con.Open()
            cmd = New OracleCommand(employeequery, con)
            drStudent = cmd.ExecuteReader()
            If drStudent.HasRows Then
                drStudent.Read()
                Dim l_student As New Student
                l_student.StudentID = drStudent("student_id").ToString
                l_student.EmpEmail = drStudent("emp_email").ToString
                l_student.FirstName = drStudent("first_name").ToString
                l_student.MiddleInitial = drStudent("middle_initial").ToString
                l_student.LastName = drStudent("name").ToString
                l_student.Suffix = drStudent("suffix").ToString
                l_student.BirthDate = Format(drStudent("birth_date"), "MM-dd-yyyy")
                l_student.FIDSSN = drStudent("fid_ssn").ToString
                l_student.Gender = drStudent("gender").ToString
                l_student.MaritalStatus = drStudent("marital_status").ToString
                l_student.HireDate = If(drStudent("hire_date").ToString <> "", Format(drStudent("hire_date"), "MM-dd-yyyy"), "")
                l_student.EnrollmentType = drStudent("enrollment_type").ToString
                l_student.SchoolOfStuID = drStudent("sch_of_stu_id").ToString
                l_student.SchoolOfStudy = drStudent("SchOfStudy").ToString
                l_student.OnCampHousing = drStudent("OnCampHouse").ToString
                l_student.StudentClass = drStudent("StuClass").ToString
                l_student.InternationalStuFlag = drStudent("international_student_flag").ToString
                l_student.OnCampHouseID = drStudent("on_camp_hou_id").ToString
                l_student.StuClassID = drStudent("stu_class_id").ToString
                l_student.HCChartNo = drStudent("hc_chart_number").ToString
                l_student.HCNotes = drStudent("hc_notes").ToString
                l_student.PMResID = drStudent("pm_res_id").ToString
                l_student.Provider = drStudent("Provider").ToString
                l_student.EDHAdminTPAFlag = drStudent("EDH_ADMINISTRATED_TPA_FLAG").ToString
                l_student.Cell = drStudent("cell").ToString
                l_student.HomePhone = drStudent("home_phone").ToString
                l_student.AddID = drStudent("emp_curr_add_id").ToString
                l_student.Address1 = drStudent("address_1").ToString
                l_student.Address2 = drStudent("address_2").ToString
                l_student.City = drStudent("city").ToString
                l_student.State = drStudent("state").ToString
                l_student.Zip = drStudent("zip").ToString
                l_student.PayrollStateID = drStudent("payroll_state_id").ToString
                l_student.GrpID = drStudent("grp_id").ToString
                l_student.PtyID = drStudent("pty_id").ToString
                l_stuList.Add(l_student)
                drStudent.Close()
            End If
            drStudent.Dispose()
        Catch ex As Exception
            Dim l_student As New Student
            l_student.ErrMsg = ex.Message.Replace("""", "'")
            l_stuList.Add(l_student)
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return l_stuList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function UpdateStudentInfo(ByVal addID As String, ByVal payrollStateID As String, ByVal address1 As String, ByVal address2 As String, ByVal city As String, ByVal zip As String, ByVal ptyID As String) As String
        Dim retMsg As String = "SUCCESS"
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim errMessage, addressID As OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("stu_pkg.add_stu_addr_info", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            addressID = New OracleParameter("P_ADD_ID", OracleType.Number, 10)
            addressID.Direction = Data.ParameterDirection.InputOutput
            addressID.Value = addID
            cmd.Parameters.Add(addressID)
            cmd.Parameters.Add("P_PAYROLL_STATE_ID", OracleType.VarChar, 10).Value = payrollStateID
            cmd.Parameters.Add("P_ADDRESS1", OracleType.VarChar, 60).Value = address1
            cmd.Parameters.Add("P_ADDRESS2", OracleType.VarChar, 60).Value = address2
            cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = city
            cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = zip
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(Now, "dd-MMM-yy")
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = ptyID
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 10).Value = DBNull.Value
            errMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
            errMessage.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMessage)
            cmd.ExecuteNonQuery()
            errMessage.Value = errMessage.Value.ToString().Trim()   ' kksri added on 3/25/2020

            retMsg = errMessage.Value
        Catch ex As Exception
            retMsg = ex.Message.Replace("""", "'")
        Finally
            '   Checking with connection. If it is open the close the connection.
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return retMsg
    End Function

    Public Class Student
        Private _LastName, l_empEmail, l_middleInitial, l_suffix, l_ssn, l_gender, l_maritalStatus, l_enrollType, l_cell, l_homePhone As String
        Private _FirstName, l_schofStudy, l_onCampHouse, l_stuClass, l_interStuFlag, l_edhAdminFlag, l_hcChartNum, l_hcNotes As String
        Private _StudentID As String
        Private _BirthDate, l_hireDate As String
        Private _stuID, l_schOfStuID, l_onCampHouseID, l_stuClassID, l_pmResID, l_addID, l_payrollStateID, l_provider As String
        Private _ptyID, l_address1, l_address2, l_city, l_state, l_zip As String
        Private _sportID As String
        Private _grpInsID, l_grpID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property EmpEmail() As String
            Get
                Return Me.l_empEmail
            End Get
            Set(ByVal value As String)
                If Me.l_empEmail <> value Then
                    Me.l_empEmail = value
                End If
            End Set
        End Property

        Public Property MiddleInitial() As String
            Get
                Return Me.l_middleInitial
            End Get
            Set(ByVal value As String)
                If Me.l_middleInitial <> value Then
                    Me.l_middleInitial = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me.l_suffix
            End Get
            Set(ByVal value As String)
                If Me.l_suffix <> value Then
                    Me.l_suffix = value
                End If
            End Set
        End Property

        Public Property FIDSSN() As String
            Get
                Return Me.l_ssn
            End Get
            Set(ByVal value As String)
                If Me.l_ssn <> value Then
                    Me.l_ssn = value
                End If
            End Set
        End Property

        Public Property Gender() As String
            Get
                Return Me.l_gender
            End Get
            Set(ByVal value As String)
                If Me.l_gender <> value Then
                    Me.l_gender = value
                End If
            End Set
        End Property

        Public Property MaritalStatus() As String
            Get
                Return Me.l_maritalStatus
            End Get
            Set(ByVal value As String)
                If Me.l_maritalStatus <> value Then
                    Me.l_maritalStatus = value
                End If
            End Set
        End Property

        Public Property EnrollmentType() As String
            Get
                Return Me.l_enrollType
            End Get
            Set(ByVal value As String)
                If Me.l_enrollType <> value Then
                    Me.l_enrollType = value
                End If
            End Set
        End Property

        Public Property Cell() As String
            Get
                Return Me.l_cell
            End Get
            Set(ByVal value As String)
                If Me.l_cell <> value Then
                    Me.l_cell = value
                End If
            End Set
        End Property

        Public Property HomePhone() As String
            Get
                Return Me.l_homePhone
            End Get
            Set(ByVal value As String)
                If Me.l_homePhone <> value Then
                    Me.l_homePhone = value
                End If
            End Set
        End Property

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property SchoolOfStudy() As String
            Get
                Return Me.l_schofStudy
            End Get
            Set(ByVal value As String)
                If Me.l_schofStudy <> value Then
                    Me.l_schofStudy = value
                End If
            End Set
        End Property

        Public Property OnCampHousing() As String
            Get
                Return Me.l_onCampHouse
            End Get
            Set(ByVal value As String)
                If Me.l_onCampHouse <> value Then
                    Me.l_onCampHouse = value
                End If
            End Set
        End Property

        Public Property StudentClass() As String
            Get
                Return Me.l_stuClass
            End Get
            Set(ByVal value As String)
                If Me.l_stuClass <> value Then
                    Me.l_stuClass = value
                End If
            End Set
        End Property

        Public Property InternationalStuFlag() As String
            Get
                Return Me.l_interStuFlag
            End Get
            Set(ByVal value As String)
                If Me.l_interStuFlag <> value Then
                    Me.l_interStuFlag = value
                End If
            End Set
        End Property

        Public Property EDHAdminTPAFlag() As String
            Get
                Return Me.l_edhAdminFlag
            End Get
            Set(ByVal value As String)
                If Me.l_edhAdminFlag <> value Then
                    Me.l_edhAdminFlag = value
                End If
            End Set
        End Property

        Public Property HCChartNo() As String
            Get
                Return Me.l_hcChartNum
            End Get
            Set(ByVal value As String)
                If Me.l_hcChartNum <> value Then
                    Me.l_hcChartNum = value
                End If
            End Set
        End Property

        Public Property HCNotes() As String
            Get
                Return Me.l_hcNotes
            End Get
            Set(ByVal value As String)
                If Me.l_hcNotes <> value Then
                    Me.l_hcNotes = value
                End If
            End Set
        End Property

        Public Property StudentID() As String
            Get
                Return Me._StudentID
            End Get
            Set(ByVal value As String)
                If Me._StudentID <> value Then
                    Me._StudentID = value
                End If
            End Set
        End Property

        Public Property BirthDate() As String
            Get
                Return Me._BirthDate
            End Get
            Set(ByVal value As String)
                If Me._BirthDate <> value Then
                    Me._BirthDate = value
                End If
            End Set
        End Property

        Public Property HireDate() As String
            Get
                Return Me.l_hireDate
            End Get
            Set(ByVal value As String)
                If Me.l_hireDate <> value Then
                    Me.l_hireDate = value
                End If
            End Set
        End Property

        Public Property StuID() As String
            Get
                Return Me._stuID
            End Get
            Set(ByVal value As String)
                If Me._stuID <> value Then
                    Me._stuID = value
                End If
            End Set
        End Property

        Public Property SchoolOfStuID() As String
            Get
                Return Me.l_schOfStuID
            End Get
            Set(ByVal value As String)
                If Me.l_schOfStuID <> value Then
                    Me.l_schOfStuID = value
                End If
            End Set
        End Property

        Public Property OnCampHouseID() As String
            Get
                Return Me.l_onCampHouseID
            End Get
            Set(ByVal value As String)
                If Me.l_onCampHouseID <> value Then
                    Me.l_onCampHouseID = value
                End If
            End Set
        End Property

        Public Property StuClassID() As String
            Get
                Return Me.l_stuClassID
            End Get
            Set(ByVal value As String)
                If Me.l_stuClassID <> value Then
                    Me.l_stuClassID = value
                End If
            End Set
        End Property

        Public Property PMResID() As String
            Get
                Return Me.l_pmResID
            End Get
            Set(ByVal value As String)
                If Me.l_pmResID <> value Then
                    Me.l_pmResID = value
                End If
            End Set
        End Property

        Public Property AddID() As String
            Get
                Return Me.l_addID
            End Get
            Set(ByVal value As String)
                If Me.l_addID <> value Then
                    Me.l_addID = value
                End If
            End Set
        End Property

        Public Property PayrollStateID() As String
            Get
                Return Me.l_payrollStateID
            End Get
            Set(ByVal value As String)
                If Me.l_payrollStateID <> value Then
                    Me.l_payrollStateID = value
                End If
            End Set
        End Property

        Public Property Provider() As String
            Get
                Return Me.l_provider
            End Get
            Set(ByVal value As String)
                If Me.l_provider <> value Then
                    Me.l_provider = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property Address1() As String
            Get
                Return Me.l_address1
            End Get
            Set(ByVal value As String)
                If Me.l_address1 <> value Then
                    Me.l_address1 = value
                End If
            End Set
        End Property

        Public Property Address2() As String
            Get
                Return Me.l_address2
            End Get
            Set(ByVal value As String)
                If Me.l_address2 <> value Then
                    Me.l_address2 = value
                End If
            End Set
        End Property

        Public Property City() As String
            Get
                Return Me.l_city
            End Get
            Set(ByVal value As String)
                If Me.l_city <> value Then
                    Me.l_city = value
                End If
            End Set
        End Property

        Public Property State() As String
            Get
                Return Me.l_state
            End Get
            Set(ByVal value As String)
                If Me.l_state <> value Then
                    Me.l_state = value
                End If
            End Set
        End Property

        Public Property Zip() As String
            Get
                Return Me.l_zip
            End Get
            Set(ByVal value As String)
                If Me.l_zip <> value Then
                    Me.l_zip = value
                End If
            End Set
        End Property

        Public Property SportID() As String
            Get
                Return Me._sportID
            End Get
            Set(ByVal value As String)
                If Me._sportID <> value Then
                    Me._sportID = value
                End If
            End Set
        End Property

        Public Property GrpInsID() As String
            Get
                Return Me._grpInsID
            End Get
            Set(ByVal value As String)
                If Me._grpInsID <> value Then
                    Me._grpInsID = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me.l_grpID
            End Get
            Set(ByVal value As String)
                If Me.l_grpID <> value Then
                    Me.l_grpID = value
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
    '' Added by Prasanna on 25-May-2016 - End

    ''Added By Balkis on 12-Sep-2016 -Begin

    <WebMethod(EnableSession:=True)>
    Public Function GetCarrierInsuranceInfo(ByVal StuInsInfoID As String) As Hashtable
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim CarrierInfoIns As New Hashtable

        If HttpContext.Current.Session("username") Is Nothing Then
            CarrierInfoIns.Add("OutPut", "Session Expired")
            Return CarrierInfoIns
        End If

        Try
            con.Open()
            query = " SELECT " &
                           " sii.insurance_carrier " &
                           " , sii.address_1 " &
                           " , sii.address_2 " &
                           " , sii.city " &
                           " , sii.state " &
                           " , sii.zip " &
                           " , sii.primary_insured_name " &
                           " , sii.primary_insured_first_name " &
                           " , pic.vivature_payer_desc              softcare_carrier" &
                           " , pic.address_1                        softcare_address_1 " &
                           " , pic.address_2                        softcare_address_2 " &
                           " , pic.city                             softcare_city " &
                           " , pic.state                            softcare_state " &
                           " , pic.zip                              softcare_zip " &
                           " , bill_pic.vivature_payer_desc         local_carrier " &
                           " , bill_pic.address_1                   local_address_1 " &
                           " , bill_pic.address_2                   local_address_2 " &
                           " , bill_pic.city                        local_city " &
                           " , bill_pic.state                       local_state " &
                           " , bill_pic.zip                         local_zip " &
                    " FROM " &
                            " student_insurance_info sii " &
                            " JOIN students stu ON ( sii.stu_id =  stu.stu_id )" &
                            " LEFT JOIN pm_insurance_carriers pic ON ( sii.pm_ins_car_id = pic.pm_ins_car_id) " &
                            " LEFT JOIN ins_car_billing_lookup icbl ON ( sii.pm_ins_car_id =  icbl.pm_ins_car_id AND icbl.grp_id = stu.grp_id) " &
                            " LEFT JOIN pm_insurance_carriers bill_pic ON ( icbl.billing_pm_ins_car_id = bill_pic.pm_ins_car_id ) " &
                    " WHERE " &
                            " sii.stu_ins_info_id = " & StuInsInfoID
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            If ds.Tables(0).Rows.Count > 0 Then

                CarrierInfoIns.Add("InsCarrier", ds.Tables(0).Rows(0)("insurance_carrier").ToString)
                CarrierInfoIns.Add("Address1", ds.Tables(0).Rows(0)("address_1").ToString)
                CarrierInfoIns.Add("Address2", ds.Tables(0).Rows(0)("address_2").ToString)
                CarrierInfoIns.Add("City", ds.Tables(0).Rows(0)("city").ToString)
                CarrierInfoIns.Add("State", ds.Tables(0).Rows(0)("state").ToString)
                CarrierInfoIns.Add("Zip", ds.Tables(0).Rows(0)("zip").ToString)

                CarrierInfoIns.Add("SoftcareCarrier", ds.Tables(0).Rows(0)("softcare_carrier").ToString)
                CarrierInfoIns.Add("SoftcareAddress1", ds.Tables(0).Rows(0)("softcare_address_1").ToString)
                CarrierInfoIns.Add("SoftcareAddress2", ds.Tables(0).Rows(0)("softcare_address_2").ToString)
                CarrierInfoIns.Add("SoftcareCity", ds.Tables(0).Rows(0)("softcare_city").ToString)
                CarrierInfoIns.Add("SoftcareState", ds.Tables(0).Rows(0)("softcare_state").ToString)
                CarrierInfoIns.Add("SoftcareZip", ds.Tables(0).Rows(0)("softcare_zip").ToString)

                CarrierInfoIns.Add("LocalCarrier", ds.Tables(0).Rows(0)("local_carrier").ToString)
                CarrierInfoIns.Add("LocalAddress1", ds.Tables(0).Rows(0)("local_address_1").ToString)
                CarrierInfoIns.Add("LocalAddress2", ds.Tables(0).Rows(0)("local_address_2").ToString)
                CarrierInfoIns.Add("LocalCity", ds.Tables(0).Rows(0)("local_city").ToString)
                CarrierInfoIns.Add("LocalState", ds.Tables(0).Rows(0)("local_state").ToString)
                CarrierInfoIns.Add("LocalZip", ds.Tables(0).Rows(0)("local_zip").ToString)

                CarrierInfoIns.Add("PrimaryInsLastName", ds.Tables(0).Rows(0)("primary_insured_name").ToString)
                CarrierInfoIns.Add("PrimartyInsFirstName", ds.Tables(0).Rows(0)("primary_insured_first_name").ToString)
                CarrierInfoIns.Add("OutPut", "SUCCESS")
            End If

        Catch ex As Exception
            CarrierInfoIns.Add("OutPut", ex.Message.ToString.Replace("""", "'"))
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return CarrierInfoIns
    End Function

    ''Added By Balkis on 12-Sep-2016 - End 

    ''Added By Balkis on 12-Oct-2016 - Begin - To show eligibility history and rejected reasons
    <WebMethod(EnableSession:=True)>
    Public Function GetVOIHistory(ByVal InsInfoID As String, ByVal pageIndex As String) As System.Collections.Generic.IList(Of VOIHistory)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daVOIHistory As New OracleDataAdapter
        Dim dsVOIHistory As New Data.DataSet
        Dim VOIHistoryList As New System.Collections.Generic.List(Of VOIHistory)
        Dim VOIHistory As New VOIHistory
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Dim fromRecNo, toRecNo As Integer
        Dim drVOIHistory As Data.DataRow

        If HttpContext.Current.Session("username") Is Nothing Then
            VOIHistory = New VOIHistory
            VOIHistory.ErrMsg = "ERROR|Session Expired"
            VOIHistoryList.Add(VOIHistory)
            Return VOIHistoryList
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        Try
            con.Open()
            l_sortExpressions = " ORDER BY request_date DESC, response_date DESC "
            Query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                    "SELECT" &
                                        " sih.request_date " &
                                        " , sih.request_type " &
                                        " , sih.status" &
                                        " , sih.response_date " &
                                        " , sih.memo " &
                                        " , sih.complete_flag " &
                                        " , sih.created_by " &
                                        " , sih.request_for_date " &
                                        " , sih.edi_voi_work_que_id " &
                                        " , sih.edi_270_out_det_id " &
                                        " , sih.bcbs_elig_payer_id " &
                                  "FROM " &
                                        " sii_elig_histories sih " &
                                  " WHERE " &
                                        " sih.stu_ins_info_id = {0}  " &
                                        " )  q  " &
                                      "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo, InsInfoID)

            cmd = New OracleCommand(Query, con)
            daVOIHistory.SelectCommand = cmd
            daVOIHistory.Fill(dsVOIHistory)

            For Each drVOIHistory In dsVOIHistory.Tables(0).Rows
                VOIHistory = New VOIHistory
                VOIHistory.requestDate = Format(Convert.ToDateTime(drVOIHistory("request_date")), "MM-dd-yyyy")
                VOIHistory.requestType = drVOIHistory("request_type").ToString
                VOIHistory.status = drVOIHistory("status").ToString
                If drVOIHistory("response_date").ToString <> "" Then
                    VOIHistory.responseDate = Format(Convert.ToDateTime(drVOIHistory("response_date")), "MM-dd-yyyy")
                Else
                    VOIHistory.responseDate = drVOIHistory("response_date").ToString
                End If
                VOIHistory.memo = drVOIHistory("memo").ToString
                VOIHistory.completeFlag = (drVOIHistory("complete_flag") = "Y")
                VOIHistory.RowCount = drVOIHistory("rows_count").ToString
                VOIHistory.userName = drVOIHistory("created_by").ToString
                VOIHistory.requestForDate = Format(Convert.ToDateTime(drVOIHistory("request_for_date")), "MM-dd-yyyy")
                VOIHistory.EDIVOIWorkQueID = drVOIHistory("edi_voi_work_que_id").ToString
                VOIHistory.EDI270OutDetID = drVOIHistory("edi_270_out_det_id").ToString
                VOIHistory.BCBSEligPayerID = drVOIHistory("bcbs_elig_payer_id").ToString
                VOIHistory.ErrMsg = "SUCCESS"
                VOIHistoryList.Add(VOIHistory)
            Next
        Catch ex As Exception
            VOIHistory = New VOIHistory
            VOIHistory.ErrMsg = "ERROR|" & ex.Message.ToString.Replace("""", "'")
            VOIHistoryList.Add(VOIHistory)
        Finally
            dsVOIHistory.Clear()
            daVOIHistory.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return VOIHistoryList
    End Function

    Public Class VOIHistory
        Private request_date As String
        Private request_type As String
        Private _status As String
        Private response_date As String
        Private _memo As String
        Private Row_Count As Integer
        Private err_Msg As String
        Private complete_flag As Boolean
        Private user_name As String
        Private request_for_date As String
        Private edi_voi_work_que_id As String
        Private edi_270_out_det_id As String
        Private BCBS_Elig_Payer_ID As String

        Public Property requestDate() As String
            Get
                Return Me.request_date
            End Get
            Set(ByVal value As String)
                If Me.request_date <> value Then
                    Me.request_date = value
                End If
            End Set
        End Property

        Public Property requestType() As String
            Get
                Return Me.request_type
            End Get
            Set(ByVal value As String)
                If Me.request_type <> value Then
                    Me.request_type = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property responseDate() As String
            Get
                Return Me.response_date
            End Get
            Set(ByVal value As String)
                If Me.response_date <> value Then
                    Me.response_date = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property completeFlag() As Boolean
            Get
                Return Me.complete_flag
            End Get
            Set(ByVal value As Boolean)
                If Me.complete_flag <> value Then
                    Me.complete_flag = value
                End If
            End Set
        End Property

        Public Property userName() As String
            Get
                Return Me.user_name
            End Get
            Set(ByVal value As String)
                If Me.user_name <> value Then
                    Me.user_name = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me.Row_Count
            End Get
            Set(ByVal value As String)
                If Me.Row_Count <> value Then
                    Me.Row_Count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me.err_Msg
            End Get
            Set(ByVal value As String)
                If Me.err_Msg <> value Then
                    Me.err_Msg = value
                End If
            End Set
        End Property

        Public Property requestForDate() As String
            Get
                Return Me.request_for_date
            End Get
            Set(ByVal value As String)
                If Me.request_for_date <> value Then
                    Me.request_for_date = value
                End If
            End Set
        End Property

        Public Property EDIVOIWorkQueID() As String
            Get
                Return Me.edi_voi_work_que_id
            End Get
            Set(ByVal value As String)
                If Me.edi_voi_work_que_id <> value Then
                    Me.edi_voi_work_que_id = value
                End If
            End Set
        End Property

        Public Property EDI270OutDetID() As String
            Get
                Return Me.edi_270_out_det_id
            End Get
            Set(ByVal value As String)
                If Me.edi_270_out_det_id <> value Then
                    Me.edi_270_out_det_id = value
                End If
            End Set
        End Property

        Public Property BCBSEligPayerID() As String
            Get
                Return Me.BCBS_Elig_Payer_ID
            End Get
            Set(ByVal value As String)
                If Me.BCBS_Elig_Payer_ID <> value Then
                    Me.BCBS_Elig_Payer_ID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function BindEDIRejReasons(ByVal EDIWorkQueID As String, ByVal EDI270OutDetID As String) As System.Collections.Generic.IList(Of EDIRejReasons)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEDIRejRea As New OracleDataAdapter
        Dim dsEDIRejRea As New Data.DataSet
        Dim EDIRejReasonsList As New System.Collections.Generic.List(Of EDIRejReasons)
        Dim EDIRejReasons As New EDIRejReasons
        Dim query As String

        If HttpContext.Current.Session("username") Is Nothing Then
            EDIRejReasons = New EDIRejReasons
            EDIRejReasons.ErrMsg = "ERROR|Session Expired"
            EDIRejReasonsList.Add(EDIRejReasons)
            Return EDIRejReasonsList
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " Err.reject_from " &
                            " , Err.reject_reason_code " &
                            " , Err.reject_reason_desc " &
                            " , Err.followup_action_code " &
                            " , Err.followup_action_desc " &
                    " FROM " &
                         " edi_271_reject_reasons Err " &
                         " LEFT JOIN edi_voi_work_queue eque   ON (eque.orig_edi_271_in_det_id = err.edi_271_in_det_id) " &
                    " WHERE " &
                                  " ( " &
                                        " ( " &
                                                " :P_EDI_VOI_WORK_QUE_ID IS NOT NULL " &
                                        " AND " &
                                                " EXISTS " &
                                                " ( " &
                                                        "SELECT 1 " &
                                                        " FROM " &
                                                            " edi_voi_work_queue e_que " &
                                                        " WHERE " &
                                                            " NVL(e_que.edi_271_in_det_id, e_que.orig_edi_271_in_det_id) = Err.edi_271_in_det_id " &
                                                            " AND e_que.edi_voi_work_que_id = :P_EDI_VOI_WORK_QUE_ID " &
                                                " ) " &
                                        " ) " &
                                    " OR " &
                                        " ( " &
                                                " :P_EDI_270_OUT_DET_ID IS NOT NULL " &
                                        " AND " &
                                                " EXISTS " &
                                                " ( " &
                                                        " SELECT  " &
                                                                " 1 " &
                                                        " FROM " &
                                                                " edi_271_in_details  e_dtl " &
                                                        " WHERE " &
                                                                " e_dtl.edi_271_in_det_id = Err.edi_271_in_det_id " &
                                                                " AND e_dtl.edi_270_out_det_id = :P_EDI_270_OUT_DET_ID " &
                                                " ) " &
                                        " ) " &
                                " ) " &
                    " ORDER BY " &
                        " err.reject_reason_code "

            cmd = New OracleCommand(query, con)
            If EDIWorkQueID <> "" Then
                cmd.Parameters.Add("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10).Value = EDIWorkQueID
            Else
                cmd.Parameters.Add("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            If EDI270OutDetID <> "" Then
                cmd.Parameters.Add("P_EDI_270_OUT_DET_ID", OracleType.Number, 10).Value = EDI270OutDetID
            Else
                cmd.Parameters.Add("P_EDI_270_OUT_DET_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            daEDIRejRea.SelectCommand = cmd
            daEDIRejRea.Fill(dsEDIRejRea)

            For Each drEDIRejRea As DataRow In dsEDIRejRea.Tables(0).Rows
                EDIRejReasons = New EDIRejReasons
                EDIRejReasons.rejectFrom = drEDIRejRea("reject_from").ToString
                EDIRejReasons.rejectReasonCode = drEDIRejRea("reject_reason_code").ToString
                EDIRejReasons.rejectReasonDesc = drEDIRejRea("reject_reason_desc").ToString
                EDIRejReasons.followupActionCode = drEDIRejRea("followup_action_code").ToString
                EDIRejReasons.followupActionDesc = drEDIRejRea("followup_action_desc").ToString
                EDIRejReasons.ErrMsg = "SUCCESS"
                EDIRejReasonsList.Add(EDIRejReasons)
            Next
        Catch ex As Exception
            EDIRejReasons.ErrMsg = "ERROR|" & ex.Message.ToString.Replace("""", "'")
            EDIRejReasonsList.Add(EDIRejReasons)
        Finally
            dsEDIRejRea.Clear()
            daEDIRejRea.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return EDIRejReasonsList
    End Function

    Public Class EDIRejReasons
        Private reject_from As String
        Private reject_reason_code As String
        Private reject_reason_desc As String
        Private followup_action_code As String
        Private followup_action_desc As String
        Private err_Msg As String

        Public Property rejectFrom() As String
            Get
                Return Me.reject_from
            End Get
            Set(ByVal value As String)
                If Me.reject_from <> value Then
                    Me.reject_from = value
                End If
            End Set
        End Property

        Public Property rejectReasonCode() As String
            Get
                Return Me.reject_reason_code
            End Get
            Set(ByVal value As String)
                If Me.reject_reason_code <> value Then
                    Me.reject_reason_code = value
                End If
            End Set
        End Property

        Public Property rejectReasonDesc() As String
            Get
                Return Me.reject_reason_desc
            End Get
            Set(ByVal value As String)
                If Me.reject_reason_desc <> value Then
                    Me.reject_reason_desc = value
                End If
            End Set
        End Property

        Public Property followupActionCode() As String
            Get
                Return Me.followup_action_code
            End Get
            Set(ByVal value As String)
                If Me.followup_action_code <> value Then
                    Me.followup_action_code = value
                End If
            End Set
        End Property

        Public Property followupActionDesc() As String
            Get
                Return Me.followup_action_desc
            End Get
            Set(ByVal value As String)
                If Me.followup_action_desc <> value Then
                    Me.followup_action_desc = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me.err_Msg
            End Get
            Set(ByVal value As String)
                If Me.err_Msg <> value Then
                    Me.err_Msg = value
                End If
            End Set
        End Property
    End Class

    ''Added By Balkis on 12-Oct-2016 - End - To show eligibility history and rejected reasons

    ''Added by Karthik on 11-14-2017 (For Posting Queue Client Side Program)
    <WebMethod(EnableSession:=True)>
    Public Function GetCheckNumAmt(ByVal recID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            Dim query As String = " SELECT " &
                                        " pr.document_num chkNum " &
                                        " , pr.amount amount " &
                                        " , pm_inv_pkg.get_rcpt_posted_amt(pr.pm_rec_id) rcptPostedAmt " &
                                        " , pm_inv_pkg.get_rcpt_open_amt(pr.pm_rec_id) rcptOpenAmt " &
                                        " , prb.pm_rec_bch_date " &
                                        " , ( SELECT NVL(SUM(pca.pm_rec_applied_amount), 0) FROM pm_receipt_applications pca WHERE pca.pm_rec_id = pr.pm_rec_id )   amd_applied_amt " &
                                " FROM " &
                                        " pm_receipts pr " &
                                        " JOIN pm_receipt_batches prb ON (prb.pm_rec_bch_id=pr.pm_rec_bch_id) " &
                                " WHERE " &
                                        " pr.pm_rec_id = " & recID

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("chkNum").ToString + "|" + FormatNumber(dr("amount").ToString, 2) + "|" + FormatNumber(dr("rcptPostedAmt").ToString, 2) + "|" + FormatNumber(dr("rcptOpenAmt").ToString, 2) + "|" + dr("pm_rec_bch_date").ToString + "|" + FormatNumber(dr("amd_applied_amt").ToString, 2)
                dr.Close()
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function getCompleteStatus(ByVal KAMSID As String) As String
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        Try
            cmd = New OracleCommand("AMD_CLM_PKG.UPDATE_KAMS_STATUS ", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_KAMS_ASSESSMENT_ID", OracleType.Number, 10).Value = KAMSID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            con.Open()
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value
            If result <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetDiagnosis(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim query As String = ""
        Dim whereType As String = ""
        Dim tableName As String = IIf(context("Combo") = "d", "diagnosis_codes", "pm_center_dx_codes")
        Dim matchstr As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Combo") <> "" Then

            If context("Text") = "Select" Then
                matchstr = ""
            Else
                matchstr = context("Text").ToString.ToUpper.Replace("'", "''")
            End If


            If tableName = "diagnosis_codes" Then
                If context("Type") = "ICD09" Then
                    whereType = " AND dc.icd_type='ICD09' "
                ElseIf context("Type") = "ICD10" Then
                    whereType = " AND dc.icd_type='ICD10' "
                ElseIf context("Type") = "" Then
                    whereType = ""
                End If
                If matchstr <> "" Then
                    query = " SELECT dc.display_dx_code dx_code, dc.long_description description, dc.icd_type  FROM " & tableName & " dc WHERE ( UPPER (dc.display_dx_code) LIKE '%" & matchstr & "%' OR UPPER (dc.description) LIKE '%" & matchstr & "%') " & whereType & "  ORDER BY dc.display_dx_code"
                End If

            ElseIf tableName = "pm_center_dx_codes" Then
                If context("hc_id") = "Template" Then

                    If context("Type") = "ICD09" Then
                        whereType = " pcdc.icd_type='ICD09' "
                    ElseIf context("Type") = "ICD10" Then
                        whereType = " pcdc.icd_type='ICD10' "
                    ElseIf context("Type") = "" Then
                        whereType = ""
                    End If
                    If matchstr = "" Then
                        query = " SELECT UNIQUE " &
                                             " pcdc.dx_code " &
                                             " , pcdc.hc_description   " &
                                             " , pcdc.icd_type " &
                                     " FROM  " &
                                             " pm_center_dx_codes pcdc " &
                                             " JOIN health_centers hc ON ( hc.hc_id = pcdc.hc_id AND hc.grp_id = :P_GRP_ID)  " &
                                     " WHERE " &
                                               whereType &
                                     " ORDER BY pcdc.dx_code "
                    Else
                        query = " SELECT UNIQUE " &
                                          " pcdc.dx_code " &
                                          " , pcdc.hc_description  " &
                                          " , pcdc.icd_type " &
                           " FROM  " &
                                          " pm_center_dx_codes pcdc " &
                                          " JOIN health_centers hc ON ( hc.hc_id = pcdc.hc_id AND hc.grp_id = :P_GRP_ID)  " &
                           " WHERE " &
                                          "  UPPER (pcdc.dx_code) LIKE '%" & matchstr & "%' OR UPPER (pcdc.hc_description) LIKE '%" & matchstr & "%'" &
                                           " AND " & whereType &
                           " ORDER BY pcdc.dx_code "
                    End If

                Else
                    If context("Type") = "ICD09" Then
                        whereType = " AND pcdc.icd_type='ICD09' "
                    ElseIf context("Type") = "ICD10" Then
                        whereType = " AND pcdc.icd_type='ICD10' "
                    ElseIf context("Type") = "" Then
                        whereType = ""
                    End If
                    If matchstr = "" Then
                        query = " SELECT pcdc.dx_code, pcdc.hc_description, pcdc.icd_type FROM " & tableName & " pcdc WHERE pcdc.hc_id= :P_HC_ID " & whereType & " ORDER BY pcdc.dx_code"
                    Else
                        query = " SELECT pcdc.dx_code, pcdc.hc_description, pcdc.icd_type  FROM " & tableName & " pcdc WHERE pcdc.hc_id= :P_HC_ID  AND ( UPPER (pcdc.dx_code) LIKE '%" & matchstr & "%' OR UPPER (pcdc.hc_description) LIKE '%" & matchstr & "%') " & whereType & " ORDER BY pcdc.dx_code"
                    End If
                End If

            End If

            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim cmd As New OracleCommand
            Dim rcbItem As New Generic.List(Of ComboBoxItem)()

            If query <> "" Then
                con.Open()
                cmd = New OracleCommand(query, con)
                If tableName = "diagnosis_codes" Then
                ElseIf tableName = "pm_center_dx_codes" Then
                    If context("hc_id") = "Template" Then
                        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(context("grp_id")), DBNull.Value, context("grp_id"))
                    Else
                        cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(context("hc_id")), DBNull.Value, context("hc_id"))
                    End If
                End If
                Dim dataAdapter As New OracleDataAdapter(cmd)
                Dim dataTable As New DataTable()

                Try
                    dataAdapter.Fill(dataTable)
                    Dim itemsPerRequest As Integer = 15
                    Dim itemOffset As Integer = context.NumberOfItems
                    Dim endOffset As Integer = itemOffset + itemsPerRequest
                    If endOffset > dataTable.Rows.Count Then
                        endOffset = dataTable.Rows.Count
                    End If

                    If endOffset = dataTable.Rows.Count Then
                        comboData.EndOfItems = True
                    Else
                        comboData.EndOfItems = False
                    End If

                    Dim DataItem As Integer = itemOffset

                    While DataItem < endOffset
                        Dim rcbItemData As New RadComboBoxItemData()
                        If tableName = "diagnosis_codes" Then
                            rcbItemData.Text = dataTable.Rows(DataItem)("dx_code").ToString() + " - " + dataTable.Rows(DataItem)("description").ToString()
                            rcbItemData.Value = dataTable.Rows(DataItem)("dx_code").ToString()
                            rcbItemData.Attributes.Add("Dxdesc", dataTable.Rows(DataItem)("description").ToString())
                            rcbItemData.Attributes.Add("icd_type", dataTable.Rows(DataItem)("icd_type").ToString())
                        ElseIf tableName = "pm_center_dx_codes" Then
                            rcbItemData.Text = dataTable.Rows(DataItem)("dx_code").ToString() + " - " + dataTable.Rows(DataItem)("hc_description").ToString()
                            rcbItemData.Value = dataTable.Rows(DataItem)("dx_code").ToString()
                            rcbItemData.Attributes.Add("Dxdesc", dataTable.Rows(DataItem)("hc_description").ToString())
                            rcbItemData.Attributes.Add("icd_type", dataTable.Rows(DataItem)("icd_type").ToString())
                        End If

                        result.Add(rcbItemData)
                        DataItem = DataItem + 1
                    End While

                Catch ex As Exception

                Finally
                    dataTable.Dispose()
                    dataAdapter.Dispose()
                    cmd.Dispose()
                    con.Close()
                End Try

                comboData.Items = result.ToArray()
            End If
        Else
            If context.NumberOfItems = 0 Then
                Dim rcbItemICDData1 As New RadComboBoxItemData()
                Dim rcbItemICDData2 As New RadComboBoxItemData()
                Dim rcbItemICDData3 As New RadComboBoxItemData()
                Dim rcbItemICDData4 As New RadComboBoxItemData()
                Dim rcbItemICDData5 As New RadComboBoxItemData()
                Dim rcbItemICDData6 As New RadComboBoxItemData()
                Dim rcbItemICDData7 As New RadComboBoxItemData()
                Dim rcbItemICDData8 As New RadComboBoxItemData()
                Dim rcbItemICDData9 As New RadComboBoxItemData()
                Dim rcbItemICDData10 As New RadComboBoxItemData()
                Dim rcbItemICDData11 As New RadComboBoxItemData()
                Dim rcbItemICDData12 As New RadComboBoxItemData()
                Dim rcbItemICDData13 As New RadComboBoxItemData()
                Dim rcbItemICDData14 As New RadComboBoxItemData()
                Dim rcbItemICDData15 As New RadComboBoxItemData()
                Dim rcblineItem As New RadComboBoxItemData()
                Dim rcblinetext As New RadComboBoxItemData()

                rcbItemICDData1.Text = "V03.6 - Pertussis alone"
                rcbItemICDData1.Value = "V03.6"
                rcbItemICDData1.Attributes.Add("Dxdesc", "Pertussis alone")
                rcbItemICDData1.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData2.Text = "V03.7 - Tetanus toxoid alone"
                rcbItemICDData2.Value = "V03.7"
                rcbItemICDData2.Attributes.Add("Dxdesc", "Tetanus toxoid alone")
                rcbItemICDData2.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData3.Text = "V03.82 - Streptococcus pneumoniae (pneumococ)"
                rcbItemICDData3.Value = "V03.82"
                rcbItemICDData3.Attributes.Add("Dxdesc", "Streptococcus pneumoniae (pneumococ)")
                rcbItemICDData3.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData4.Text = "V03.89 - Other specified vaccination"
                rcbItemICDData4.Value = "V03.89"
                rcbItemICDData4.Attributes.Add("Dxdesc", "Other specified vaccination")
                rcbItemICDData4.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData5.Text = "V04.2 - Measles (Alone)"
                rcbItemICDData5.Value = "V04.2"
                rcbItemICDData5.Attributes.Add("Dxdesc", "Measles (Alone)")
                rcbItemICDData5.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData6.Text = "V04.3 - Rubella (Alone)"
                rcbItemICDData6.Value = "V04.3"
                rcbItemICDData6.Attributes.Add("Dxdesc", "Rubella (Alone)")
                rcbItemICDData6.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData7.Text = "V04.6 - Mumps (Alone)"
                rcbItemICDData7.Value = "V04.6"
                rcbItemICDData7.Attributes.Add("Dxdesc", "Mumps (Alone)")
                rcbItemICDData7.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData8.Text = "V04.81 - Influenza"
                rcbItemICDData8.Value = "V04.81"
                rcbItemICDData8.Attributes.Add("Dxdesc", "Influenza")
                rcbItemICDData8.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData9.Text = "V04.89 - Other viral disease"
                rcbItemICDData9.Value = "V04.89"
                rcbItemICDData9.Attributes.Add("Dxdesc", "Other viral disease")
                rcbItemICDData9.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData10.Text = "V05.3 - Viral Hepatitis"
                rcbItemICDData10.Value = "V05.3"
                rcbItemICDData10.Attributes.Add("Dxdesc", "Viral Hepatitis")
                rcbItemICDData10.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData11.Text = "V05.4 - Varicella"
                rcbItemICDData11.Value = "V05.4"
                rcbItemICDData11.Attributes.Add("Dxdesc", "Varicella")
                rcbItemICDData11.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData12.Text = "V06.1 - Diptheria-tetanus-pertussis combined (DTP)"
                rcbItemICDData12.Value = "V06.1"
                rcbItemICDData12.Attributes.Add("Dxdesc", "Diptheria-tetanus-pertussis combined (DTP)")
                rcbItemICDData12.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData13.Text = "V06.3 - Diptheria-tetanus-pertussis with poliom"
                rcbItemICDData13.Value = "V06.3"
                rcbItemICDData13.Attributes.Add("Dxdesc", "Diptheria-tetanus-pertussis with poliom")
                rcbItemICDData13.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData14.Text = "V06.4 - Measles-Mumps-Rubella (MMR)"
                rcbItemICDData14.Value = "V06.4"
                rcbItemICDData14.Attributes.Add("Dxdesc", "Measles-Mumps-Rubella (MMR)")
                rcbItemICDData14.Attributes.Add("icd_type", "ICD09")

                rcbItemICDData15.Text = "V06.5 - Tetanus-diptheria (Td) (DT)"
                rcbItemICDData15.Value = "V06.5"
                rcbItemICDData15.Attributes.Add("Dxdesc", "Tetanus-diptheria (Td) (DT)")
                rcbItemICDData15.Attributes.Add("icd_type", "ICD09")


                result.Add(rcbItemICDData1)
                result.Add(rcbItemICDData2)
                result.Add(rcbItemICDData3)
                result.Add(rcbItemICDData4)
                result.Add(rcbItemICDData5)
                result.Add(rcbItemICDData6)
                result.Add(rcbItemICDData7)
                result.Add(rcbItemICDData8)
                result.Add(rcbItemICDData9)
                result.Add(rcbItemICDData10)
                result.Add(rcbItemICDData11)
                result.Add(rcbItemICDData12)
                result.Add(rcbItemICDData13)
                result.Add(rcbItemICDData14)
                result.Add(rcbItemICDData15)

                comboData.Items = result.ToArray()
            End If
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetProcedureCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim query As String = ""
        Dim tableName As String = IIf(context("procCode") = "Yes", "procedure_codes", "pm_center_proc_codes")
        Dim ama_flag As String = ""
        Dim matchstr As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Text") = "Select" Then
            matchstr = ""
        Else
            matchstr = context("Text").ToString.ToUpper.Replace("'", "''")
        End If

        'selecting cpt code and description from table
        If tableName = "procedure_codes" Then
            If matchstr <> "" Then
                query = " SELECT pc.prc_code, pc.description FROM " & tableName & " pc WHERE ( UPPER (pc.prc_code) LIKE '%" & matchstr & "%' OR UPPER ( pc.description ) LIKE  '%" & matchstr & "%') ORDER BY pc.prc_code"
            End If
        ElseIf tableName = "pm_center_proc_codes" Then
            If context("ama_flag") = "NO_SHOW" Then
                ama_flag = "AND pcpc.ama_flag = 'N'"
            Else
                ama_flag = ""
            End If

            If matchstr = "" Then
                query = " SELECT pcpc.prc_code, pcpc.hc_description, pcpc.charge_amount, pcpc.ama_flag, NVL(pcpc.self_pay_discount, 0) self_pay_discount FROM " & tableName & " pcpc WHERE pcpc.hc_id=" & context("hc_id") & " AND ( pcpc.ama_flag = 'Y' OR pcpc.ama_flag = 'N' AND pcpc.display_flag = 'Y' ) " & ama_flag & " ORDER BY pcpc.prc_code"

            Else
                query = " SELECT pcpc.prc_code, pcpc.hc_description, pcpc.charge_amount, pcpc.ama_flag, NVL(pcpc.self_pay_discount, 0) self_pay_discount FROM " & tableName & " pcpc WHERE pcpc.hc_id=" & context("hc_id") & " AND ( pcpc.ama_flag = 'Y' OR pcpc.ama_flag = 'N' AND pcpc.display_flag = 'Y' )  " & ama_flag & " AND ( UPPER (pcpc.prc_code) LIKE  '%" & matchstr & "%' OR UPPER (pcpc.hc_description) LIKE  '%" & matchstr & "%') ORDER BY pcpc.prc_code"
            End If
        End If

        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim rcbItem As New Generic.List(Of ComboBoxItem)()
        If query <> "" Then


            con.Open()

            cmd = New OracleCommand(query, con)
            Dim dataAdapter As New OracleDataAdapter(cmd)
            Dim dataTable As New DataTable()

            Try
                dataAdapter.Fill(dataTable)
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest

                If endOffset > dataTable.Rows.Count Then
                    endOffset = dataTable.Rows.Count
                End If

                If endOffset = dataTable.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                Dim DataItem As Integer = itemOffset

                While DataItem < endOffset
                    Dim rcbItemData As New RadComboBoxItemData()
                    If tableName = "procedure_codes" Then
                        rcbItemData.Text = dataTable.Rows(DataItem)("prc_code").ToString() + " - " + dataTable.Rows(DataItem)("description").ToString()
                        rcbItemData.Value = dataTable.Rows(DataItem)("prc_code").ToString()
                        rcbItemData.Attributes.Add("charge_amount", "0")
                        rcbItemData.Attributes.Add("ama_flag", "")
                        rcbItemData.Attributes.Add("self_pay_discount", "0")
                    ElseIf tableName = "pm_center_proc_codes" Then
                        If context("pagename") = "VISIT" Then
                            rcbItemData.Text = dataTable.Rows(DataItem)("prc_code").ToString() + " - " + dataTable.Rows(DataItem)("hc_description").ToString()
                            rcbItemData.Value = dataTable.Rows(DataItem)("prc_code").ToString()
                            rcbItemData.Attributes.Add("mod_code", dataTable.Rows(DataItem)("mod_code").ToString())
                            rcbItemData.Attributes.Add("mod_code_2", dataTable.Rows(DataItem)("mod_code_2").ToString())
                            rcbItemData.Attributes.Add("mod_code_3", dataTable.Rows(DataItem)("mod_code_3").ToString())
                            rcbItemData.Attributes.Add("mod_code_4", dataTable.Rows(DataItem)("mod_code_4").ToString())
                            rcbItemData.Attributes.Add("charge_amount", dataTable.Rows(DataItem)("charge_amount").ToString())
                            rcbItemData.Attributes.Add("ama_flag", dataTable.Rows(DataItem)("ama_flag").ToString())
                            rcbItemData.Attributes.Add("self_pay_discount", dataTable.Rows(DataItem)("self_pay_discount").ToString())
                        Else
                            rcbItemData.Text = dataTable.Rows(DataItem)("prc_code").ToString() + " - " + dataTable.Rows(DataItem)("hc_description").ToString()
                            rcbItemData.Value = dataTable.Rows(DataItem)("prc_code").ToString()
                            rcbItemData.Attributes.Add("charge_amount", dataTable.Rows(DataItem)("charge_amount").ToString())
                            rcbItemData.Attributes.Add("ama_flag", dataTable.Rows(DataItem)("ama_flag").ToString())
                            rcbItemData.Attributes.Add("self_pay_discount", dataTable.Rows(DataItem)("self_pay_discount").ToString())
                        End If
                    End If

                    result.Add(rcbItemData)
                    DataItem = DataItem + 1
                End While

            Catch ex As Exception

            Finally
                dataTable.Dispose()
                dataAdapter.Dispose()
                cmd.Dispose()
                con.Close()
            End Try

            comboData.Items = result.ToArray()
        End If

        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetBillingModifiers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim query As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Text") = "Select" Then
            context("Text") = ""
        End If

        query = " SELECT " &
                        " m.mod_code " &
                        " , m.description " &
                        " , m.mod_id  " &
                " FROM  " &
                        " modifiers m " &
                 " ORDER BY " &
                        " 1 "

        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim rcbItem As New Generic.List(Of ComboBoxItem)()

        con.Open()
        cmd = New OracleCommand(query, con)
        Dim dataAdapter As New OracleDataAdapter(cmd)
        Dim dataTable As New DataTable()


        Try
            dataAdapter.Fill(dataTable)
            Dim itemsPerRequest As Integer = 15
            Dim itemOffset As Integer = context.NumberOfItems
            Dim endOffset As Integer = itemOffset + itemsPerRequest

            Dim DataItem As Integer = itemOffset

            While DataItem < dataTable.Rows.Count
                Dim rcbItemData As New RadComboBoxItemData()
                rcbItemData.Text = dataTable.Rows(DataItem)("mod_code").ToString()
                rcbItemData.Value = dataTable.Rows(DataItem)("mod_code").ToString()
                result.Add(rcbItemData)
                DataItem = DataItem + 1
            End While

        Catch ex As Exception

        Finally
            dataTable.Dispose()
            dataAdapter.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        comboData.Items = result.ToArray()

        Return comboData

    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetSuprProviders(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
        Dim grpid As String = ""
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

        If context("grpid") <> "" Then
            grpid = context("grpid")
        End If

        query = "  SELECT   " &
                "       ppfl.pm_res_id     billing_pm_res_id   " &
                "       , pr.first_name|| NVL2(pr.middle_initial, ' ' || pr.middle_initial, pr.middle_initial)  || ' ' || pr.name || ' ' || pr.title provider_name  " &
                "   FROM   " &
                "       pm_prov_facility_lookup ppfl  " &
                "       JOIN pm_resources   pr  ON (pr.pm_res_id = ppfl.pm_res_id)  " &
                "       JOIN health_centers hc ON (hc.hc_id = ppfl.hc_id)  " &
                "   WHERE  " &
                "       hc.grp_id = " & grpid &
                "       AND hc.athletic_billing_center_flag = 'Y'  " &
                "       AND pr.display_flag = 'Y'  " &
                "       AND   " &
                "           (  " &
                "               (ppfl.amd_prof_id IS NOT NULL AND EXISTS (SELECT 1 FROM group_amd_billing_info WHERE grp_id = pr.grp_id AND bill_through_amd_flag = 'Y'))  " &
                "       OR  " &
                "           EXISTS (SELECT 1 FROM group_amd_billing_info WHERE grp_id = pr.grp_id AND bill_through_amd_flag = 'N')  " &
                "       )  "


        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProvider As New OracleDataAdapter(cmd)
        Dim dtProvider As New DataTable()

        Try
            con.Open()
            daProvider.Fill(dtProvider)
            For Each dtRow As DataRow In dtProvider.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("provider_name").ToString()
                itemData.Value = dtRow("billing_pm_res_id").ToString()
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
            dtProvider.Dispose()
            daProvider.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetMappedCodes(ByVal ICDValue As String, ByVal ICDType As String) As System.Collections.Generic.List(Of wsPMSystem.ICDList)
        Dim CodeList As New System.Collections.Generic.List(Of wsPMSystem.ICDList)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ICDList As wsPMSystem.ICDList

        If HttpContext.Current.Session("username") Is Nothing Then
            ICDList = New wsPMSystem.ICDList
            ICDList.ErrMsg = "Session Expired"
            CodeList.Add(ICDList)
            Return CodeList
        End If

        If ICDValue <> "" Then
            Dim daICDList As New OracleDataAdapter
            Dim dsICDList As New DataSet()
            Dim drdatalys As OracleDataReader
            Dim disp_code As String = ""
            Try
                con.Open()
                Dim DatalysRecord As String = " SELECT " &
                                                     " dii.dx_code " &
                                              " FROM " &
                                                     " diagnosis_codes dii " &
                                             " WHERE " &
                                                     " dii.display_dx_code = :P_DISPLAY_DX_CODE "

                cmd = con.CreateCommand
                cmd.Parameters.Add("P_DISPLAY_DX_CODE", OracleType.VarChar, 20).Value = UCase(Trim(ICDValue))
                cmd.CommandText = DatalysRecord
                drdatalys = cmd.ExecuteReader()
                If drdatalys.HasRows Then
                    drdatalys.Read()
                    disp_code = drdatalys("dx_code").ToString()
                    drdatalys.Close()
                End If
                drdatalys.Dispose()
            Catch ex As Exception
                ICDList = New wsPMSystem.ICDList
                ICDList.ErrMsg = "Problem in loading ICD codes. Please contact Administrator"
                CodeList.Add(ICDList)
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            Try
                Dim query As String = "SELECT  " &
                                                " vic.icd_crosswalk_list code" &
                                                " , REPLACE(vic.icd_crosswalk_desc, CHR(10), '|')  Codedescription" &
                                                " , REPLACE(vic.icd_crosswalk_desc, CHR(10), '<br>') description" &
                                        " FROM " &
                                                " vw_icd_crosswalk vic" &
                                       " WHERE " &
                                                " vic.source_dx_code = :P_SOURCE_DX_CODE " &
                                                " AND vic.icd_type = :P_ICD_TYPE "

                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_SOURCE_DX_CODE", OracleType.VarChar, 10).Value = disp_code
                cmd.Parameters.Add("P_ICD_TYPE", OracleType.VarChar, 10).Value = ICDType
                daICDList.SelectCommand = cmd
                daICDList.Fill(dsICDList)

                For Each drICDList As DataRow In dsICDList.Tables(0).Rows
                    ICDList = New wsPMSystem.ICDList
                    ICDList.Code = drICDList("code").ToString
                    ICDList.codedesc = drICDList("description").ToString
                    ICDList.Codedescription = drICDList("Codedescription").ToString
                    ICDList.ErrMsg = "SUCCESS"
                    CodeList.Add(ICDList)
                Next

            Catch ex As Exception
                ICDList = New wsPMSystem.ICDList
                ICDList.ErrMsg = "Problem in loading ICD codes. Please contact Administrator"
                CodeList.Add(ICDList)
            Finally
                daICDList.Dispose()
                dsICDList.Dispose()
                cmd.Dispose()
                con.Close()
            End Try

        End If
        Return CodeList
    End Function

    Public Class ICDList
        Private _Code As String
        Private _codedesc As String
        Private _errMsg As String
        Private _Codedescription As String

        Public Property Code As String
            Get
                Return _Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property codedesc As String
            Get
                Return _codedesc
            End Get
            Set(ByVal value As String)
                If Me._codedesc <> value Then
                    Me._codedesc = value
                End If
            End Set
        End Property

        Public Property Codedescription As String
            Get
                Return _Codedescription
            End Get
            Set(ByVal value As String)
                If Me._Codedescription <> value Then
                    Me._Codedescription = value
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

    <WebMethod(EnableSession:=True)>
    Public Function GetInsurance(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
        Dim stuid As String = ""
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

        If context("stuid") <> "" Then
            stuid = context("stuid")
        End If

        query = "  SELECT   " &
                "       sii.stu_ins_info_id                " &
                "       , sii.policy_number     policy_no   " &
                "       , sii.insurance_carrier insurance_name  " &
                "   FROM   " &
                "      student_insurance_info sii  " &
                "   WHERE  " &
                "       sii.stu_id = " & stuid


        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daInsurance As New OracleDataAdapter(cmd)
        Dim dtInsurance As New DataTable()

        Try
            con.Open()
            daInsurance.Fill(dtInsurance)
            For Each dtRow As DataRow In dtInsurance.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("policy_no").ToString() + " - " + dtRow("insurance_name").ToString()
                itemData.Value = dtRow("stu_ins_info_id").ToString()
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
            dtInsurance.Dispose()
            daInsurance.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetInsInfo(ByVal InsInfoId As String) As System.Collections.Generic.IList(Of wsPMSystem.InsQueue)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_InsInfo As New InsQueue
        Dim query As String
        Dim InsQueueList As New System.Collections.Generic.List(Of InsQueue)
        Dim l_filterExpression As String = ""
        Try
            query = " SELECT " &
                            " sii.insurance_carrier " &
                            ", sii.address_1 " &
                            ", sii.address_2 " &
                            ", sii.city " &
                            ", sii.state " &
                            ", sii.zip " &
                            ", sii.insurance_category " &
                            ", sii.group_number " &
                            ", TO_CHAR(sii.effective_date,'MM-DD-YYYY') effective_date " &
                            ", TO_CHAR(sii.expiration_date,'MM-DD-YYYY') expiration_date " &
                            ", sii.counseling_carrier_flag counsel_flag " &
                            ", sii.pre_auth_req_flag auth_flag " &
                            ", sii.referral_req_flag ref_flag " &
                            ", sii.carrier_phone " &
                            ", sii.status_phone " &
                            ", sii.pre_auth_phone " &
                            ", sii.stu_relationship_to_insured relationship " &
                            ", TO_CHAR(sii.primary_birth_date,'MM-DD-YYYY') primary_dob " &
                            ", sii.primary_insured_name primary_name " &
                            ", sii.primary_gender gender " &
                            ", sii.primary_ssn_id primary_ssn " &
                            ", sii.primary_address_1 pri_address_1 " &
                            ", sii.primary_address_2 pri_address_2 " &
                            ", sii.primary_city pri_city " &
                            ", sii.primary_state pri_state " &
                            ", sii.primary_zip pri_zip " &
                            ", sii.hipaa_ferpa_release_flag hipaa_flag " &
                            ", sii.medical_release_signed_flag med_signed_flag " &
                            ", sii.notes " &
                             " , ( SELECT att.att_id FROM attachments att JOIN attachment_types att_typ ON ( att.att_typ_id = att_typ.att_typ_id ) WHERE att.stu_ins_info_id = sii.stu_ins_info_id AND att_typ.att_typ_code = 'INS_FRONT' ) ins_front_att_id " &
                             " , ( SELECT att.att_id FROM attachments att JOIN attachment_types att_typ ON ( att.att_typ_id = att_typ.att_typ_id ) WHERE att.stu_ins_info_id = sii.stu_ins_info_id AND att_typ.att_typ_code = 'INS_BACK' ) ins_back_att_id " &
                    " FROM " &
                             " student_insurance_info                sii " &
                    " WHERE " &
                             " sii.stu_ins_info_id = " & InsInfoId

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_InsInfo = New InsQueue
                l_InsInfo.InsCarrier = dr("insurance_carrier").ToString
                l_InsInfo.address_1 = dr("address_1").ToString
                l_InsInfo.address_2 = dr("address_2").ToString
                l_InsInfo.city = dr("city").ToString
                l_InsInfo.state = dr("state").ToString
                l_InsInfo.zip = dr("zip").ToString
                l_InsInfo.insurance_category = dr("insurance_category").ToString
                l_InsInfo.group_number = dr("group_number").ToString
                l_InsInfo.effective_date = dr("effective_date").ToString
                l_InsInfo.expiration_date = dr("expiration_date").ToString
                l_InsInfo.counsel_flag = dr("counsel_flag").ToString
                l_InsInfo.auth_flag = dr("auth_flag").ToString
                l_InsInfo.ref_flag = dr("ref_flag").ToString
                l_InsInfo.carrier_phone = dr("carrier_phone").ToString
                l_InsInfo.status_phone = dr("status_phone").ToString
                l_InsInfo.pre_auth_phone = dr("pre_auth_phone").ToString
                l_InsInfo.relationship = dr("relationship").ToString
                l_InsInfo.primary_dob = dr("primary_dob").ToString
                l_InsInfo.primary_name = dr("primary_name").ToString
                l_InsInfo.gender = dr("gender").ToString
                l_InsInfo.primary_ssn = dr("primary_ssn").ToString
                l_InsInfo.pri_address_1 = dr("pri_address_1").ToString
                l_InsInfo.pri_address_2 = dr("pri_address_2").ToString
                l_InsInfo.pri_city = dr("pri_city").ToString
                l_InsInfo.pri_state = dr("pri_state").ToString
                l_InsInfo.pri_zip = dr("pri_zip").ToString
                l_InsInfo.hipaa_flag = dr("hipaa_flag").ToString
                l_InsInfo.med_signed_flag = dr("med_signed_flag").ToString
                l_InsInfo.notes = dr("notes").ToString
                l_InsInfo.ins_front_att_id = dr("ins_front_att_id").ToString
                l_InsInfo.ins_back_att_id = dr("ins_back_att_id").ToString
                l_InsInfo.ErrMsg = "SUCCESS"
                InsQueueList.Add(l_InsInfo)
            Next

        Catch ex As Exception
            MsgBox(ex.Message.ToString.Replace("""", "'"))
            l_InsInfo = New InsQueue
            l_InsInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InsQueueList.Add(l_InsInfo)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return InsQueueList
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetInjury(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
        Dim stuid As String = ""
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

        If context("stuid") <> "" Then
            stuid = context("stuid")
        End If

        query = "  SELECT   " &
                "       ii.inj_inc_id                " &
                "       , ads_pkg.get_ads_injuries(ii.inj_inc_id)     injury_desc   " &
                "   FROM   " &
                "      injury_incidents ii  " &
                "   WHERE  " &
                "       ii.stu_id = " & stuid


        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daInsurance As New OracleDataAdapter(cmd)
        Dim dtInsurance As New DataTable()

        Try
            con.Open()
            daInsurance.Fill(dtInsurance)
            For Each dtRow As DataRow In dtInsurance.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("inj_inc_id").ToString() + " - " + dtRow("injury_desc").ToString()
                itemData.Value = dtRow("inj_inc_id").ToString()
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
            dtInsurance.Dispose()
            daInsurance.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetIncidentInfo(ByVal inj_inc_id As String)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            Dim query As String = " SELECT " &
                                                  "  TO_CHAR(ii.injury_date, 'MM-DD-YYYY')     injury_date " &
                                                  " , ss.description  sport " &
                                                  " , atr.last_name || ', ' || atr.first_name   Athletic_Trainer " &
                                                  " , (  " &
                                                                " SELECT " &
                                                                                 " pr.first_name " &
                                                                                 " || NVL2(pr.middle_initial, ' ' " &
                                                                                 " || pr.middle_initial, pr.middle_initial)  || ' ' " &
                                                                                 " || pr.name || ' ' " &
                                                                                 " || pr.title " &
                                                                " FROM " &
                                                                                " pm_resources pr " &
                                                                " WHERE pr.pm_res_id = ii.billing_pm_res_id " &
                                                                " ) Supervising_Provider " &
                                                 " , ba.description body_area " &
                                                 " , bp.description body_part " &
                                                 " , ii.injury_side " &
                                                 " , ii.status " &
                                                 " , ps.description play_status " &
                                                 " , NVL(TO_CHAR(ii.closed_injury_date, 'MM-DD-YYYY' ),'') closed_date " &
                                                 " , ii.maintenance_flag " &
                                                 " , ( SELECT username FROM portal_users pu WHERE pu.port_user_id = ii.entered_port_user_id  ) username " &
                                                 " , ii.athletic_related_inj_flag " &
                                                 " , ( SELECT aec.init_eval_code FROM ath_trainer_init_eval_codes aec       WHERE aec.ath_train_init_eval_id = ii.ath_train_init_eval_id ) init_eval_code " &
                                                 " , ii.athletic_trainer_notes " &
                                                 ", ii.high_risk_flag" &
                                                 ", ii.incident_type " &
                                " FROM " &
                                                 " injury_incidents ii " &
                                                 " JOIN student_sports       ss            ON         ( ss.sport_id = ii.sport_id ) " &
                                                 " JOIN athletic_trainers    atr          ON         ( atr.ath_trainer_id = ii.ath_trainer_id ) " &
                                                 " JOIN body_areas                              ba           ON         ( ba.body_area_id = ii.body_area_id ) " &
                                                 " JOIN body_parts                              bp           ON         ( bp.body_part_id = ii.body_part_id ) " &
                                                 " JOIN play_status              ps           ON         ( ps.play_stat_id = ii.play_stat_id ) " &
                               " WHERE " &
                                                " ii.inj_inc_id = " & inj_inc_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("injury_date").ToString + "|" + dr("sport").ToString + "|" + dr("Athletic_Trainer").ToString + "|" + dr("Supervising_Provider").ToString +
                  "|" + dr("body_area").ToString + "|" + dr("body_part").ToString + "|" + dr("injury_side").ToString + "|" + dr("status").ToString + "|" + dr("play_status").ToString + "|" + dr("closed_date").ToString +
                  "|" + dr("username").ToString + "|" + dr("maintenance_flag").ToString + "|" + dr("init_eval_code").ToString + "|" + dr("athletic_related_inj_flag").ToString + "|" + dr("athletic_trainer_notes").ToString + "|" + dr("high_risk_flag").ToString + "|" + dr("incident_type").ToString
                dr.Close()
            Else
                result = "ERROR|NO_RECORD"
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
    <WebMethod(EnableSession:=True)>
    Public Function GetInjDet(ByVal inj_inc_id As String) As System.Collections.Generic.IList(Of InjDet)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim InjDet As New InjDet
        Dim query As String = String.Empty
        Dim InjDetList As New System.Collections.Generic.List(Of InjDet)
        If HttpContext.Current.Session("username") Is Nothing Then
            InjDet = New InjDet
            InjDet.ErrMsg = "Session Expired"
            InjDetList.Add(InjDet)
            Return InjDetList
        End If

        Try
            con.Open()
            query = " SELECT " &
                        "  vaid.severity " &
                        " , vaid.dx_code " &
                        " , vaid.injury " &
                        " ,vaid.site " &
                        " , vaid.enc_initial_def " &
                        " , vaid.enc_subsequent_def " &
                        " , vaid.sev_long_desc " &
                    " FROM  " &
                        " vw_athletic_injury_details vaid " &
                    " WHERE " &
                        " vaid.inj_inc_id= " & inj_inc_id &
                    " ORDER BY  " &
                        " vaid.inj_dtl_id DESC"

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drInjDet As DataRow In ds.Tables(0).Rows
                InjDet = New InjDet
                InjDet.severity = drInjDet("severity").ToString
                InjDet.dx_code = drInjDet("dx_code").ToString
                InjDet.injury = drInjDet("injury").ToString
                InjDet.site = drInjDet("site").ToString
                InjDet.enc_initial_def = drInjDet("enc_initial_def").ToString
                InjDet.enc_subsequent_def = drInjDet("enc_subsequent_def").ToString
                InjDet.sev_long_desc = drInjDet("sev_long_desc").ToString
                InjDet.ErrMsg = "SUCCESS"
                InjDetList.Add(InjDet)
            Next
        Catch ex As Exception
            InjDet = New InjDet
            InjDet.ErrMsg = ex.Message.ToString
            InjDetList.Add(InjDet)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InjDetList
    End Function
    Public Class InjDet
        Private _severity As String
        Private _dx_code As String
        Private _injury As String
        Private _site As String
        Private _enc_initial_def As String
        Private _enc_subsequent_def As String
        Private _sev_long_desc As String
        Private _errMsg As String
        Public Property severity() As String
            Get
                Return Me._severity
            End Get
            Set(ByVal value As String)
                If Me._severity <> value Then
                    Me._severity = value
                End If
            End Set
        End Property

        Public Property dx_code() As String
            Get
                Return Me._dx_code
            End Get
            Set(ByVal value As String)
                If Me._dx_code <> value Then
                    Me._dx_code = value
                End If
            End Set
        End Property

        Public Property injury() As String
            Get
                Return Me._injury
            End Get
            Set(ByVal value As String)
                If Me._injury <> value Then
                    Me._injury = value
                End If
            End Set
        End Property

        Public Property site() As String
            Get
                Return Me._site
            End Get
            Set(ByVal value As String)
                If Me._site <> value Then
                    Me._site = value
                End If
            End Set
        End Property

        Public Property enc_initial_def() As String
            Get
                Return Me._enc_initial_def
            End Get
            Set(ByVal value As String)
                If Me._enc_initial_def <> value Then
                    Me._enc_initial_def = value
                End If
            End Set
        End Property

        Public Property enc_subsequent_def() As String
            Get
                Return Me._enc_subsequent_def
            End Get
            Set(ByVal value As String)
                If Me._enc_subsequent_def <> value Then
                    Me._enc_subsequent_def = value
                End If
            End Set
        End Property

        Public Property sev_long_desc() As String
            Get
                Return Me._sev_long_desc
            End Get
            Set(ByVal value As String)
                If Me._sev_long_desc <> value Then
                    Me._sev_long_desc = value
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
    Public Class InsQueue
        Private _InsCarrier As String
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _insurance_category As String
        Private _group_number As String
        Private _effective_date As String
        Private _expiration_date As String
        Private _counsel_flag As String
        Private _auth_flag As String
        Private _ref_flag As String
        Private _carrier_phone As String
        Private _status_phone As String
        Private _pre_auth_phone As String
        Private _relationship As String
        Private _primary_dob As String
        Private _primary_name As String
        Private _gender As String
        Private _primary_ssn As String
        Private _pri_address_1 As String
        Private _pri_address_2 As String
        Private _pri_city As String
        Private _pri_state As String
        Private _pri_zip As String
        Private _hipaa_flag As String
        Private _med_signed_flag As String
        Private _notes As String
        Private _ins_front_att_id As String
        Private _ins_back_att_id As String
        Private _ErrMsg As String

        Public Property InsCarrier() As String
            Get
                Return Me._InsCarrier
            End Get
            Set(ByVal value As String)
                If Me._InsCarrier <> value Then
                    Me._InsCarrier = value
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
        Public Property insurance_category() As String
            Get
                Return Me._insurance_category
            End Get
            Set(ByVal value As String)
                If Me._insurance_category <> value Then
                    Me._insurance_category = value
                End If
            End Set
        End Property
        Public Property group_number() As String
            Get
                Return Me._group_number
            End Get
            Set(ByVal value As String)
                If Me._group_number <> value Then
                    Me._group_number = value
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
        Public Property expiration_date() As String
            Get
                Return Me._expiration_date
            End Get
            Set(ByVal value As String)
                If Me._expiration_date <> value Then
                    Me._expiration_date = value
                End If
            End Set
        End Property
        Public Property counsel_flag() As String
            Get
                Return Me._counsel_flag
            End Get
            Set(ByVal value As String)
                If Me._counsel_flag <> value Then
                    Me._counsel_flag = value
                End If
            End Set
        End Property
        Public Property auth_flag() As String
            Get
                Return Me._auth_flag
            End Get
            Set(ByVal value As String)
                If Me._auth_flag <> value Then
                    Me._auth_flag = value
                End If
            End Set
        End Property
        Public Property ref_flag() As String
            Get
                Return Me._ref_flag
            End Get
            Set(ByVal value As String)
                If Me._ref_flag <> value Then
                    Me._ref_flag = value
                End If
            End Set
        End Property
        Public Property carrier_phone() As String
            Get
                Return Me._carrier_phone
            End Get
            Set(ByVal value As String)
                If Me._carrier_phone <> value Then
                    Me._carrier_phone = value
                End If
            End Set
        End Property
        Public Property status_phone() As String
            Get
                Return Me._status_phone
            End Get
            Set(ByVal value As String)
                If Me._status_phone <> value Then
                    Me._status_phone = value
                End If
            End Set
        End Property
        Public Property relationship() As String
            Get
                Return Me._relationship
            End Get
            Set(ByVal value As String)
                If Me._relationship <> value Then
                    Me._relationship = value
                End If
            End Set
        End Property
        Public Property primary_dob() As String
            Get
                Return Me._primary_dob
            End Get
            Set(ByVal value As String)
                If Me._primary_dob <> value Then
                    Me._primary_dob = value
                End If
            End Set
        End Property
        Public Property primary_name() As String
            Get
                Return Me._primary_name
            End Get
            Set(ByVal value As String)
                If Me._primary_name <> value Then
                    Me._primary_name = value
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
        Public Property primary_ssn() As String
            Get
                Return Me._primary_ssn
            End Get
            Set(ByVal value As String)
                If Me._primary_ssn <> value Then
                    Me._primary_ssn = value
                End If
            End Set
        End Property
        Public Property pre_auth_phone() As String
            Get
                Return Me._pre_auth_phone
            End Get
            Set(ByVal value As String)
                If Me._pre_auth_phone <> value Then
                    Me._pre_auth_phone = value
                End If
            End Set
        End Property
        Public Property pri_address_1() As String
            Get
                Return Me._pri_address_1
            End Get
            Set(ByVal value As String)
                If Me._pri_address_1 <> value Then
                    Me._pri_address_1 = value
                End If
            End Set
        End Property
        Public Property pri_address_2() As String
            Get
                Return Me._pri_address_2
            End Get
            Set(ByVal value As String)
                If Me._pri_address_2 <> value Then
                    Me._pri_address_2 = value
                End If
            End Set
        End Property
        Public Property pri_city() As String
            Get
                Return Me._pri_city
            End Get
            Set(ByVal value As String)
                If Me._pri_city <> value Then
                    Me._pri_city = value
                End If
            End Set
        End Property
        Public Property pri_state() As String
            Get
                Return Me._pri_state
            End Get
            Set(ByVal value As String)
                If Me._pri_state <> value Then
                    Me._pri_state = value
                End If
            End Set
        End Property
        Public Property pri_zip() As String
            Get
                Return Me._pri_zip
            End Get
            Set(ByVal value As String)
                If Me._pri_zip <> value Then
                    Me._pri_zip = value
                End If
            End Set
        End Property
        Public Property med_signed_flag() As String
            Get
                Return Me._med_signed_flag
            End Get
            Set(ByVal value As String)
                If Me._med_signed_flag <> value Then
                    Me._med_signed_flag = value
                End If
            End Set
        End Property
        Public Property ins_front_att_id() As String
            Get
                Return Me._ins_front_att_id

            End Get
            Set(value As String)
                If Me._ins_front_att_id <> value Then
                    Me._ins_front_att_id = value
                End If
            End Set
        End Property
        Public Property ins_back_att_id() As String
            Get
                Return Me._ins_back_att_id

            End Get
            Set(value As String)
                If Me._ins_back_att_id <> value Then
                    Me._ins_back_att_id = value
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
        Public Property hipaa_flag() As String
            Get
                Return Me._hipaa_flag
            End Get
            Set(ByVal value As String)
                If Me._hipaa_flag <> value Then
                    Me._hipaa_flag = value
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
End Class

