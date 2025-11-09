'=====================================================================================
'' Purpose : To query the Charge Posted Claims.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik               05-Aug-2015           Initial
''  
''  Karthik               09-Sep-2015           Changed raddateinput tabindex, restricted enter key.
''
'' Prasanna               09-Oct-2015           Added Page_Unload Event  
''
'' Vijayalakshmi           02-Nov-2015           Refresh text set as empty
''
'' Vijayalakshmi           06-Nov-2015           Added grp_id parameter in get_carrier_name() 
''
'' Vigneshwari            02-Dec-2015           Added Carrier Address Columns
''
'' Vigneshwari            17-Dec-2015           Added new column Type,and Changes filter condition in rgChargePostingQuery  PreRender event
''
'' Jaiyanthi              01-Jan-2016           Query-Modified-BindCharPostQryGrid-Reason: To show claims posted in AMD
''
'' Vigneshwari            21-Jan-2015           Query Changed for allocation type writeoff also included in payment_type - PAYMENT
''
'' Jaiyanthi              16-Feb-2016           Changed Query BindCharPostQryGrid() for getting Carrier Name.
''
'' Jaiyanthi               11-Mar-2016          Changed Query BindCharPostQryGrid() for getting  ChargeAmount
''
'' Palani R               26-Jul-2016           Changed Excel Format Xlsx and add <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
''
'' Shabitha S             09-Nov-2016           Changed Date Format for filters.
''
'' Shabitha S             20-Dec-2016           Added F8 option.
'' 
'' Vignesh Babu.S.S       27-Feb-2017           To change entire page to client side.
''
'' Priyanka C.S.          17-Jan-2018           Change the pagesize 100 into 200.
'' 
'' Monica B               20-Feb-2019           To Add Payment Type Column.
'' 
'' Monica B               28-Feb-2019           To Add Payment Type Column for Excel Option.
''
'' Monica B               26-Aug-2019           Changed destination format as xlsx instead of xls
''
'' Nagalakshmi K          09-Apr-2021           ChargePostingQuery report Calling path via ReportsWS webservice.
'' , Divyaeswari R
'===============================================================================================================================

Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Configuration
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data
Imports System.IO
Imports Telerik.Reporting
Imports Telerik.ReportViewer
Imports Telerik.ReportViewer.WebForms
Imports System.Xml

