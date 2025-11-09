'=====================================================================
'' Purpose : Generate IRS upload XML
''
''   Who                         When              Purpose
'' ---------                 -----------       ---------------
'' Dhamu                3-May-2016        Initial 
''
'' Dhamu                11-May-2016      Fixed grid height based on browser size
''
'' Dhamu                03-Jun-2016     Changed Column size for P_UPLOAD_RCPT_ID, P_IRS_STATUS
''
'' Dhamu                04-Jun-2016     Added reporting_location table for getting group
''
'' Dhamu                07-Jun-2016     Showing grp_num insead of Rep_loc_code
''
'' Malathy              28-Jun-2016     Added filter for ACA Batches grid
''
'' Malathy              29-Jun-2016     Grid Created changes 
''
'' Dhamu                22-Jul-2016     Added upload Acknowledgement feature
''
'' Arantxa              13-Sep-2016       Added Style Sheet
''
'' Dhamu                09-Nov-2016     Changed the way to download file because of file size mismatch
''
'' Malathy              22-Nov-2016     Changed into tab view and added 2 new grids(rgbatchGrp,rgBatches) 
''
'' Malathy              23-Nov-2016     To restrict the record based on irs status (rgGroup Query changes).
''
'' Dhamu            13-Jan-2017         Fixed download file issue
''
'' Malathy              15-Mar-2017     Procedure changed for Create multiple batches( both 1094 and 1095 )
''
'' Dhamu                31-Mar-2017     Added feature for Correction and Replacement
''
'' Malathy              03-Apr-2017     Changed form_type_code column to form_type in rgACABatches,rgBatches grid
''
'' Dhamu                05-Apr-2017     Changed Query for getting batch grid
''
'''' Dhamu                07-Apr-2017     Changed Query for getting batch grid
''
'' Dhamu                26-Apr-2017     Changed Query for getting batch grid
''
'' Divya V              03-Mar-2020     Cloud Migration - Changed Varchar as char with size 2000 
''
'' Sangeetha K,         31-Mar-2020     Changes for statewise reporting
'' Divya S.R            
''
'' Sangeetha K          06-26-2020      ACA Reporting for DC.
''
'' Sangeetha K          06-26-2020      To change condition to send original 
'--------------------------------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Net
Imports System.Web.Services
Imports System.Xml
Imports System.Security.Cryptography
Imports System.Collections.Generic

Partial Class Groups_ACAuploadIRS
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As OracleCommand
    Public errMsg, detailFileName, manifestFileName, acaUplIrsBchId, errManifestMsg As New OracleParameter
    Dim da As New OracleDataAdapter
    Dim InitialDs, ds As New DataSet

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsYear.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsGroup.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsACABatches.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBatchGroup.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBatGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsbatches.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rwIRSErrors.VisibleOnPageLoad = False
        'getIRSuploadXML()

    End Sub

    Protected Sub rgGroup_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGroup.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgGroup.AllowFilteringByColumn = True
            ClearFilterExpression(rgGroup)
            rgGroup.Rebind()
            TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGroup.AllowFilteringByColumn = False
            rgGroup.Rebind()
            TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGroup)
        End If
    End Sub

    Protected Sub rgGroup_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGroup.ItemDataBound
        'If TypeOf e.Item Is GridDataItem Then
        '    Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
        '    If rcbACAForm.SelectedValue = "1094_1095_B" Then
        '        item("FormCnt").Text = DataBinder.Eval(item.DataItem, "a95b_cnt").ToString
        '    ElseIf rcbACAForm.SelectedValue = "1094_1095_C" Then
        '        item("FormCnt").Text = DataBinder.Eval(item.DataItem, "a95c_cnt").ToString
        '    End If
        'End If
        'If TypeOf e.Item Is GridHeaderItem Then
        '    Dim headerItem As GridHeaderItem = TryCast(e.Item, GridHeaderItem)
        '    Dim AllSelectChkBox As CheckBox = DirectCast(headerItem("ClinetSelectColumn").Controls(0), CheckBox)
        '    AllSelectChkBox.Visible = False
        'End If

        'Dim lnkSub1095Count As LinkButton = TryCast(e.Item.FindControl("lnkSub1095Count"), LinkButton)
        'lnkSub1095Count.Attributes.Add("Rowindex", e.Item.ItemIndex)
    End Sub

    Protected Sub rgGroup_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGroup.PreRender
        'To Hide/Show filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgGroup.AllowFilteringByColumn Then
                TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgGroup.AllowFilteringByColumn Then
                TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rcbYear_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbYear.SelectedIndexChanged
        lnkACAUplaod.Text = ""
        lnkManifest.Text = ""
        'rcbACAForm.ClearSelection()

        If rtsACA.SelectedTab.Value = "ACAGroup" Then
            rgGroup.Rebind()
        ElseIf rtsACA.SelectedTab.Value = "ACABatches" Then
            rgACABatches.Rebind()
        ElseIf rtsACA.SelectedTab.Value = "GroupBatchInfo" Then
            rgbatchGrp.Rebind()
        End If

    End Sub

    Protected Sub lnkACAUplaod_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkACAUplaod.Click
        DownloadFile(lnkACAUplaod.Text)
    End Sub

    Protected Sub lnkManifest_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkManifest.Click
        Try
            DownloadFile(lnkManifest.Text)
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        End Try
    End Sub

    Public Sub DownloadFile(ByVal fileName As String)

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & fileName)

        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileName, 4) = ".PDF") Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & fileName) Then
            HttpContext.Current.Response.TransmitFile(Session("blob_dir") & fileName)
        End If

        HttpContext.Current.Response.End()


    End Sub

    'Protected Sub rcbACAForm_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbACAForm.SelectedIndexChanged
    '    lnkACAUplaod.Text = ""
    '    lnkManifest.Text = ""

    '    If rtsACA.SelectedTab.Value = "ACAGroup" Then
    '        rgGroup.Rebind()
    '    ElseIf rtsACA.SelectedTab.Value = "ACABatches" Then
    '        rgACABatches.Rebind()
    '    ElseIf rtsACA.SelectedTab.Value = "GroupBatchInfo" Then
    '        rgbatchGrp.Rebind()
    '    End If

    'End Sub

    Protected Sub rbACAUploadTemp_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbACAUploadTemp.Click
        Dim l_aca_rep_info_id As String = ""
        Try
            Dim doc As New XmlDocument
            Dim docNode As XmlNode = doc.CreateXmlDeclaration("1.0", "UTF-8", "")
            doc.AppendChild(docNode)

            Dim acaHeader As XmlNode = doc.CreateElement("ACA")
            doc.AppendChild(acaHeader)

            For Each rgGrp As GridDataItem In rgGroup.SelectedItems
                l_aca_rep_info_id = rgGrp.GetDataKeyValue("aca_rep_info_id").ToString
                Dim ACARepInfoID As XmlNode = doc.CreateElement("ACARepInfoID")
                ACARepInfoID.AppendChild(doc.CreateTextNode(l_aca_rep_info_id))
                acaHeader.AppendChild(ACARepInfoID)

            Next
            con.Open()
            cmd = New OracleCommand("aca_irs_upl_pkg.aca_gen_temp_grp_xml", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FORM_TYPE_CODE", OracleType.VarChar, 10).Value = rgGroup.MasterTableView.Items.Item(rgGroup.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number, 10).Value = rcbYear.SelectedValue
            cmd.Parameters.Add("P_ACA_REP_INFO_ID_XML", OracleType.VarChar, 4000).Value = doc.InnerXml.ToString
            'cmd.Parameters.Add("P_ACA_UPL_IRS_BCH_ID", OracleType.VarChar, 10).Value = ""
            'cmd.Parameters.Add("P_UPLOAD_RCPT_ID", OracleType.VarChar, 10).Value = ""
            'cmd.Parameters.Add("P_IRS_STATUS", OracleType.VarChar, 10).Value = ""
            'cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = "CREATE"
            detailFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            detailFileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(detailFileName)
            manifestFileName = New OracleParameter("P_MANIFEST_FILE", OracleType.Char, 2000)
            manifestFileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(manifestFileName)
            acaUplIrsBchId = New OracleParameter("P_ACA_UPL_IRS_BCH_ID", OracleType.Char, 2000)
            acaUplIrsBchId.Direction = Data.ParameterDirection.InputOutput
            acaUplIrsBchId.Value = ""
            cmd.Parameters.Add(acaUplIrsBchId)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()

            detailFileName.Value = detailFileName.Value.ToString().Trim()
            manifestFileName.Value = manifestFileName.Value.ToString().Trim()
            acaUplIrsBchId.Value = acaUplIrsBchId.Value.ToString().Trim()
            errMsg.Value = errMsg.Value.ToString().Trim()

            If errMsg.Value = "SUCCESS" Then
                lblCheckSumMD5.Text = "CheckSumMD5: <b>" & GetHashFromFile(Session("blob_dir") & detailFileName.Value, Algorithms.MD5) & "</b>"

                lnkACAUplaod.Text = detailFileName.Value.ToString
                lnkManifest.Text = manifestFileName.Value.ToString
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If


        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbACAUploadAll_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbACAUploadAll.Click
        Dim l_aca_rep_info_id As String = ""
        Dim l_form_type As String = ""
        Dim l_upload_type As String = ""
        Dim l_last_aca_upl_irs_bch_id As String = ""
        Dim l_state_code As String = ""

        Try
            Dim doc As New XmlDocument
            Dim docNode As XmlNode = doc.CreateXmlDeclaration("1.0", "UTF-8", "")
            doc.AppendChild(docNode)

            Dim aca As XmlNode = doc.CreateElement("ACA")
            doc.AppendChild(aca)

            For Each rgGrp As GridDataItem In rgGroup.SelectedItems
                Dim acaHeader As XmlNode = doc.CreateElement("ACARepInfo")
                aca.AppendChild(acaHeader)
                l_aca_rep_info_id = rgGrp.GetDataKeyValue("aca_rep_info_id").ToString
                Dim ACARepInfoID As XmlNode = doc.CreateElement("ACARepInfoID")
                ACARepInfoID.AppendChild(doc.CreateTextNode(l_aca_rep_info_id))
                acaHeader.AppendChild(ACARepInfoID)
                'l_form_type = rgGrp.GetDataKeyValue("form_value").ToString
                l_form_type = rgGrp("form_text").Text
                Dim FormType As XmlNode = doc.CreateElement("FormType")
                FormType.AppendChild(doc.CreateTextNode(l_form_type))
                acaHeader.AppendChild(FormType)
                l_upload_type = rgGrp.GetDataKeyValue("upload_for").ToString
                Dim UploadType As XmlNode = doc.CreateElement("UploadType")
                UploadType.AppendChild(doc.CreateTextNode(l_upload_type))
                acaHeader.AppendChild(UploadType)
                l_last_aca_upl_irs_bch_id = rgGrp.GetDataKeyValue("last_aca_upl_irs_bch_id").ToString
                Dim LastBchID As XmlNode = doc.CreateElement("LastBchID")
                LastBchID.AppendChild(doc.CreateTextNode(l_last_aca_upl_irs_bch_id))
                acaHeader.AppendChild(LastBchID)
                l_state_code = rgGrp.GetDataKeyValue("state_code").ToString
                Dim StateCode As XmlNode = doc.CreateElement("StateCode")
                StateCode.AppendChild(doc.CreateTextNode(l_state_code))
                acaHeader.AppendChild(StateCode)
            Next

            con.Open()
            cmd = New OracleCommand("aca_irs_upl_pkg.aca_irs_upl_wrapper", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ACA_REP_INFO_XML", OracleType.VarChar, 4000).Value = doc.InnerXml.ToString
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number, 10).Value = rcbYear.SelectedValue
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            Else
                rgGroup.Rebind()
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        'uploadDetailXML(rgGroup.MasterTableView.Items.Item(rgGroup.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString, doc.InnerXml.ToString, "", "", "", "CREATE", "")
        'If errMsg.Value = "SUCCESS" Then
        '    Dim l_CheckSumMD5 As String = GetHashFromFile(Session("blob_dir") & detailFileName.Value, Algorithms.MD5)
        '    uploadManifestXML(acaUplIrsBchId.Value, IIf(rgGroup.MasterTableView.Items.Item(rgGroup.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString = "B_FORMS", "1094B", "1094C"), l_CheckSumMD5)
        '    If errManifestMsg.Value = "SUCCESS" Then
        '        'lnkACAUplaod.Text = detailFileName.Value.ToString
        '        'lnkManifest.Text = manifestFileName.Value.ToString
        '        ramACAUpload.Alert("Batch - " + acaUplIrsBchId.Value + " submitted successfully")
        '        rgGroup.Rebind()
        '        rgACABatches.Rebind()
        '        rgACABatches.Items(0).Selected = True
        '    Else
        '        RadAjaxManager.GetCurrent(Me.Page).Alert(errManifestMsg.Value.ToString.Replace("""", "'"))
        '    End If
        'Else
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
        'End If

        'Catch ex As Exception
        '    If ex.Message IsNot Nothing Then
        '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        '    Else
        '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
        '    End If
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
    End Sub

    Private Sub uploadDetailXML(ByVal form As String, ByVal AcaRepInfoXML As String, ByVal AcaUploadIrsBchId As String, ByVal UploadReceiptId As String, ByVal Status As String, ByVal Mode As String, ByVal IrsACKFileName As String)
        Try
            con.Open()
            cmd = New OracleCommand("aca_irs_upl_pkg.aca_mng_irs_upload", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FORM_TYPE_CODE", OracleType.VarChar, 10).Value = form
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number, 10).Value = rcbYear.SelectedValue
            cmd.Parameters.Add("P_ACA_REP_INFO_ID_XML", OracleType.VarChar, 4000).Value = AcaRepInfoXML
            'cmd.Parameters.Add("P_ACA_UPL_IRS_BCH_ID", OracleType.VarChar, 10).Value = acaUplIrsBchId
            cmd.Parameters.Add("P_UPLOAD_RCPT_ID", OracleType.VarChar, 60).Value = UploadReceiptId
            cmd.Parameters.Add("P_ACK_FILE_NAME", OracleType.VarChar, 255).Value = IrsACKFileName
            cmd.Parameters.Add("P_IRS_STATUS", OracleType.VarChar, 40).Value = Status
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 40).Value = Mode
            detailFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            detailFileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(detailFileName)
            acaUplIrsBchId = New OracleParameter("P_ACA_UPL_IRS_BCH_ID", OracleType.Char, 2000)
            acaUplIrsBchId.Direction = Data.ParameterDirection.InputOutput
            acaUplIrsBchId.Value = AcaUploadIrsBchId
            cmd.Parameters.Add(acaUplIrsBchId)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            detailFileName.Value = detailFileName.Value.ToString().Trim()
            acaUplIrsBchId.Value = acaUplIrsBchId.Value.ToString().Trim()
            errMsg.Value = errMsg.Value.ToString().Trim()

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Private Sub uploadManifestXML(ByVal AcaUploadIrsBchId As String, ByVal acaForm As String, ByVal md5CheckSum As String)
        Try
            con.Open()
            cmd = New OracleCommand("aca_irs_upl_pkg.aca_manifest_hdr_xml", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ACA_UPL_IRS_BCH_ID", OracleType.VarChar, 10).Value = AcaUploadIrsBchId
            cmd.Parameters.Add("P_FORM", OracleType.VarChar, 10).Value = acaForm
            cmd.Parameters.Add("P_MD5_CHECKSUM", OracleType.VarChar, 60).Value = md5CheckSum
            manifestFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            manifestFileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(manifestFileName)
            errManifestMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errManifestMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errManifestMsg)
            cmd.ExecuteNonQuery()
            manifestFileName.Value = manifestFileName.Value.ToString().Trim()
            errManifestMsg.Value = errManifestMsg.Value.ToString().Trim()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub
    Private Sub getIRSuploadXML()

        InitialDs.ReadXml("")

        Dim dts As New DataTable
        dts.Columns.Add("SubmissionId", String.Empty.GetType)
        dts.Columns.Add("TaxYr", String.Empty.GetType)
        dts.Columns.Add("Line18", String.Empty.GetType)
        dts.Columns.Add("Line19", String.Empty.GetType)
        dts.Columns.Add("Line20", String.Empty.GetType)
        dts.Columns.Add("Line21", String.Empty.GetType)
        dts.Columns.Add("Line22A", String.Empty.GetType)
        dts.Columns.Add("Line22B", String.Empty.GetType)
        dts.Columns.Add("Line22C", String.Empty.GetType)
        dts.Columns.Add("Line22D", String.Empty.GetType)
        dts.Columns.Add("Form1094CUpstreamDetail_Id", String.Empty.GetType)
        Dim drs As Data.DataRow
        For RowIndex As Integer = 0 To InitialDs.Tables(0).Rows.Count - 1
            drs = dts.NewRow()
            drs("SubmissionId") = InitialDs.Tables(0).Rows(RowIndex).Item("SubmissionId").ToString
            drs("TaxYr") = InitialDs.Tables(0).Rows(RowIndex).Item("TaxYr").ToString
            drs("Line18") = InitialDs.Tables(0).Rows(RowIndex).Item("TotalForm1095CALEMemberCnt").ToString
            drs("Line19") = InitialDs.Tables(0).Rows(RowIndex).Item("AuthoritativeTransmittalInd").ToString
            drs("Line20") = InitialDs.Tables(0).Rows(RowIndex).Item("TotalForm1095CALEMemberCnt").ToString
            drs("Line21") = InitialDs.Tables(0).Rows(RowIndex).Item("AggregatedGroupMemberCd").ToString
            drs("Line22A") = InitialDs.Tables(0).Rows(RowIndex).Item("QualifyingOfferMethodInd").ToString
            drs("Line22B") = InitialDs.Tables(0).Rows(RowIndex).Item("QlfyOfferMethodTrnstReliefInd").ToString
            drs("Line22C") = InitialDs.Tables(0).Rows(RowIndex).Item("Section4980HReliefInd").ToString
            drs("Line22D") = InitialDs.Tables(0).Rows(RowIndex).Item("NinetyEightPctOfferMethodInd").ToString
            drs("Form1094CUpstreamDetail_Id") = InitialDs.Tables(0).Rows(RowIndex).Item("Form1094CUpstreamDetail_Id").ToString
            dts.Rows.Add(drs)
        Next
        ' rgIRSuploadXML.DataSource = dts
        ' rgIRSuploadXML.DataBind()
    End Sub

    Public Shared Function GetHashFromFile(ByVal fileName As String, ByVal algorithm As HashAlgorithm) As String
        Using stream = New BufferedStream(File.OpenRead(fileName), 100000)
            Return BitConverter.ToString(algorithm.ComputeHash(stream)).Replace("-", String.Empty)
        End Using
    End Function

    Public NotInheritable Class Algorithms
        Private Sub New()
        End Sub
        Public Shared ReadOnly MD5 As HashAlgorithm = New MD5CryptoServiceProvider()
    End Class

    Protected Sub rgACABatches_DeleteCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACABatches.DeleteCommand
        Dim AcaUplIrsBchId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_upl_irs_bch_id").ToString
        uploadDetailXML(rgACABatches.MasterTableView.Items.Item(rgACABatches.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString, "", AcaUplIrsBchId, "", "", "DELETE", "")
        If errMsg.Value = "SUCCESS" Then
            rgGroup.Rebind()
            rgACABatches.Rebind()
        Else
            If (errMsg.Value.ToString.Length > 100) Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Substring(0, 100).Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If

        End If
    End Sub

    Protected Sub rgACABatches_EditCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACABatches.EditCommand

    End Sub

    Protected Sub rgACABatches_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACABatches.ItemCommand
        'If e.CommandName = "Resend" Then
        '    Dim _AcaUplIrsBchId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_upl_irs_bch_id").ToString
        '    uploadDetailXML("", _AcaUplIrsBchId, "", "", "RESEND", "")
        '    If errMsg.Value = "SUCCESS" Then
        '        Dim l_CheckSumMD5 As String = GetHashFromFile(Session("blob_dir") & detailFileName.Value, Algorithms.MD5)
        '        uploadManifestXML(acaUplIrsBchId.Value, IIf(rgGroup.MasterTableView.Items.Item(rgGroup.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString = "B_FORMS", "1094B", "1094C"), l_CheckSumMD5)
        '        If errManifestMsg.Value = "SUCCESS" Then
        '            lnkACAUplaod.Text = detailFileName.Value.ToString
        '            lnkManifest.Text = manifestFileName.Value.ToString
        '            rgGroup.Rebind()
        '            rgACABatches.Rebind()
        '            rgACABatches.Items(0).Selected = True
        '        Else
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(errManifestMsg.Value.ToString)
        '        End If
        '    Else
        '        RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString)
        '    End If
        'ElseIf e.CommandName = "ChangeStatus" Then
        '    Try
        '        Dim _AcaUplIrsBchId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_upl_irs_bch_id").ToString
        '        con.Open()
        '        cmd = New OracleCommand("aca_irs_upl_pkg.aca_upd_irs_status", con)
        '        cmd.CommandType = Data.CommandType.StoredProcedure
        '        cmd.Parameters.Add("P_ACA_UPL_IRS_BCH_ID", OracleType.VarChar, 10).Value = _AcaUplIrsBchId
        '        errMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
        '        errMsg.Direction = Data.ParameterDirection.Output
        '        cmd.Parameters.Add(errMsg)
        '        cmd.ExecuteNonQuery()
        '        cmd.Dispose()
        '        con.Close()
        '        If errMsg.Value = "SUCCESS" Then
        '            rgACABatches.Rebind()
        '            rgBatchGroups.Rebind()
        '        Else
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value)
        '        End If
        '    Catch ex As Exception
        '        If ex.Message IsNot Nothing Then
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        '        Else
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
        '        End If
        '    Finally
        '        cmd.Dispose()
        '        con.Close()
        '    End Try
        'End If

        If e.CommandName = "ShowFilter" Then
            rgACABatches.AllowFilteringByColumn = True
            ClearFilterExpression(rgACABatches)
            rgACABatches.Rebind()
            TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACABatches.AllowFilteringByColumn = False
            rgACABatches.Rebind()
            TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACABatches)
        End If

        If e.CommandName = "RowClick" Then
            rgBatchGroups.Rebind()
        End If

    End Sub

    Protected Sub rgACABatches_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACABatches.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim lnkStatus As LinkButton = TryCast(dataItem.FindControl("lnkStatus"), LinkButton)
            Dim lblStatus As Label = TryCast(dataItem.FindControl("lblStatus"), Label)
            Dim irs_ack_filename As String = DataBinder.Eval(dataItem.DataItem, "irs_ack_filename").ToString()
            Dim manifest_file_name As String = DataBinder.Eval(dataItem.DataItem, "manifest_file_name").ToString()


            If lblStatus.Text = "NEW" Or lblStatus.Text = "SUBMITTED" Or lblStatus.Text = "ACCEPTED" Then
                lnkStatus.Visible = False
                lblStatus.Visible = True
            Else
                lnkStatus.Visible = True
                lblStatus.Visible = False
            End If

            If irs_ack_filename <> "" Then
                TryCast(dataItem("DeleteRepLoc").Controls(0), ImageButton).Visible = False
            Else
                TryCast(dataItem.FindControl("ImgIRSAck"), ImageButton).Visible = False
            End If

            If manifest_file_name = "" Then
                TryCast(dataItem.FindControl("ImgManifestFile"), ImageButton).Visible = False
            End If


        End If

    End Sub

    Protected Sub rgACABatches_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACABatches.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACABatches_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACABatches.PreRender
        If rgACABatches.MasterTableView.Items.Count > 0 And rgACABatches.SelectedIndexes.Count = 0 Then
            rgACABatches.SelectedIndexes.Add(0)
            rgACABatches.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            'rgBatchGroups.Rebind()
        End If

        If rgACABatches.Items.Count = 0 Then
            rgBatchGroups.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACABatches.AllowFilteringByColumn Then
                TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACABatches.AllowFilteringByColumn Then
                TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACABatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub btnSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSave.Click
        Dim AcaUplIrsBchId As String = rgACABatches.MasterTableView.GetSelectedItems(0).GetDataKeyValue("aca_upl_irs_bch_id").ToString
        If ruACKAttachments.UploadedFiles.Count = 0 Then
            uploadDetailXML(rgACABatches.MasterTableView.Items.Item(rgACABatches.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString, "", AcaUplIrsBchId, rtbReceiptId.Text, rcbIRSStatus.SelectedValue, "UPDATE", "")
        Else
            Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
            Dim fName As String = ruACKAttachments.UploadedFiles.Item(0).FileName
            Dim fileName() As String = fName.Split("\")
            Dim file_name As String = fileName(fileName.Length - 1)
            Dim extFileName() As String = file_name.Split(".")
            Dim nRandomNext As String = nRandom.Next
            file_name = extFileName(extFileName.Length - 2) & "_" & nRandomNext & "." & extFileName(extFileName.Length - 1)
            Dim uploadAttachFile As UploadedFile = ruACKAttachments.UploadedFiles.Item(0)
            Dim strFilePath As String = Session("blob_dir") & file_name
            uploadAttachFile.SaveAs(strFilePath, True)
            uploadDetailXML(rgACABatches.MasterTableView.Items.Item(rgACABatches.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("form_value").ToString, "", AcaUplIrsBchId, rtbReceiptId.Text, "", "PROCESS_IRS_ACK", file_name)
        End If

        If errMsg.Value = "SUCCESS" Then
            rgACABatches.Rebind()
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
        End If
    End Sub

    Protected Sub rgACABatches_UpdateCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACABatches.UpdateCommand
        'Dim AcaUplIrsBchId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_upl_irs_bch_id").ToString
        'Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        'Dim rtbReceiptId As RadTextBox = TryCast(editedItem.FindControl("rtbReceiptId"), RadTextBox)
        'Dim rcbIRSStatus As RadComboBox = TryCast(editedItem.FindControl("rcbIRSStatus"), RadComboBox)
        'Dim ruACKAttachments As RadAsyncUpload = TryCast(e.Item.FindControl("ruACKAttachments"), RadAsyncUpload)
        'If ruACKAttachments.UploadedFiles.Count = 0 Then
        '    uploadDetailXML("", AcaUplIrsBchId, rtbReceiptId.Text, rcbIRSStatus.SelectedValue, "UPDATE", "")
        'Else
        '    Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
        '    Dim fName As String = ruACKAttachments.UploadedFiles.Item(0).FileName
        '    Dim fileName() As String = fName.Split("\")
        '    Dim file_name As String = fileName(fileName.Length - 1)
        '    Dim extFileName() As String = file_name.Split(".")
        '    Dim nRandomNext As String = nRandom.Next
        '    file_name = extFileName(extFileName.Length - 2) & "_" & nRandomNext & "." & extFileName(extFileName.Length - 1)
        '    Dim uploadAttachFile As UploadedFile = ruACKAttachments.UploadedFiles.Item(0)
        '    Dim strFilePath As String = Session("blob_dir") & file_name
        '    uploadAttachFile.SaveAs(strFilePath, True)
        '    uploadDetailXML("", AcaUplIrsBchId, rtbReceiptId.Text, "", "PROCESS_IRS_ACK", file_name)
        'End If

        'If errMsg.Value <> "SUCCESS" Then
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString)
        'End If
    End Sub
    Protected Sub lnkStatus_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lnkFile As LinkButton = DirectCast(sender, LinkButton)
        Dim item As GridDataItem = DirectCast(lnkFile.NamingContainer, GridDataItem)
        Dim acaUplIrsBchId As String = item.GetDataKeyValue("aca_upl_irs_bch_id").ToString
        Try
            rwIRSErrors.VisibleOnPageLoad = True

            con.Open()
            Dim sQuery As String = "SELECT employer_name, ein, employee_name, employee_ssn, irs_ret_error_code, irs_ret_error_desc FROM aca_vw_irs_ret_errors WHERE aca_upl_irs_bch_id =" & acaUplIrsBchId
            cmd = New OracleCommand(sQuery, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            rgIRSretErrMsg.DataSource = ds
            rgIRSretErrMsg.DataBind()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub Img_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim ImageFile As ImageButton = DirectCast(sender, ImageButton)
        Dim item As GridDataItem = DirectCast(ImageFile.NamingContainer, GridDataItem)
        Dim acaUplIrsBchId As String = item.GetDataKeyValue("aca_upl_irs_bch_id").ToString
        Dim filename As String
        Dim formFile As String
        Dim fileType As String
        If ImageFile.ID = "ImgManifestFile" Then
            filename = item.GetDataKeyValue("manifest_file_name").ToString
            fileType = "MANIFEST_FILE_NAME"
            formFile = "manifest_file"
        ElseIf ImageFile.ID = "ImgDetailFile" Then
            filename = item.GetDataKeyValue("filename").ToString
            fileType = "FILENAME"
            formFile = "form_file"
        Else
            filename = item.GetDataKeyValue("irs_ack_filename").ToString
            fileType = "IRS_ACK_FILENAME"
            formFile = "irs_acknowledgement"
        End If
        downloadBatchXML(acaUplIrsBchId, formFile, filename, fileType)
    End Sub

    Private Sub downloadBatchXML(ByVal aca_upl_irs_bch_id As String, ByVal formFile As String, ByVal fileName As String, ByVal fileType As String)
        Dim doc As New XmlDocument

        Try

            'Dim dQuery As String = "SELECT " & _
            '                                               formFile & _
            '                                            " FROM " & _
            '                                                " aca_upload_irs_batches " & _
            '                                            " WHERE " & _
            '                                                " aca_upl_irs_bch_id = " & aca_upl_irs_bch_id

            'Dim dr As OracleDataReader
            'con.Open()
            'cmd = New OracleCommand(dQuery, con)
            'dr = cmd.ExecuteReader
            'Dim xmlLob As OracleLob
            'While dr.Read
            '    xmlLob = dr.GetOracleLob(0)
            'End While

            Dim Query As String = " DECLARE " & _
                                                              " l_clob      CLOB; " & _
                                                              " l_file_name VARCHAR2(255) ; " & _
                                                            " BEGIN " & _
                                                                " SELECT " & fileType & ", " & formFile & " INTO l_file_name, l_clob FROM aca_upload_irs_batches WHERE aca_upl_irs_bch_id = " & aca_upl_irs_bch_id & " ; " & _
                                                                " DBMS_XSLPROCESSOR.clob2file(l_clob, ecs_pkg.get_blob_dir('DB'), l_file_name) ;    " & _
                                                                     " :P_MESSAGE := 'SUCCESS' ;    " & _
                                                         " EXCEPTION " & _
                                                        " WHEN OTHERS THEN " & _
                                                                    " :P_MESSAGE := SQLERRM ;    " & _
                                                        " END ; "

            If con.State = ConnectionState.Closed Then
                con.Open()
            End If

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            cmd.Dispose()
            con.Close()
            DownloadFile(fileName)
            'doc.LoadXml(menu_xml.Value)
            'Response.AddHeader("Content-Disposition", "attachment;filename=" & fileName & "")
            'Response.AddHeader("Content-Length", doc.OuterXml.Length.ToString())
            'Response.ContentType = "application/octet-stream"
            'Response.Write(doc.OuterXml)

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()

        End Try
    End Sub
    'Protected Sub rgIRSuploadXML_DetailTableDataBind(sender As Object, e As Telerik.Web.UI.GridDetailTableDataBindEventArgs) Handles rgIRSuploadXML.DetailTableDataBind
    '    Dim dataItem As GridDataItem = DirectCast(e.DetailTableView.ParentItem, GridDataItem)
    '    Dim dts As New DataTable
    '    Select Case e.DetailTableView.Name
    '        Case "EmployerInformationGrp"
    '            If True Then

    '                dts.Columns.Add("TinRequestTypeCd", String.Empty.GetType)
    '                dts.Columns.Add("EmployerEIN", String.Empty.GetType)
    '                dts.Columns.Add("ContactPhoneNum", String.Empty.GetType)
    '                dts.Columns.Add("EmployerInformationGrp_id", String.Empty.GetType)
    '                dts.Columns.Add("BusinessNameLine1Txt", String.Empty.GetType)
    '                dts.Columns.Add("AddressLine1Txt", String.Empty.GetType)
    '                dts.Columns.Add("CityNm", String.Empty.GetType)
    '                dts.Columns.Add("USStateCd", String.Empty.GetType)
    '                dts.Columns.Add("USZIPCd", String.Empty.GetType)
    '                dts.Columns.Add("PersonFirstNm", String.Empty.GetType)
    '                dts.Columns.Add("PersonLastNm", String.Empty.GetType)

    '                Dim drs As Data.DataRow
    '                For RowIndex As Integer = 0 To InitialDs.Tables("EmployerInformationGrp").Rows.Count - 1
    '                    drs = dts.NewRow()
    '                    drs("TinRequestTypeCd") = InitialDs.Tables("EmployerInformationGrp").Rows(RowIndex).Item("TinRequestTypeCd").ToString
    '                    drs("EmployerEIN") = InitialDs.Tables("EmployerInformationGrp").Rows(RowIndex).Item("EmployerEIN").ToString
    '                    drs("ContactPhoneNum") = InitialDs.Tables("EmployerInformationGrp").Rows(RowIndex).Item("ContactPhoneNum").ToString

    '                    Dim EmployerInformationGrp_id = InitialDs.Tables("EmployerInformationGrp").Rows(RowIndex).Item("EmployerInformationGrp_id").ToString
    '                    drs("EmployerInformationGrp_id") = EmployerInformationGrp_id
    '                    drs("BusinessNameLine1Txt") = InitialDs.Tables("BusinessName").Select("EmployerInformationGrp_id = " + EmployerInformationGrp_id + "")(0).Item("BusinessNameLine1Txt").ToString

    '                    Dim MaillingAddressGrp_Id As String = InitialDs.Tables("MailingAddressGrp").Select("EmployerInformationGrp_id = " + EmployerInformationGrp_id + "")(0).Item("MailingAddressGrp_Id").ToString

    '                    drs("AddressLine1Txt") = InitialDs.Tables("USAddressGrp").Select("MailingAddressGrp_Id = " + MaillingAddressGrp_Id + "")(0).Item("AddressLine1Txt").ToString
    '                    drs("CityNm") = InitialDs.Tables("USAddressGrp").Select("MailingAddressGrp_Id = " + MaillingAddressGrp_Id + "")(0).Item("CityNm").ToString
    '                    drs("USStateCd") = InitialDs.Tables("USAddressGrp").Select("MailingAddressGrp_Id = " + MaillingAddressGrp_Id + "")(0).Item("USStateCd").ToString
    '                    drs("USZIPCd") = InitialDs.Tables("USAddressGrp").Select("MailingAddressGrp_Id = " + MaillingAddressGrp_Id + "")(0).Item("USZIPCd").ToString

    '                    drs("PersonFirstNm") = InitialDs.Tables("ContactNameGrp").Select("EmployerInformationGrp_id = " + EmployerInformationGrp_id + "")(0).Item("PersonFirstNm").ToString
    '                    drs("PersonLastNm") = InitialDs.Tables("ContactNameGrp").Select("EmployerInformationGrp_id = " + EmployerInformationGrp_id + "")(0).Item("PersonLastNm").ToString

    '                    dts.Rows.Add(drs)

    '                Next
    '                Dim ds As New DataSet

    '                e.DetailTableView.DataSource = dts
    '                ' e.DetailTableView.GetColumn("EmployerInformationGrp_id").Visible = False
    '                'e.DetailTableView.DataBind()
    '                Exit Select
    '                'Dim CustomerID As String = dataItem.GetDataKeyValue("CustomerID").ToString()
    '                'e.DetailTableView.DataSource = GetDataTable((Convert.ToString("SELECT * FROM Orders WHERE CustomerID = '") & CustomerID) + "'")
    '                'Exit Select
    '            End If

    '        Case "OrderDetails"

    '    End Select

    'End Sub


    'Protected Sub rgIRSuploadXML_PreRender(sender As Object, e As System.EventArgs) Handles rgIRSuploadXML.PreRender
    '    rgIRSuploadXML.MasterTableView.GetColumn("Form1094CUpstreamDetail_Id").Visible = False
    '    If Page.IsPostBack = True Then
    '        TryCast(rgIRSuploadXML.MasterTableView.Items(0).ChildItem.NestedTableViews(0), GridTableView).GetColumn("EmployerInformationGrp_id").Visible = False
    '    End If

    'End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        '' rgGroup
        If rgGroup.MasterTableView.GetColumn("form_text").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("form_text").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("employerName").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("employerName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("grpNum").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("grpNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("EIN").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("EIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("upload_for").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("upload_for").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("tot_count").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("tot_count").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgGroup.MasterTableView.GetColumn("FormCnt").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("FormCnt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgGroup.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("original_upload_rcpt_id").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("original_upload_rcpt_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGroup.MasterTableView.GetColumn("last_upload_rcpt_id").CurrentFilterValue = "" Then
            rgGroup.MasterTableView.GetColumn("last_upload_rcpt_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        '' rgACABatches
        If rgACABatches.MasterTableView.GetColumn("form_type").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("form_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACABatches.MasterTableView.GetColumn("acaUplIrsBchId").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("acaUplIrsBchId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACABatches.MasterTableView.GetColumn("BatchDate").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("BatchDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACABatches.MasterTableView.GetColumn("IRSStatus").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("IRSStatus").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACABatches.MasterTableView.GetColumn("ReceiptId").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("ReceiptId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACABatches.MasterTableView.GetColumn("TCCId").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("TCCId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACABatches.MasterTableView.GetColumn("SoftwareId").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("SoftwareId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACABatches.MasterTableView.GetColumn("bchCount").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("bchCount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACABatches.MasterTableView.GetColumn("orgAcaUplIrsBchId").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("orgAcaUplIrsBchId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACABatches.MasterTableView.GetColumn("batch_type").CurrentFilterValue = "" Then
            rgACABatches.MasterTableView.GetColumn("batch_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        ''rgBatchGroups
        If rgBatchGroups.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatchGroups.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatchGroups.MasterTableView.GetColumn("EIN").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("EIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatchGroups.MasterTableView.GetColumn("FormCnt").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("FormCnt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatchGroups.MasterTableView.GetColumn("Status").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("Status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatchGroups.MasterTableView.GetColumn("irsErrCount").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("irsErrCount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatchGroups.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgBatchGroups.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        '' rgbatchGrp
        If rgbatchGrp.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgbatchGrp.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgbatchGrp.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgbatchGrp.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgbatchGrp.MasterTableView.GetColumn("EIN").CurrentFilterValue = "" Then
            rgbatchGrp.MasterTableView.GetColumn("EIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgbatchGrp.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgbatchGrp.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        ''rgBatches
        If rgBatches.MasterTableView.GetColumn("form_type").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("form_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatches.MasterTableView.GetColumn("acaUplIrsBchId").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("acaUplIrsBchId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatches.MasterTableView.GetColumn("BatchDate").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("BatchDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatches.MasterTableView.GetColumn("IRSStatus").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("IRSStatus").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatches.MasterTableView.GetColumn("ReceiptId").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("ReceiptId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatches.MasterTableView.GetColumn("TCCId").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("TCCId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatches.MasterTableView.GetColumn("SoftwareId").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("SoftwareId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatches.MasterTableView.GetColumn("bchCount").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("bchCount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatches.MasterTableView.GetColumn("FormCnt").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("FormCnt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatches.MasterTableView.GetColumn("irsErrCount").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("irsErrCount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatches.MasterTableView.GetColumn("orgAcaUplIrsBchId").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("orgAcaUplIrsBchId").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBatches.MasterTableView.GetColumn("batch_type").CurrentFilterValue = "" Then
            rgBatches.MasterTableView.GetColumn("batch_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgbatchGrp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgbatchGrp.ItemCommand
        If e.CommandName = "RowClick" Then
            rgBatches.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgbatchGrp.AllowFilteringByColumn = True
            ClearFilterExpression(rgbatchGrp)
            rgbatchGrp.Rebind()
            TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgbatchGrp.AllowFilteringByColumn = False
            rgbatchGrp.Rebind()
            TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgbatchGrp)
        End If
    End Sub

    Protected Sub rgbatchGrp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgbatchGrp.PreRender
        If rgbatchGrp.MasterTableView.Items.Count > 0 And rgbatchGrp.SelectedIndexes.Count = 0 Then
            rgbatchGrp.Items(0).Selected = True
            rgbatchGrp.SelectedIndexes.Add(0)
            rgbatchGrp.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgbatchGrp.Items.Count = 0 Then
            rgBatches.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgbatchGrp.AllowFilteringByColumn Then
                TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgbatchGrp.AllowFilteringByColumn Then
                TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgbatchGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    'Protected Sub rcbGrp_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbGrp.SelectedIndexChanged
    '    rgGrpBatInfo.Rebind()
    'End Sub

    Protected Sub rtsACA_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsACA.TabClick
        If rtsACA.SelectedTab.Value = "ACAGroup" Then
            rgGroup.Rebind()
        ElseIf rtsACA.SelectedTab.Value = "ACABatches" Then
            rgACABatches.Rebind()
        ElseIf rtsACA.SelectedTab.Value = "GroupBatchInfo" Then
            rgbatchGrp.Rebind()
        End If
    End Sub



    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgBatches_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatches.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBatches.AllowFilteringByColumn = True
            ClearFilterExpression(rgBatches)
            rgBatches.Rebind()
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatches.AllowFilteringByColumn = False
            rgBatches.Rebind()
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBatches)
        End If
    End Sub

    Protected Sub rgBatches_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBatches.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim irs_ack_filename As String = DataBinder.Eval(dataItem.DataItem, "irs_ack_filename").ToString()
            Dim lnkStatus As LinkButton = TryCast(dataItem.FindControl("lnkStatus"), LinkButton)
            Dim lblStatus As Label = TryCast(dataItem.FindControl("lblStatus"), Label)
            'Dim employerName As String = DataBinder.Eval(dataItem.DataItem, "employerName").ToString()
            If lblStatus.Text = "NEW" Or lblStatus.Text = "SUBMITTED" Or lblStatus.Text = "ACCEPTED" Then
                lnkStatus.Visible = False
                lblStatus.Visible = True
            Else
                lnkStatus.Visible = True
                lblStatus.Visible = False
            End If

            If irs_ack_filename = "" Then
                TryCast(dataItem.FindControl("ImgIRSAck"), ImageButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgBatches_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBatches.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBatches.AllowFilteringByColumn Then
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgBatches.AllowFilteringByColumn Then
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBatches.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgBatchGroups_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatchGroups.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBatchGroups.AllowFilteringByColumn = True
            ClearFilterExpression(rgBatchGroups)
            rgBatchGroups.Rebind()
            TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatchGroups.AllowFilteringByColumn = False
            rgBatchGroups.Rebind()
            TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBatchGroups)
        End If
    End Sub

    Protected Sub rgBatchGroups_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBatchGroups.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBatchGroups.AllowFilteringByColumn Then
                TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgBatchGroups.AllowFilteringByColumn Then
                TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBatchGroups.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSubForms(ByVal sortExpression As String, ByVal LastacaUplIrsBchId As String, ByVal acaRepInfoID As String, ByVal acaRepYearID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SubForms)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daSubForms As New OracleDataAdapter
        Dim dsSubForms As New DataSet
        Dim SubForms As New SubForms
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim SubFormsList As New System.Collections.Generic.List(Of SubForms)

        If HttpContext.Current.Session("username") Is Nothing Then
            SubForms = New SubForms
            SubForms.ErrMsg = "Session Expired"
            SubFormsList.Add(SubForms)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY EmpName "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                    " SELECT " & _
                              " aca95b.RESP_IND_SSN       SSN " & _
                              " , aca95b.RESP_IND_LAST_NAME || DECODE(aca95b.RESP_IND_SUFFIX, NULL, NULL, ' ' || aca95b.RESP_IND_SUFFIX) || decode(aca95b.RESP_IND_FIRST_NAME, NULL, '', ', ') || aca95b.RESP_IND_FIRST_NAME || DECODE(aca95b.RESP_IND_MIDDLE_INITIAL, NULL, NULL, ' ' || aca95b.RESP_IND_MIDDLE_INITIAL) EmpName " & _
                    " FROM " & _
                              " aca_1095b_part1_2_3         aca95b " & _
                              " JOIN   aca_reporting_info    ari   ON  (ari.aca_rep_info_id = aca95b.aca_rep_info_id) " & _
                    " WHERE " & _
                              " aca95b.aca_rep_info_id = " & acaRepInfoID & _
                              " AND aca95b.aca_rep_year_id = " & acaRepYearID & _
                              " AND aca95b.status = 'APPROVED' " & _
                              " AND NVL(aca95b.last_aca_upl_irs_bch_id, 0) = NVL(" & LastacaUplIrsBchId & ", 0) " & _
                    " UNION " & _
                    " SELECT " & _
                              " aca95c.EMP_SSN      SSN " & _
                             " , aca95c.employee_last_name || DECODE(aca95c.employee_suffix, NULL, NULL, ' ' || aca95c.employee_suffix) || decode(aca95c.employee_first_name, NULL, '', ', ') || aca95c.employee_first_name || DECODE(aca95c.employee_middle_initial, NULL, NULL, ' ' || aca95c.employee_middle_initial) EmpName " & _
                    " FROM " & _
                             "  aca_1095c_part1      aca95c " & _
                              " JOIN   aca_reporting_info    ari   ON  (ari.aca_rep_info_id = aca95c.aca_rep_info_id) " & _
                    " WHERE " & _
                              " aca95c.aca_rep_info_id =  " & acaRepInfoID & _
                              " AND aca95c.aca_rep_year_id =  " & acaRepYearID & _
                              " AND aca95c.status = 'APPROVED' " & _
                              " AND NVL(aca95c.last_aca_upl_irs_bch_id, 0) = NVL(" & LastacaUplIrsBchId & ", 0) " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daSubForms.SelectCommand = cmd
            daSubForms.Fill(dsSubForms)

            For Each dr As DataRow In dsSubForms.Tables(0).Rows
                SubForms = New SubForms
                SubForms.SSN = dr("SSN").ToString
                SubForms.EmpName = dr("EmpName").ToString
                SubForms.ErrMsg = "SUCCESS"
                SubFormsList.Add(SubForms)
            Next
        Catch ex As Exception
            SubForms = New SubForms
            SubForms.ErrMsg = ex.Message.Replace("""", "'")
            SubFormsList.Add(SubForms)
        Finally
            dsSubForms.Clear()
            daSubForms.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SubFormsList
    End Function

    Public Class SubForms
        Private _SSN As String
        Private _EmpName As String
        Private _errMsg As String

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property EmpName() As String
            Get
                Return Me._EmpName
            End Get
            Set(ByVal value As String)
                If Me._EmpName <> value Then
                    Me._EmpName = value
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

    Protected Sub sdsGroup_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceStatusEventArgs) Handles sdsGroup.Selected

    End Sub
End Class
