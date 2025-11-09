''========================================================================
'' Purpose : To Import the covid claim file
''
'' Who                          When                      Purpose
''-------------              ----------             --------------------
''Nivetha P                 20-Oct-2021             Initial
''
''Nivetha P                 30-Nov-2021             To change the alt key COVID_HOTEL to COVID_IMPORT for showing groups in covid claim import screen
''
''Kasi Priyanka V           15-Feb-2022             Changed the query in GetHealthCenter and added rcbHealthCenter_OnClientItemsRequested function  
''========================================================================

Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports System.IO
Imports System.Web.Configuration

Partial Class PM_CovidClaimImport
    Inherits System.Web.UI.Page
    Dim strFilePath As String
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        strFilePath = Session("blob_dir")
        imgSearchDx1.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDXCode.ClientID))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String


        query = " SELECT " &
                       " g.grp_num " &
                       " , g.name " &
                       " , g.grp_id " &
                 " FROM " &
                       " groups				            g  " &
                       " JOIN reporting_locations	    rl  ON  ( rl.grp_id = g.grp_id )  " &
                       " JOIN object_class_instances    oi  ON  ( oi.rep_loc_id = rl.rep_loc_id )  " &
                       " JOIN object_class_values    	ov  ON  ( oi.obj_val_id = ov.obj_val_id )  " &
                       " JOIN object_classifications 	oc  ON  ( ov.obj_cls_id = oc.obj_cls_id )  " &
                 " WHERE " &
                      "  oc.name = 'COVID_IMPORT'" &
                      "  AND ov.obj_cls_value = 'YES'" &
                 " ORDER BY " &
                      " g.name "

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daGroup.Fill(dtGroup)

            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHealthCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String

        ' Changed the query to restrict athletic and counseling health centers '
        query = " SELECT " &
                       " hc.hc_id " &
                       " , hc.hc_name " &
                       " , hc.address_1 " &
                       " , hc.address_2 " &
                       " , hc.city " &
                       " , hc.state " &
                       " , hc.zip " &
                       " , hc.hc_npi " &
                 " FROM " &
                       " health_centers hc " &
                 " WHERE " &
                      If(context("GrpID").ToString = "", "", " hc.grp_id = " & context("GrpID").ToString & " ") &
                      " AND hc.counseling_center_flag = 'N'           " &
                      " AND hc.display_flag = 'Y'                     " &
                      " AND hc.athletic_billing_center_flag = 'N'     " &
                 " ORDER BY " &
                       " hc.hc_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daHealthCenter As New OracleDataAdapter(cmd)
        Dim dtHealthCenter As New DataTable()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daHealthCenter.Fill(dtHealthCenter)
            If dtHealthCenter.Rows.Count = 0 Then
                itemData = New RadComboBoxItemData()
                itemData.Text = " No HC "
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            End If
            For Each dtRow As DataRow In dtHealthCenter.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("hc_name").ToString()
                itemData.Value = dtRow("hc_id").ToString()
                itemData.Attributes("hc_name") = dtRow("hc_name").ToString()
                itemData.Attributes("address_1") = dtRow("address_1").ToString()
                itemData.Attributes("address_2") = dtRow("address_2").ToString()
                itemData.Attributes("city") = dtRow("city").ToString()
                itemData.Attributes("state") = dtRow("state").ToString()
                itemData.Attributes("zip") = dtRow("zip").ToString()
                itemData.Attributes("hc_npi") = dtRow("hc_npi").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtHealthCenter.Dispose()
            daHealthCenter.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProvider(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String


        query = " SELECT " &
                       "   pr.pm_res_id 				                pm_res_id " &
                       " , pm_pkg.get_resource_name ( pr.pm_res_id )  	provider_name  " &
                       " , pr.name  last_name " &
                       " , pr.first_name    first_name " &
                       " , pr.middle_initial middle_initial" &
                       " , pr.npi  npi" &
                 " FROM " &
                       " pm_resources   pr " &
                 " WHERE " &
                         " EXISTS ( " &
                                        " SELECT " &
                                            " 1 " &
                                        " FROM " &
                                            " pm_prov_facility_lookup 	ppfl " &
                                        " WHERE " &
                                            " ppfl.pm_res_id = pr.pm_res_id " &
                                            If(context("HcID").ToString = "", "", "AND ppfl.hc_id  = " & context("HcID").ToString & " ") &
                          " ) " &
                 " ORDER BY " &
                       " provider_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProvider As New OracleDataAdapter(cmd)
        Dim dtProvider As New DataTable()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daProvider.Fill(dtProvider)

            For Each dtRow As DataRow In dtProvider.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("provider_name").ToString()
                itemData.Value = dtRow("pm_res_id").ToString()
                itemData.Attributes("last_name") = dtRow("last_name").ToString()
                itemData.Attributes("first_name") = dtRow("first_name").ToString()
                itemData.Attributes("middle_initial") = dtRow("middle_initial").ToString()
                itemData.Attributes("npi") = dtRow("npi").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtProvider.Dispose()
            daProvider.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDiagnosis(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim query As String = ""
        Dim whereType As String = ""
        Dim tableName As String = IIf(context("Combo") = "d", "diagnosis_codes", "pm_center_dx_codes")
        Dim matchstr As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If context("Text") = "Select" Then
            matchstr = ""
        Else
            matchstr = context("Text").ToString.ToUpper.Replace("'", "''")
        End If

        If tableName = "diagnosis_codes" Then
            If context("Type") = "ICD10" Then
                whereType = " AND dc.icd_type='ICD10' "
            End If

            If matchstr <> "" Then
                query = " SELECT dc.dx_id dx_code_id, dc.display_dx_code dx_code, dc.long_description ,dc.display_dx_code || ' - ' || dc.long_description description, dc.icd_type  FROM " & tableName & " dc WHERE ( UPPER (dc.display_dx_code) LIKE '%" & matchstr & "%' OR UPPER (dc.description) LIKE '%" & matchstr & "%') " & whereType & "  ORDER BY dc.display_dx_code"
            End If

        ElseIf tableName = "pm_center_dx_codes" Then
            If matchstr <> "" Then
                query = " SELECT  " &
                        " pcdc.pm_hc_dx_code_id dx_code_id" &
                        " , pcdc.dx_code || ' - ' ||  pcdc.hc_description description " &
                        " , pcdc.dx_code dx_code" &
                        " , pcdc.icd_type " &
                  " FROM " &
                        " pm_center_dx_codes pcdc " &
                  " WHERE " &
                        " pcdc.hc_id = " & context("HcID").ToString &
                        " AND pcdc.icd_type='ICD10' " &
                        " AND ( UPPER (pcdc.dx_code) Like '%" & matchstr & "%' OR UPPER (pcdc.hc_description) LIKE '%" & matchstr & "%' ) " &
                  "ORDER BY " &
                        " pcdc.dx_code"
            End If
        End If


        Dim cmd As New OracleCommand(query, con)
        Dim dataAdapter As New OracleDataAdapter(cmd)
        Dim dataTable As New DataTable()
        Try
            con.Open()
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
                rcbItemData.Text = dataTable.Rows(DataItem)("description").ToString()
                rcbItemData.Value = dataTable.Rows(DataItem)("dx_code_id").ToString()
                rcbItemData.Attributes.Add("dx_code", dataTable.Rows(DataItem)("dx_code").ToString())

                result.Add(rcbItemData)
                DataItem = DataItem + 1
            End While

            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dataTable.Dispose()
            dataAdapter.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub rbImport_click(sender As Object, e As System.EventArgs) Handles rbImport.Click
        Dim fileName As String = ""
        Dim filePath As String = ""
        Dim fName As String = ruDownload.UploadedFiles.Item(0).FileName
            fName = ruDownload.UploadedFiles.Item(0).FileName
            Dim uploasAttachFile As UploadedFile = ruDownload.UploadedFiles.Item(0)
            fileName = fName
            filePath = strFilePath & fName
            uploasAttachFile.SaveAs(filePath, True)
            hfFileName.Value = fName
        ScriptManager.RegisterStartupScript(Page, Me.GetType(), "GetDetails Script", "GetDetails();", True)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function getDetails(ByVal grpNum As String, ByVal name As String, ByVal address1 As String, ByVal address2 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal hcNpi As String, ByVal firstName As String, ByVal lastName As String, ByVal middleInitial As String, ByVal npi As String, ByVal dxCode As String, ByVal hcID As Int64, ByVal pmResID As Int64, ByVal fileName As String) As String
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim BatchId As OracleParameter
        Dim result As String
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("amd_clm_pkg.covid_claim_import", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_NUM", OracleType.VarChar, 10).Value = grpNum
            cmd.Parameters.Add("P_FACILITY_NAME", OracleType.VarChar, 60).Value = name
            cmd.Parameters.Add("P_FACILITY_ADDR", OracleType.VarChar, 55).Value = address1
            cmd.Parameters.Add("P_FACILITY_ADDR_2", OracleType.VarChar, 55).Value = IIf(address2 <> "", address2, DBNull.Value)
            cmd.Parameters.Add("P_FACILITY_CITY", OracleType.VarChar, 30).Value = city
            cmd.Parameters.Add("P_FACILITY_STATE", OracleType.VarChar, 2).Value = state
            cmd.Parameters.Add("P_FACILITY_ZIP", OracleType.VarChar, 15).Value = zip
            cmd.Parameters.Add("P_FACILITY_NPI", OracleType.VarChar, 80).Value = IIf(hcNpi <> "", hcNpi, DBNull.Value)
            cmd.Parameters.Add("P_REND_PROV_FIRST_NAME", OracleType.VarChar, 35).Value = firstName
            cmd.Parameters.Add("P_REND_PROV_LAST_NAME", OracleType.VarChar, 60).Value = lastName
            cmd.Parameters.Add("P_REND_PROV_MIDDLE_NAME", OracleType.VarChar, 25).Value = IIf(middleInitial <> "", middleInitial, DBNull.Value)
            cmd.Parameters.Add("P_REND_PROV_NPI", OracleType.VarChar, 80).Value = IIf(npi <> "", npi, DBNull.Value)
            cmd.Parameters.Add("P_FIRST_DIAG_CD", OracleType.VarChar, 10).Value = dxCode
            cmd.Parameters.Add("P_HC_ID", OracleType.Number).Value = hcID
            cmd.Parameters.Add("P_PM_RES_ID", OracleType.Number).Value = pmResID
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 400).Value = fileName
            BatchId = New OracleParameter("P_COV_CLM_BCH_ID", OracleType.Number, 10)
            BatchId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(BatchId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "Batch Created Successfully. Batch Id " & "-" & BatchId.Value
            Else
                result = "Problem while uploading.Please contact Administrator"
            End If

        Catch ex As Exception
            result = "Problem while uploading.Please contact Administrator"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

End Class