Partial Class PM_ChargePostingQuery
    Inherits System.Web.UI.Page
    Dim rvCPOSQReport As New ReportViewer()
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        rcbGroup.AutoPostBack = False
        rcbGroup.Style.Add("width", "100%")
        rcbGroup.TabIndex = 1
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rbGetClaimPosting.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetHealthCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_ConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT                                        " & _
                "       hc.hc_id                                " & _
                "       ,hc.hc_name                             " & _
                " From                                          " & _
                "       health_centers hc                       " & _
                " WHERE                                         " & _
                "       hc.grp_id= " & context("GrpID") & "     " & _
                " ORDER BY                                      " & _
                "       hc.hc_name "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("hc_name").ToString()
                itemData.Value = dtRow("hc_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()


        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindCharPostQryGrid(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal hc_id As String, ByVal fromDate As String, ByVal toDate As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ChargePostingQuery)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer
        Dim ChargePostingQuery As New System.Collections.Generic.List(Of ChargePostingQuery)
        Dim l_ChargePostingQuery As New ChargePostingQuery
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ChargePostingQuery.ErrMsg = "Session Expired"
            ChargePostingQuery.Add(l_ChargePostingQuery)
            Return ChargePostingQuery
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        fromDate = Format(Convert.ToDateTime(fromDate), "dd-MMM-yyyy")
        toDate = Format(Convert.ToDateTime(toDate), "dd-MMM-yyyy")

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "ALLOCATION_DATE" Or expression.FieldName = "DOS" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName <> "ALLOCATION_DATE" And expression.FieldName <> "DOS" Then
                expression.FieldName = "UPPER(" + expression.FieldName + ")"
            End If

            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpVal = wsAccount.GetFilterExpression(expression)

            If filterExpVal <> "" Then
                If expression.FieldName.Contains("AMOUNT") Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.Replace("'", "")
                Else
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " payment_type DESC, allocation_date, dos, amd_clm_hdr_id, entered_prc_code ", sortExpression & " ,amd_clm_hdr_id ")

        Try
            query = "   SELECT                                                                                          " &
                    "           r.*                                                                                     " &
                    "           , SUM(amount) OVER () total_amt                                                         " &
                    "   FROM (                                                                                          " &
                    "           SELECT                                                                                  " &
                    "               q.*                                                                                 " &
                    "               , Count(*) OVER() chargePostingQueryRowCount                                        " &
                    "               , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                 " &
                    "           FROM (                                                                                  " &
                    "                   SELECT                                                                          " &
                    "                       ach.amd_clm_hdr_id                                amd_clm_hdr_id            " &
                    "                       , acd.entered_prc_code                            entered_prc_code          " &
                    "                       , arcd.allocation_code                            allocation_code           " &
                    "                       , arcd.amount                                     amount                    " &
                    "                       , arcd.amd_rec_clm_det_id                         amd_rec_clm_det_id        " &
                    "                       , TRUNC(arcd.allocation_date)                     allocation_date           " &
                    "                       , TRUNC(ach.dos)                                  dos                       " &
                    "                       , (NVL(acd.units, 1) * NVL(acd.amount_charged, 0))amount_charged            " &
                    "                       , pm_pkg.get_student_name(ach.stu_id)             student_name              " &
                    "                       , pm_pkg.get_resource_name(ach.orig_pm_res_id)    provider_name             " &
                    "                       , hc.hc_name                                                                " &
                    "                       , NVL(pic.vivature_payer_desc, ic.carrier_name)   Carrier_Name              " &
                    "                       , NVL(pic.address_1, ic.address_1)                Address_1                 " &
                    "                       , NVL(pic.address_2, ic.address_2)                Address_2                 " &
                    "                       , NVL(pic.city, ic.city)                          City                      " &
                    "                       , NVL(pic.addr_state, ic.state)                   CarState                  " &
                    "                       , NVL(pic.zip, ic.zip)                            Zip                       " &
                    "                       , 'PAYMENT'                                       payment_type              " &
                    "                       , (select payment_type from pm_receipts pr where pr.pm_rec_id = arcd.pm_rec_id)  Type " &
                    "                   FROM                                                                            " &
                    "                       amd_claim_hdrs                    ach                                       " &
                    "                       JOIN amd_claim_details            acd       On(acd.amd_clm_hdr_id=ach.amd_clm_hdr_id)     " &
                    "                       JOIN amd_receipt_claim_details    arcd      On(arcd.amd_clm_det_id=acd.amd_clm_det_id)    " &
                    "                       JOIN health_centers               hc        On(hc.hc_id=ach.hc_id)                        " &
                    "                       JOIN group_amd_billing_info       gabi      On(gabi.grp_id = hc.grp_id)                   " &
                    "                       LEFT JOIN insurance_carriers      ic        On(ic.ins_car_id = ach.last_sent_ins_car_id ) " &
                    "                       LEFT JOIN pm_insurance_carriers   pic       On(pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id And gabi.bill_through_amd_flag = 'N')  " &
                    "                   WHERE                                               " &
                    "                       ach.hc_id IN (" & hc_id & ")                    " &
                    "                       AND                                             " &
                    "                           (                                           " &
                    "                               arcd.allocation_type = 'PAYMENT'        " &
                    "                               OR                                      " &
                    "                               ( arcd.allocation_type = 'WRITEOFF' AND arcd.allocation_code = '100' )  " &
                    "                           )                                           " &
                    "                       AND arcd.amount <> 0                            " &
                    "                       AND TRUNC(arcd.allocation_date) BETWEEN '" & fromDate & "' AND '" & toDate & "'" &
                    "                   UNION ALL                                                   " &
                    "                       SELECT                                                  " &
                    "                           ach.amd_clm_hdr_id           amd_clm_hdr_id         " &
                    "                           , NULL                        entered_prc_code      " &
                    "                           , NULL                        allocation_code       " &
                    "                           , acep.excess_amount          amount                " &
                    "                           , NULL                        amd_rec_clm_det_id    " &
                    "                           , TRUNC(acep.posted_date)     allocation_date       " &
                    "                           , TRUNC(ach.dos)              dos                   " &
                    "                           , ( SELECT  acr.billed FROM amd_claim_recons acr WHERE acr.amd_clm_hdr_id = ach.amd_clm_hdr_id )            amount_charged " &
                    "                                       , pm_pkg.get_student_name(ach.stu_id)             student_name      " &
                    "                                       , pm_pkg.get_resource_name(ach.orig_pm_res_id)    provider_name     " &
                    "                                       , hc.hc_name                                                        " &
                    "                                       , NVL(pic.vivature_payer_desc, ic.carrier_name)   Carrier_Name      " &
                    "                                       , NVL(pic.address_1, ic.address_1)                Address_1         " &
                    "                                       , NVL(pic.address_2, ic.address_2)                Address_2         " &
                    "                                       , NVL(pic.city, ic.city)                          City              " &
                    "                                       , NVL(pic.addr_state, ic.state)                   CarState 	        " &
                    "                                       , NVL(pic.zip, ic.zip)                            Zip               " &
                    "                                       , 'EXCESS'                                        payment_type      " &
                    "                                       , (select payment_type from pm_receipts pr where pr.pm_rec_id = acep.pm_rec_id)             Type " &
                    "                               FROM                                                                        " &
                    "                                       amd_claim_hdrs			        ach                                 " &
                    "                                       JOIN amd_clm_excess_pymts	    acep	ON ( acep.amd_clm_hdr_id = ach.amd_clm_hdr_id )     " &
                    "                                       JOIN health_centers		        hc	    ON ( hc.hc_id=ach.hc_id )                           " &
                    "                                       JOIN group_amd_billing_info	    gabi	ON ( gabi.grp_id = hc.grp_id )                      " &
                    "                                       LEFT JOIN insurance_carriers	ic	    ON ( ic.ins_car_id = ach.last_sent_ins_car_id )     " &
                    "                                       LEFT JOIN pm_insurance_carriers	pic	    ON ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' )   " &
                    "                               WHERE                                   " &
                    "                                       ach.hc_id IN (" & hc_id & ")    " &
                    "                                       AND TRUNC(acep.posted_date) BETWEEN '" & fromDate & "' AND '" & toDate & "'" &
                    "               ) q  WHERE 1=1 " & l_filterExp.ToUpper &
                    "       )r WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_ChargePostingQuery = New ChargePostingQuery
                l_ChargePostingQuery.payment_type = dr("payment_type").ToString
                l_ChargePostingQuery.Type = dr("Type").ToString
                l_ChargePostingQuery.AMD_CLM_HDR_ID = dr("AMD_CLM_HDR_ID").ToString
                l_ChargePostingQuery.ENTERED_PRC_CODE = dr("ENTERED_PRC_CODE").ToString
                l_ChargePostingQuery.AMOUNT_CHARGED = String.Format("{0:n2}", dr("AMOUNT_CHARGED"))
                l_ChargePostingQuery.ALLOCATION_CODE = dr("ALLOCATION_CODE").ToString
                l_ChargePostingQuery.AMOUNT = String.Format("{0:n2}", dr("AMOUNT"))
                l_ChargePostingQuery.ALLOCATION_DATE = Format(dr("ALLOCATION_DATE"), "MM-dd-yyyy")
                l_ChargePostingQuery.DOS = Format(dr("DOS"), "MM-dd-yyyy")
                l_ChargePostingQuery.STUDENT_NAME = dr("STUDENT_NAME").ToString
                l_ChargePostingQuery.CARRIER_NAME = dr("CARRIER_NAME").ToString
                l_ChargePostingQuery.HC_NAME = dr("HC_NAME").ToString
                l_ChargePostingQuery.PROVIDER_NAME = dr("PROVIDER_NAME").ToString
                l_ChargePostingQuery.Address_1 = dr("Address_1").ToString
                l_ChargePostingQuery.Address_2 = dr("Address_2").ToString
                l_ChargePostingQuery.CarState = dr("CarState").ToString
                l_ChargePostingQuery.City = dr("City").ToString
                l_ChargePostingQuery.Zip = dr("Zip").ToString
                l_ChargePostingQuery.chargePostingQueryRowCount = dr("chargePostingQueryRowCount").ToString
                l_ChargePostingQuery.total_amt = String.Format("{0:n2}", dr("total_amt"))
                l_ChargePostingQuery.ErrMsg = "SUCCESS"
                ChargePostingQuery.Add(l_ChargePostingQuery)
            Next

        Catch ex As Exception
            l_ChargePostingQuery = New ChargePostingQuery
            l_ChargePostingQuery.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ChargePostingQuery.Add(l_ChargePostingQuery)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ChargePostingQuery

    End Function

    Public Class ChargePostingQuery
        Private _payment_type As String
        Private _Type As String
        Private _AMD_CLM_HDR_ID As Int32
        Private _ENTERED_PRC_CODE As String
        Private _AMOUNT_CHARGED As String
        Private _ALLOCATION_CODE As String
        Private _AMOUNT As String
        Private _ALLOCATION_DATE As String
        Private _DOS As String
        Private _STUDENT_NAME As String
        Private _CARRIER_NAME As String
        Private _HC_NAME As String
        Private _PROVIDER_NAME As String
        Private _Address_1 As String
        Private _Address_2 As String
        Private _City As String
        Private _CarState As String
        Private _Zip As String
        Private _chargePostingQueryRowCount As Integer
        Private _total_amt As String
        Private _ErrMsg As String

        Public Property payment_type As String
            Get
                Return Me._payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property

        Public Property Type As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property

        Public Property AMD_CLM_HDR_ID As Int32
            Get
                Return _AMD_CLM_HDR_ID
            End Get
            Set(ByVal value As Int32)
                If Me._AMD_CLM_HDR_ID <> value Then
                    Me._AMD_CLM_HDR_ID = value
                End If
            End Set
        End Property

        Public Property ENTERED_PRC_CODE As String
            Get
                Return Me._ENTERED_PRC_CODE
            End Get
            Set(ByVal value As String)
                If Me._ENTERED_PRC_CODE <> value Then
                    Me._ENTERED_PRC_CODE = value
                End If
            End Set
        End Property

        Public Property AMOUNT_CHARGED As String
            Get
                Return Me._AMOUNT_CHARGED
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT_CHARGED <> value Then
                    Me._AMOUNT_CHARGED = value
                End If
            End Set
        End Property

        Public Property ALLOCATION_CODE As String
            Get
                Return Me._ALLOCATION_CODE
            End Get
            Set(ByVal value As String)
                If Me._ALLOCATION_CODE <> value Then
                    Me._ALLOCATION_CODE = value
                End If
            End Set
        End Property

        Public Property AMOUNT As String
            Get
                Return Me._AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
                End If
            End Set
        End Property

        Public Property ALLOCATION_DATE As String
            Get
                Return Me._ALLOCATION_DATE
            End Get
            Set(ByVal value As String)
                If Me._ALLOCATION_DATE <> value Then
                    Me._ALLOCATION_DATE = value
                End If
            End Set
        End Property

        Public Property DOS As String
            Get
                Return Me._DOS
            End Get
            Set(ByVal value As String)
                If Me._DOS <> value Then
                    Me._DOS = value
                End If
            End Set
        End Property

        Public Property STUDENT_NAME As String
            Get
                Return Me._STUDENT_NAME
            End Get
            Set(ByVal value As String)
                If Me._STUDENT_NAME <> value Then
                    Me._STUDENT_NAME = value
                End If
            End Set
        End Property

        Public Property CARRIER_NAME As String
            Get
                Return Me._CARRIER_NAME
            End Get
            Set(ByVal value As String)
                If Me._CARRIER_NAME <> value Then
                    Me._CARRIER_NAME = value
                End If
            End Set
        End Property

        Public Property HC_NAME As String
            Get
                Return Me._HC_NAME
            End Get
            Set(ByVal value As String)
                If Me._HC_NAME <> value Then
                    Me._HC_NAME = value
                End If
            End Set
        End Property

        Public Property PROVIDER_NAME As String
            Get
                Return Me._PROVIDER_NAME
            End Get
            Set(ByVal value As String)
                If Me._PROVIDER_NAME <> value Then
                    Me._PROVIDER_NAME = value
                End If
            End Set
        End Property

        Public Property Address_1 As String
            Get
                Return Me._Address_1
            End Get
            Set(ByVal value As String)
                If Me._Address_1 <> value Then
                    Me._Address_1 = value
                End If
            End Set
        End Property

        Public Property Address_2 As String
            Get
                Return Me._Address_2
            End Get
            Set(ByVal value As String)
                If Me._Address_2 <> value Then
                    Me._Address_2 = value
                End If
            End Set
        End Property

        Public Property City As String
            Get
                Return Me._City
            End Get
            Set(ByVal value As String)
                If Me._City <> value Then
                    Me._City = value
                End If
            End Set
        End Property

        Public Property CarState As String
            Get
                Return Me._CarState
            End Get
            Set(ByVal value As String)
                If Me._CarState <> value Then
                    Me._CarState = value
                End If
            End Set
        End Property

        Public Property Zip As String
            Get
                Return Me._Zip
            End Get
            Set(ByVal value As String)
                If Me._Zip <> value Then
                    Me._Zip = value
                End If
            End Set
        End Property

        Public Property chargePostingQueryRowCount As Integer
            Get
                Return Me._chargePostingQueryRowCount
            End Get
            Set(ByVal value As Integer)
                If Me._chargePostingQueryRowCount <> value Then
                    Me._chargePostingQueryRowCount = value
                End If
            End Set
        End Property

        Public Property total_amt As String
            Get
                Return Me._total_amt
            End Get
            Set(ByVal value As String)
                If Me._total_amt <> value Then
                    Me._total_amt = value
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunChargePostingQueryReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ChargePostingQuery", param, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
